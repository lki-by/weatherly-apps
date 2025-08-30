import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class DetailWeatherScreen extends StatefulWidget {
  final Map<String, dynamic> data;

  const DetailWeatherScreen({super.key, required this.data});

  @override
  State<DetailWeatherScreen> createState() => _DetailWeatherScreenState();
}

class _DetailWeatherScreenState extends State<DetailWeatherScreen> {
  late Map<String, dynamic> weatherData;
  Timer? _timer;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    weatherData = Map<String, dynamic>.from(widget.data);
    _startAutoRefresh();
    _fetchWeather();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startAutoRefresh() {
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      _fetchWeather();
    });
  }

  Future<void> _fetchWeather() async {
    setState(() {
      _loading = true;
    });
    try {
      // Ambil data terbaru berdasarkan city
      final city = weatherData['city'];
      final apiKey = "70e46e114eb35bfe0f585883fb90f533";
      final url =
          "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric";
      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          weatherData = {
            "city": data['name'],
            "current": {
              "temp": (data['main']['temp'] as num).toDouble(),
              "weather": data['weather'],
              "wind_speed": (data['wind']['speed'] as num).toDouble(),
              "uvi":
                  ((data['main']['temp'] as num).toDouble()) / 10, // dummy UVI
            },
            "hourly": [
              {
                "dt": data['dt'],
                "temp": (data['main']['temp'] as num).toDouble(),
                "weather": data['weather'],
              },
              // Dummy hourly, bisa diisi lebih baik jika pakai OneCall API
            ],
          };
        });
      }
    } catch (_) {}
    setState(() {
      _loading = false;
    });
  }

  void _shareWeather() {
    final current = weatherData['current'] ?? {};
    final city = weatherData['city'] ?? "Unknown";
    final temp = (current['temp'] ?? 0).toDouble();
    final condition =
        (current['weather'] is List && (current['weather'] as List).isNotEmpty)
            ? (current['weather'] as List)[0]['main']
            : "Unknown";
    Share.share("Weather in $city: $temp°C, $condition. #WeatherlyApp");
  }

  @override
  Widget build(BuildContext context) {
    final current = weatherData['current'] ?? {};
    final hourly = weatherData['hourly'] ?? [];

    final city = weatherData['city'] ?? "Unknown";
    final temp = (current['temp'] ?? 0).toDouble();
    final condition =
        (current['weather'] != null && current['weather'].isNotEmpty)
            ? current['weather'][0]['main']
            : "Unknown";
    final icon = (current['weather'] != null && current['weather'].isNotEmpty)
        ? current['weather'][0]['icon']
        : "01d";
    final wind = (current['wind_speed'] ?? 0).toDouble();
    final uvi = (current['uvi'] ?? 0).toDouble();

    // Info tambahan
    final humidity = current['humidity'] ??
        weatherData['details']?['main']?['humidity'] ??
        0;
    final pressure = current['pressure'] ??
        weatherData['details']?['main']?['pressure'] ??
        0;
    final sys = weatherData['details']?['sys'] ?? {};
    final sunrise = sys['sunrise'] != null
        ? DateFormat.Hm()
            .format(DateTime.fromMillisecondsSinceEpoch(sys['sunrise'] * 1000))
        : "-";
    final sunset = sys['sunset'] != null
        ? DateFormat.Hm()
            .format(DateTime.fromMillisecondsSinceEpoch(sys['sunset'] * 1000))
        : "-";

    // Ambil latitude & longitude jika ada
    double? lat;
    double? lon;
    if (weatherData['details'] != null) {
      lat = weatherData['details']['coord']?['lat']?.toDouble();
      lon = weatherData['details']['coord']?['lon']?.toDouble();
    } else if (weatherData['latitude'] != null &&
        weatherData['longitude'] != null) {
      lat = weatherData['latitude']?.toDouble();
      lon = weatherData['longitude']?.toDouble();
    }

    return Scaffold(
      backgroundColor: const Color(0xFF6A4DFF),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: const FaIcon(FontAwesomeIcons.arrowLeft,
                            color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            city,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1.1,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            DateFormat('EEEE, d MMM').format(DateTime.now()),
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: _loading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const FaIcon(FontAwesomeIcons.rotate,
                              color: Colors.white),
                      tooltip: "Refresh",
                      onPressed: _loading ? null : _fetchWeather,
                    ),
                    IconButton(
                      icon: const FaIcon(FontAwesomeIcons.shareNodes,
                          color: Colors.white),
                      tooltip: "Share",
                      onPressed: _shareWeather,
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // Tampilkan lokasi jika ada
                if (lat != null && lon != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      "Lat: ${lat.toStringAsFixed(4)}, Lon: ${lon.toStringAsFixed(4)}",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                // Icon + Temp + Condition
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.13),
                    borderRadius: BorderRadius.circular(32),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Image.network(
                    "https://openweathermap.org/img/wn/$icon@4x.png",
                    width: 120,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "${temp.toStringAsFixed(0)}°C",
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  condition,
                  style: const TextStyle(fontSize: 22, color: Colors.white70),
                ),

                const SizedBox(height: 20),

                // UV & Wind
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepPurple.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          const FaIcon(FontAwesomeIcons.solidSun,
                              color: Colors.yellow, size: 28),
                          const SizedBox(height: 6),
                          Text("$uvi",
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 20)),
                          const Text("UV Index",
                              style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                      Container(width: 1, height: 50, color: Colors.white24),
                      Column(
                        children: [
                          const FaIcon(FontAwesomeIcons.wind,
                              color: Colors.white, size: 28),
                          const SizedBox(height: 6),
                          Text("${wind.toStringAsFixed(1)} m/s",
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 20)),
                          const Text("Wind",
                              style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Info tambahan
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _infoTile(Icons.water_drop, "$humidity%", "Humidity"),
                    _infoTile(Icons.compress, "$pressure hPa", "Pressure"),
                    _infoTile(Icons.wb_twilight, sunrise, "Sunrise"),
                    _infoTile(Icons.nights_stay, sunset, "Sunset"),
                  ],
                ),
                const SizedBox(height: 18),

                // Mini chart suhu hourly
                if (hourly.isNotEmpty)
                  SizedBox(
                    height: 60,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(hourly.length, (i) {
                        final t = (hourly[i]['temp'] ?? 0).toDouble();
                        return Container(
                          width: 18,
                          height: 20 + ((t * 2).clamp(10, 50) as double),
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Center(
                            child: Text(
                              "${t.toStringAsFixed(0)}°",
                              style: const TextStyle(
                                  fontSize: 10, color: Colors.deepPurple),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                if (hourly.isEmpty)
                  const Text(
                    "No hourly data available",
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                const SizedBox(height: 10),

                // Hourly Forecast
                SizedBox(
                  height: 160,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: hourly.length >= 5 ? 5 : hourly.length,
                    itemBuilder: (context, index) {
                      final hourData = hourly[index];
                      final dt = DateTime.fromMillisecondsSinceEpoch(
                          hourData['dt'] * 1000);
                      final time =
                          index == 0 ? "NOW" : DateFormat('h a').format(dt);
                      final temp = (hourData['temp'] ?? 0).toDouble();
                      final icon = hourData['weather'][0]['icon'];

                      return Container(
                        width: 80,
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.deepPurple.withOpacity(0.08),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(time,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 14)),
                            Image.network(
                              "https://openweathermap.org/img/wn/$icon.png",
                              width: 40,
                            ),
                            Text("${temp.toStringAsFixed(0)}°C",
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 16)),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                const Icon(Icons.keyboard_arrow_down, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String value, String label) {
    return Column(
      children: [
        FaIcon(icon, color: Colors.white, size: 22),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 13)),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }
}
