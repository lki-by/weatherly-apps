import 'package:flutter/material.dart';
import '../models/weather_model.dart';

class WeatherCard extends StatelessWidget {
  final WeatherModel data;
  final VoidCallback? onTap;
  const WeatherCard({super.key, required this.data, this.onTap});

  IconData _iconFor(String main) {
    switch (main.toLowerCase()) {
      case 'thunderstorm':
        return Icons.thunderstorm;
      case 'rain':
      case 'drizzle':
        return Icons.water_drop;
      case 'clouds':
        return Icons.cloud;
      case 'clear':
        return Icons.wb_sunny;
      default:
        return Icons.cloud_queue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF5D4BE0), Color(0xFF7B5BEE)],
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.city,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${data.temp.toStringAsFixed(0)}° C',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    data.main,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            Icon(_iconFor(data.main), color: Colors.white, size: 64),
          ],
        ),
      ),
    );
  }
}
