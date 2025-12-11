import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

class WeatherService {
  final String apiKey = "e259253fff768f13fea0c950bd73bc05";

  // Fetch current weather by city
  Future<Map<String, dynamic>?> fetchByCity(String city) async {
    final url = Uri.https('api.openweathermap.org', '/data/2.5/weather', {
      'q': city,
      'units': 'metric',
      'appid': apiKey,
    });

    final res = await http.get(url);
    if (res.statusCode == 200) return jsonDecode(res.body);
    return null;
  }

  // Fetch current weather by coordinates
  Future<Map<String, dynamic>?> fetchCurrentByCoords(
      double lat, double lon) async {
    final url = Uri.https('api.openweathermap.org', '/data/2.5/weather', {
      'lat': lat.toString(),
      'lon': lon.toString(),
      'units': 'metric',
      'appid': apiKey,
    });

    final res = await http.get(url);
    if (res.statusCode == 200) return jsonDecode(res.body);
    return null;
  }

  // Fetch 5-day / 3-hour forecast by coordinates
  Future<Map<String, dynamic>?> fetchForecast(double lat, double lon) async {
    final url = Uri.https('api.openweathermap.org', '/data/2.5/forecast', {
      'lat': lat.toString(),
      'lon': lon.toString(),
      'units': 'metric',
      'appid': apiKey,
    });

    final res = await http.get(url);
    debugPrint("Weather Url ======> $url");
    if (res.statusCode == 200) return jsonDecode(res.body);
    return null;
  }

  /// This replaces the old `fetchOneCall` function.
  /// It fetches current weather + 5-day/3-hour forecast and returns
  /// a structure similar to `OneCall` API, so your controller code remains unchanged.
  Future<Map<String, dynamic>?> fetchOneCall(double lat, double lon) async {
    try {
      // Current weather
      final current = await fetchCurrentByCoords(lat, lon);
      if (current == null) return null;

      // Forecast
      final forecastData = await fetchForecast(lat, lon);
      if (forecastData == null) return null;

      // Parse 5-day / 3-hour forecast into daily summary
      final List daily = _parseForecastToDaily(forecastData);

      return {
        'current': current,
        'daily': daily,
      };
    } catch (e) {
      print("Error in fetchOneCall: $e");
      return null;
    }
  }

  // Helper: convert 5-day/3-hour forecast to daily min/max & weather
  List<Map<String, dynamic>> _parseForecastToDaily(Map<String, dynamic> data) {
    Map<String, Map<String, dynamic>> dailyMap = {};

    for (var item in data['list']) {
      final dateStr = item['dt_txt'].split(' ')[0];
      final temp = (item['main']['temp'] as num).toDouble();
      final weather = item['weather'][0]['main'];

      if (dailyMap.containsKey(dateStr)) {
        dailyMap[dateStr]!['max'] =
        temp > dailyMap[dateStr]!['max'] ? temp : dailyMap[dateStr]!['max'];
        dailyMap[dateStr]!['min'] =
        temp < dailyMap[dateStr]!['min'] ? temp : dailyMap[dateStr]!['min'];
      } else {
        dailyMap[dateStr] = {'max': temp, 'min': temp, 'weather': weather};
      }
    }

    return dailyMap.entries
        .map((e) => {
      'dt': DateTime.parse(e.key).millisecondsSinceEpoch ~/ 1000,
      'temp': {'max': e.value['max'], 'min': e.value['min']},
      'weather': [ {'main': e.value['weather']} ],
    })
        .toList();
  }
}
