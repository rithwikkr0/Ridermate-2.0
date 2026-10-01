import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/errors/app_error.dart';
import '../../../core/errors/result.dart';
import '../models/weather_model.dart';

abstract class WeatherService {
  Future<Result<WeatherModel>> getCurrentWeather({double latitude = 19.0760, double longitude = 72.8777});
}

class OpenWeatherService implements WeatherService {
  final http.Client client;
  final String apiKey;

  OpenWeatherService({http.Client? client, String? apiKey})
      : client = client ?? http.Client(),
        apiKey = apiKey ?? const String.fromEnvironment('OPENWEATHER_KEY', defaultValue: '');

  @override
  Future<Result<WeatherModel>> getCurrentWeather({double latitude = 19.0760, double longitude = 72.8777}) async {
    try {
      if (apiKey.isEmpty || apiKey == 'DEMO_KEY') {
        return Result.failure(
          const NetworkError(
            'Weather unavailable: OpenWeather API key not configured.',
            code: 'WEATHER_UNAVAILABLE',
          ),
        );
      }
      final url = Uri.parse(
          'https://api.openweathermap.org/data/2.5/weather?lat=$latitude&lon=$longitude&units=metric&appid=$apiKey');
      final response = await client.get(url).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final main = data['main'] as Map<String, dynamic>? ?? {};
        final wind = data['wind'] as Map<String, dynamic>? ?? {};
        final weatherList = (data['weather'] as List<dynamic>?) ?? [];
        final weatherObj = weatherList.isNotEmpty ? weatherList[0] as Map<String, dynamic> : {};

        final temp = (main['temp'] as num?)?.toDouble() ?? 24.0;
        final condition = weatherObj['main'] as String? ?? 'Clear';
        final windSpeedMs = (wind['speed'] as num?)?.toDouble() ?? 4.0;
        final windSpeedKmh = double.parse((windSpeedMs * 3.6).toStringAsFixed(1));
        final humidity = (main['humidity'] as num?)?.toInt() ?? 60;

        // Calculate Ride Suitability Score
        int score = 100;
        if (temp > 35 || temp < 5) score -= 25;
        if (windSpeedKmh > 35) score -= 30;
        if (humidity > 85) score -= 15;
        if (condition.toLowerCase().contains('rain')) score -= 40;
        score = score.clamp(0, 100);

        final model = WeatherModel(
          temperatureC: temp,
          condition: condition,
          windSpeedKmh: windSpeedKmh,
          windDirection: 'E',
          humidity: humidity,
          suitabilityScore: score,
          hourlyForecast: const [],
        );
        return Result.success(model);
      } else {
        return Result.failure(
          NetworkError(
            'OpenWeather returned status code ${response.statusCode}',
            code: 'WEATHER_HTTP_ERROR',
            statusCode: response.statusCode,
          ),
        );
      }
    } catch (e) {
      return Result.failure(
        NetworkError(
          'Failed to reach OpenWeather: $e',
          code: 'WEATHER_NETWORK_ERROR',
        ),
      );
    }
  }
}
