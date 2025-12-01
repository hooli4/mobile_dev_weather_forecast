import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'dart:convert';


class WeatherApi {
  Future<CompleteWeatherData> getWeatherData(String city, DateTime date) async {

    final String API_KEY = ""; //введите ключ API
    final today = DateTime.now();
    final difference = date.difference(DateTime(today.year, today.month, today.day)).inDays;

    String apiUrl;

    if (difference < 0) {
      apiUrl = 'https://api.weatherapi.com/v1/history.json?key=$API_KEY&q=$city&dt=${DateFormat('yyyy-MM-dd').format(date)}';
    }
    else if (difference <= 14) {
      print(difference);
      apiUrl = 'https://api.weatherapi.com/v1/forecast.json?key=$API_KEY&q=$city&days=${difference + 1}&aqi=no&alerts=no';
    }
    else if (difference <= 300) {
      apiUrl = 'https://api.weatherapi.com/v1/future.json?key=$API_KEY&q=$city&dt=${DateFormat('yyyy-MM-dd').format(date)}';
    } else {
      throw Exception('Дата не поддерживается (больше 300 дней в будущем)');
    }

    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        dynamic data = json.decode(response.body);

        final hourlyData = _extractHourlyData(data, date);
        final hourlyWeather = _parseHourlyWeather(hourlyData);

        final currentWeather = _parseCurrentWeather(data, city, date, hourlyData);

        return CompleteWeatherData(
          currentWeather: currentWeather,
          hourlyWeather: hourlyWeather,
        );
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('API request failed: $e');
    }
  }

  List<dynamic> _extractHourlyData(Map<String, dynamic> data, DateTime targetDate) {
    final targetDateStr = DateFormat('yyyy-MM-dd').format(targetDate);
    if (data['forecast'] != null && data['forecast']['forecastday'] != null) {
      final forecastDays = data['forecast']['forecastday'] as List;
      for (final day in forecastDays) {
        if (day is! Map<String, dynamic>) continue;
        final dayDate = day['date'] as String?;
        print(dayDate);
        print(targetDateStr);
        if (dayDate == targetDateStr) {
          return day['hour'] as List<dynamic>? ?? [];
        }
      }
    }
    return [];
  }

  WeatherData _parseCurrentWeather(
      Map<String, dynamic> data,
      String city,
      DateTime date,
      List<dynamic> hourlyData
      ) {
    final now = DateTime.now();
    final isToday = now.year == date.year && now.month == date.month && now.day == date.day;

    if (isToday && hourlyData.isNotEmpty) {
      final currentHour = now.hour;

      for (final hourData in hourlyData) {
        if (hourData is! Map<String, dynamic>) continue;

        final timeString = hourData['time'] as String?;
        if (timeString != null) {
          try {
            final hourTime = DateTime.parse(timeString.replaceAll(' ', 'T'));
            if (hourTime.hour == currentHour) {
              return _createWeatherDataFromHour(hourData, city, date);
            }
          } catch (e) {
            continue;
          }
        }
      }
    }

    if (hourlyData.isNotEmpty && hourlyData.first is Map<String, dynamic>) {
      return _createWeatherDataFromHour(hourlyData.first as Map<String, dynamic>, city, date);
    }

    // заглушка
    return WeatherData(
      city: city,
      date: date,
      temperature: 0,
      windSpeed: 0,
      humidity: 0,
      weatherIcon: 'assets/weather_icons/sunny.svg',
    );
  }

  WeatherData _createWeatherDataFromHour(Map<String, dynamic> hourData, String city, DateTime date) {
    return WeatherData(
      city: city,
      date: date,
      temperature: (hourData['temp_c'] as num?)?.round() ?? 0,
      windSpeed: (hourData['wind_kph'] as num?)?.round() ?? 0,
      humidity: (hourData['humidity'] as int?) ?? 0,
      weatherIcon: _getWeatherIconFromCondition(hourData),
    );
  }

  List<HourlyWeather> _parseHourlyWeather(List<dynamic> hourlyData) {
    final List<HourlyWeather> result = [];

    for (final hourData in hourlyData) {
      if (hourData is! Map<String, dynamic>) continue;

      final timeString = hourData['time'] as String?;
      if (timeString == null) continue;

      try {
        final time = DateTime.parse(timeString.replaceAll(' ', 'T'));
        final hour = time.hour;
        print(hourData['temp_c']);
        print(hourData['wind_kph']);
        print(hourData['humidity']);
        result.add(HourlyWeather(
          hour: hour,
          temperature: (hourData['temp_c'] as num?)?.round() ?? 0,
          windSpeed: (hourData['wind_kph'] as num?)?.round() ?? 0,
          humidity: (hourData['humidity'] as int?) ?? 0,
          weatherIcon: _getWeatherIconFromCondition(hourData),
        ));
      } catch (e) {
        continue;
      }
    }

    return result;
  }

  String _getWeatherIconFromCondition(dynamic hourData) {
    if (hourData is Map<String, dynamic>) {
      final code = hourData['condition']['code'] as int?;
      final isDay = hourData['is_day'] as int? ?? 1;

      if (code == 1063 || code == 1189 || code == 1240 || code == 1186 || code == 1153 || code == 1183 || code == 1198) {
        if (isDay == 1) {
          return 'assets/icons/rainy_day.svg';
        }
        else {
          return 'assets/icons/rainy_night.svg';
        }
      }

      if (code == 1006 || code == 1003 || code == 1009 || code == 1030 || code == 1147) {
        if (isDay == 1) {
          return 'assets/icons/sunny_with_clouds.svg';
        }
        else {
          return 'assets/icons/night_with_clouds.svg';
        }
      }

      if (code == 1258 || code == 1213 || code == 1219 || code == 1225 || code == 1114 || code == 1210 || code == 1216) {
        if (isDay == 1) {
          return 'assets/icons/snow_day.svg';
        }
        else {
          return 'assets/icons/snow_night.svg';
        }
      }

      if (code == 1000) {
        if (isDay == 1) {
          return 'assets/icons/sunny_without_clouds.svg';
        }
        else {
          return 'assets/icons/night_without_clouds.svg';
        }
      }


    }

    return 'assets/weather_icons/sunny.svg';
  }

}

class CompleteWeatherData {
  final WeatherData currentWeather;
  final List<HourlyWeather> hourlyWeather;

  CompleteWeatherData({
    required this.currentWeather,
    required this.hourlyWeather,
  });
}

class WeatherData {
  final String city;
  final DateTime date;
  final int temperature;
  final int windSpeed;
  final int humidity;
  final String weatherIcon;

  WeatherData({
    required this.city,
    required this.date,
    required this.temperature,
    required this.windSpeed,
    required this.humidity,
    required this.weatherIcon,
  });
}

class HourlyWeather {
  final int hour;
  final int temperature;
  final int windSpeed;
  final int humidity;
  final String weatherIcon;

  HourlyWeather({
    required this.hour,
    required this.temperature,
    required this.windSpeed,
    required this.humidity,
    required this.weatherIcon,
  });
}