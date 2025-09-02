import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class WeatherController extends GetxController {
  final isLoading = false.obs;
  final weatherData = <String, dynamic>{}.obs;
  final nearestLocations = <Map<String, dynamic>>[].obs;
  final popularWeather = <Map<String, dynamic>>[].obs;

  final String apiKey = "70e46e114eb35bfe0f585883fb90f533";

  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    fetchWeather("Jakarta"); // initial city
    getPopularWeather();
    _startAutoRefresh();
  }

  void _startAutoRefresh() {
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (weatherData['city'] != null) {
        fetchWeather(weatherData['city']);
      }
    });
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  Future<void> fetchWeather(String city) async {
    try {
      isLoading.value = true;
      final url = Uri.parse(
          "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric");
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        weatherData.value = {
          'city': data['name'],
          'temp': (data['main']['temp'] as num?)?.round(),
          'description': data['weather'][0]['description'],
          'icon': data['weather'][0]['icon'],
          'lat': data['coord']['lat'],
          'lon': data['coord']['lon'],
          'raw': data,
        };
        // fetch nearest based on coord
        await fetchNearest(weatherData['lat'], weatherData['lon']);
      } else {
        print('fetchWeather error: ${res.body}');
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchNearest(double lat, double lon) async {
    try {
      final url = Uri.parse(
          "https://api.openweathermap.org/data/2.5/find?lat=$lat&lon=$lon&cnt=5&appid=$apiKey&units=metric");
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final list = (data['list'] as List)
            .map<Map<String, dynamic>>((e) => {
                  'city': e['name'],
                  'temp': (e['main']['temp'] as num?)?.round(),
                  'description': e['weather'][0]['description'],
                  'icon': e['weather'][0]['icon'],
                  'raw': e,
                })
            .toList();
        nearestLocations.assignAll(list);
      } else {
        print('fetchNearest error: ${res.body}');
      }
    } catch (e) {
      print('fetchNearest exception: $e');
    }
  }

  Future<void> getPopularWeather() async {
    // read list of city names from asset-like file (shipped in /lib/popular_cities.txt)
    final cities = [
      'Jakarta',
      'Bandung',
      'Surabaya',
      'Medan',
      'Yogyakarta',
      'Denpasar',
      'Makassar',
      'Semarang',
      'Balikpapan',
      'Lampung',
      'Palembang',
      'Pontianak',
      'Manado',
      'Malang',
      'Padang'
    ];
    final List<Map<String, dynamic>> result = [];
    for (final city in cities) {
      try {
        final url = Uri.parse(
            "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric");
        final res = await http.get(url);
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          result.add({
            'city': data['name'],
            'temp': (data['main']['temp'] as num?)?.round(),
            'description': data['weather'][0]['description'],
            'icon': data['weather'][0]['icon'],
            'raw': data,
          });
        }
      } catch (_) {}
    }
    popularWeather.assignAll(result);
  }
}
