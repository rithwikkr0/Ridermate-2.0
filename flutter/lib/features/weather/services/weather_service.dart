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

  OpenWeatherService({http.Client? client, this.apiKey = 'DEMO_KEY'})
      : client = client ?? http.Client();

  @override
  Future<Result<WeatherModel>> getCurrentWeather({double latitude = 19.0760, double longitude = 72.8777}) async {
    try {
      if (apiKey == 'DEMO_KEY') {
        // Fallback demo data to keep ₹0 cost and avoid network errors
        return Result.success(WeatherModel.mock());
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
          hourlyForecast: WeatherModel.mock().hourlyForecast,
        );
        return Result.success(model);
      } else {
        return Result.success(WeatherModel.mock());
      }
    } catch (_) {
      return Result.success(WeatherModel.mock());
    }
  }
}

/// Free-access weather provider powered by Open-Meteo (no API key required).
/// Fails closed on network/provider errors instead of fabricating weather.
class OpenMeteoWeatherService implements WeatherService {
  final http.Client client;

  OpenMeteoWeatherService({http.Client? client})
    : client = client ?? http.Client();

  static String _conditionFromWmo(int code) {
    if (code == 0) return 'Clear';
    if (code <= 3) return 'Partly Cloudy';
    if (code <= 48) return 'Fog';
    if (code <= 67) return 'Rain';
    if (code <= 77) return 'Snow';
    if (code <= 82) return 'Rain Showers';
    if (code <= 99) return 'Thunderstorm';
    return 'Unknown';
  }

  static String _iconFromWmo(int code) {
    if (code == 0) return 'wb_sunny';
    if (code <= 3) return 'light_mode';
    if (code <= 48) return 'cloud';
    return 'grain';
  }

  static String _compassFromDegrees(num? deg) {
    if (deg == null) return 'N';
    const dirs = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    return dirs[((deg % 360) / 45).round() % 8];
  }

  @override
  Future<Result<WeatherModel>> getCurrentWeather({
    double latitude = 19.0760,
    double longitude = 72.8777,
  }) async {
    try {
      final url = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=$latitude&longitude=$longitude'
        '&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m,wind_direction_10m'
        '&hourly=temperature_2m,weather_code'
        '&forecast_hours=6&timezone=auto',
      );
      final response = await client
          .get(url, headers: {'User-Agent': 'RiderMateApp/2.0'})
          .timeout(const Duration(seconds: 6));
      if (response.statusCode != 200) {
        return Result.failure(
          NetworkError('Weather unavailable (HTTP ${response.statusCode})'),
        );
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final current = data['current'] as Map<String, dynamic>? ?? {};
      final temp = (current['temperature_2m'] as num?)?.toDouble();
      final windKmh = (current['wind_speed_10m'] as num?)?.toDouble() ?? 0.0;
      final humidity = (current['relative_humidity_2m'] as num?)?.toInt() ?? 0;
      final code = (current['weather_code'] as num?)?.toInt() ?? 0;
      final windDir = _compassFromDegrees(
        current['wind_direction_10m'] as num?,
      );
      if (temp == null) {
        return Result.failure(const NetworkError('Incomplete weather payload'));
      }
      final condition = _conditionFromWmo(code);
      int score = 100;
      if (temp > 35 || temp < 5) score -= 25;
      if (windKmh > 35) score -= 30;
      if (humidity > 85) score -= 15;
      if (code >= 51) score -= 40;
      score = score.clamp(0, 100);

      final hourlyMap = data['hourly'] as Map<String, dynamic>? ?? {};
      final times = (hourlyMap['time'] as List?) ?? const [];
      final temps = (hourlyMap['temperature_2m'] as List?) ?? const [];
      final codes = (hourlyMap['weather_code'] as List?) ?? const [];
      final hourly = <HourlyForecast>[];
      for (var i = 0; i < times.length && i < temps.length && i < 6; i++) {
        final rawTime = times[i].toString();
        final label = i == 0
            ? 'Now'
            : (rawTime.length >= 16 ? rawTime.substring(11, 16) : rawTime);
        hourly.add(
          HourlyForecast(
            time: label,
            tempC: (temps[i] as num).toDouble(),
            icon: _iconFromWmo(
              i < codes.length ? (codes[i] as num).toInt() : code,
            ),
          ),
        );
      }

      return Result.success(
        WeatherModel(
          temperatureC: temp,
          condition: condition,
          windSpeedKmh: double.parse(windKmh.toStringAsFixed(1)),
          windDirection: windDir,
          humidity: humidity,
          suitabilityScore: score,
          hourlyForecast: hourly,
        ),
      );
    } catch (e) {
      return Result.failure(NetworkError('Weather unavailable: $e'));
    }
  }
}
