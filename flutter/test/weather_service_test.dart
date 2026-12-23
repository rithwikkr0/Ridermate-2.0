import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ridermate/features/weather/services/weather_service.dart';
import 'package:ridermate/features/weather/controllers/weather_controller.dart';

void main() {
  group('Weather Telemetry & OpenWeather API Integration Unit Tests', () {
    late WeatherService weatherService;
    late WeatherController weatherController;

    setUp(() {
      weatherService = OpenWeatherService(apiKey: 'DEMO_KEY');
      weatherController = WeatherController(weatherService);
    });

    test('OpenWeatherService returns valid WeatherModel mock fallback when offline or demo key', () async {
      final res = await weatherService.getCurrentWeather();
      expect(res.isSuccess, true);
      final weather = res.dataOrNull!;
      expect(weather.temperatureC, 24.5);
      expect(weather.condition, 'Partly Cloudy');
      expect(weather.suitabilityScore, 88);
    });

    test('WeatherController refreshes weather and updates reactive state', () async {
      await weatherController.refreshWeather();
      expect(weatherController.weather.temperatureC, 24.5);
      expect(weatherController.weather.hourlyForecast.length, greaterThan(0));
    });
  });

  group('OpenMeteoWeatherService', () {
    test('parses live Open-Meteo response without fabricating data', () async {
      final client = MockClient((req) async {
        expect(req.url.host, 'api.open-meteo.com');
        return http.Response(
          jsonEncode({
            'current': {
              'temperature_2m': 28.4,
              'relative_humidity_2m': 62,
              'weather_code': 0,
              'wind_speed_10m': 12.6,
              'wind_direction_10m': 90,
            },
            'hourly': {
              'time': ['2026-12-23T12:00', '2026-12-23T13:00'],
              'temperature_2m': [28.4, 29.1],
              'weather_code': [0, 2],
            },
          }),
          200,
        );
      });
      final service = OpenMeteoWeatherService(client: client);
      final res = await service.getCurrentWeather(latitude: 12.97, longitude: 77.59);
      expect(res.isSuccess, isTrue);
      final w = res.dataOrNull!;
      expect(w.temperatureC, 28.4);
      expect(w.condition, 'Clear');
      expect(w.windDirection, 'E');
      expect(w.hourlyForecast.length, 2);
      expect(w.hourlyForecast.first.time, 'Now');
    });

    test('fails closed on HTTP 503 outage', () async {
      final client = MockClient((_) async => http.Response('Service Unavailable', 503));
      final service = OpenMeteoWeatherService(client: client);
      final res = await service.getCurrentWeather();
      expect(res.isFailure, isTrue);
    });
  });
}
