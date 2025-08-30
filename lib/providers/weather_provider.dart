import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class WeatherProvider with ChangeNotifier {
  final _service = WeatherService();
  bool loading = false;
  WeatherModel? jakarta;
  WeatherModel? bandung;
  WeatherModel? lampung;

  Future<void> bootstrap() async {
    await loadAll();
  }

  Future<void> loadAll() async {
    loading = true;
    notifyListeners();
    try {
      jakarta = await _service.fetchByCity('Jakarta');
      bandung = await _service.fetchByCity('Bandung');
      lampung = await _service.fetchByCity('Bandar Lampung');
    } catch (_) {}
    loading = false;
    notifyListeners();
  }
}
