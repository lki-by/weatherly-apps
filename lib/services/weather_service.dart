import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  // Put your OpenWeather API key here
  static const String apiKey = '70e46e114eb35bfe0f585883fb90f533';

  Future<WeatherModel> fetchByCity(String city) async {
    final urlCurrent = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric');
    final res = await http.get(urlCurrent);
    if (res.statusCode != 200) {
      throw Exception('Failed to load weather for $city');
    }
    final data = jsonDecode(res.body);
    final lat = (data['coord']['lat'] as num).toDouble();
    final lon = (data['coord']['lon'] as num).toDouble();

    // 3-hourly forecast for next hours
    final urlForecast = Uri.parse(
        'https://api.openweathermap.org/data/2.5/forecast?lat=$lat&lon=$lon&appid=$apiKey&units=metric&cnt=6');
    final resF = await http.get(urlForecast);
    List<HourlyForecast> hourly = [];
    if (resF.statusCode == 200) {
      final list = (jsonDecode(resF.body)['list'] as List);
      hourly = list.map((e) {
        return HourlyForecast(
          DateTime.fromMillisecondsSinceEpoch((e['dt'] as int) * 1000),
          (e['main']['temp'] as num).toDouble(),
          e['weather'][0]['main'] as String,
        );
      }).toList();
    }

    return WeatherModel(
      city: data['name'],
      temp: (data['main']['temp'] as num).toDouble(),
      main: data['weather'][0]['main'],
      wind: (data['wind']['speed'] as num).toDouble(),
      lat: lat,
      lon: lon,
      hourly: hourly,
    );
  }

  Future<WeatherModel> fetchByLocation(double lat, double lon) async {
    final urlCurrent = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric');
    final res = await http.get(urlCurrent);
    if (res.statusCode != 200) {
      throw Exception('Failed to load weather for location');
    }
    final data = jsonDecode(res.body);

    // 3-hourly forecast for next hours
    final urlForecast = Uri.parse(
        'https://api.openweathermap.org/data/2.5/forecast?lat=$lat&lon=$lon&appid=$apiKey&units=metric&cnt=6');
    final resF = await http.get(urlForecast);
    List<HourlyForecast> hourly = [];
    if (resF.statusCode == 200) {
      final list = (jsonDecode(resF.body)['list'] as List);
      hourly = list.map((e) {
        return HourlyForecast(
          DateTime.fromMillisecondsSinceEpoch((e['dt'] as int) * 1000),
          (e['main']['temp'] as num).toDouble(),
          e['weather'][0]['main'] as String,
        );
      }).toList();
    }

    return WeatherModel(
      city: data['name'],
      temp: (data['main']['temp'] as num).toDouble(),
      main: data['weather'][0]['main'],
      wind: (data['wind']['speed'] as num).toDouble(),
      lat: lat,
      lon: lon,
      hourly: hourly,
    );
  }
}
