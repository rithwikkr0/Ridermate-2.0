import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ridermate/features/weather/services/weather_service.dart';
import 'package:ridermate/features/weather/controllers/weather_controller.dart';
import 'package:ridermate/providers/base_controller.dart';

void main() {
  group('Weather Telemetry & OpenWeather API Integration Unit Tests', () {
    test('OpenWeatherService returns graceful error when apiKey is empty or DEMO_KEY', () async {
      final weatherService = OpenWeatherService(apiKey: 'DEMO_KEY');
      final res = await weatherService.getCurrentWeather();
      expect(res.isFailure, true);
      expect(res.errorOrNull?.code, 'WEATHER_UNAVAILABLE');
    });

    test('OpenWeatherService parses real HTTP JSON response when API key is provided', () async {
      final mockClient = MockClient((request) async {
        return http.Response('''
        {
          "main": { "temp": 28.5, "humidity": 55 },
          "wind": { "speed": 5.0 },
          "weather": [{ "main": "Clear" }]
        }
        ''', 200);
      });

      final weatherService = OpenWeatherService(client: mockClient, apiKey: 'valid_test_key');
      final res = await weatherService.getCurrentWeather();
      expect(res.isSuccess, true);
      final weather = res.dataOrNull!;
      expect(weather.temperatureC, 28.5);
      expect(weather.humidity, 55);
      expect(weather.windSpeedKmh, 18.0);
      expect(weather.condition, 'Clear');
      expect(weather.suitabilityScore, greaterThan(0));
    });

    test('WeatherController handles unavailable weather gracefully without mock fallback', () async {
      final weatherService = OpenWeatherService(apiKey: 'DEMO_KEY');
      final weatherController = WeatherController(weatherService);
      await weatherController.refreshWeather();

      expect(weatherController.state, ViewState.error);
      expect(weatherController.weather, isNull);
      expect(weatherController.isWeatherAvailable, false);
    });

    test('WeatherController updates state to success with valid weather response', () async {
      final mockClient = MockClient((request) async {
        return http.Response('''
        {
          "main": { "temp": 22.0, "humidity": 45 },
          "wind": { "speed": 3.0 },
          "weather": [{ "main": "Clouds" }]
        }
        ''', 200);
      });

      final weatherService = OpenWeatherService(client: mockClient, apiKey: 'valid_test_key');
      final weatherController = WeatherController(weatherService);
      await weatherController.refreshWeather();

      expect(weatherController.state, ViewState.success);
      expect(weatherController.weather, isNotNull);
      expect(weatherController.isWeatherAvailable, true);
      expect(weatherController.weather?.temperatureC, 22.0);
    });
  });
}
