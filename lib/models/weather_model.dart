class WeatherModel {
  final String city;
  final double temp;
  final String main;
  final double wind;
  final double lat;
  final double lon;
  final List<HourlyForecast> hourly;

  WeatherModel({
    required this.city,
    required this.temp,
    required this.main,
    required this.wind,
    required this.lat,
    required this.lon,
    required this.hourly,
  });
}

class HourlyForecast {
  final DateTime time;
  final double temp;
  final String main;
  HourlyForecast(this.time, this.temp, this.main);
}
