import 'package:flutter/material.dart';
import '../../domain/context_model.dart';

class WeatherContextBanner extends StatelessWidget {
  final ContextModel contextModel;

  const WeatherContextBanner({super.key, required this.contextModel});

  @override
  Widget build(BuildContext context) {
    final w = contextModel.weather;

    final IconData weatherIcon = switch (w.condition) {
      'RAIN' => Icons.thunderstorm,
      'HOT' => Icons.wb_sunny,
      'CLOUDY' => Icons.cloud,
      _ => Icons.wb_sunny_outlined,
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFC84825),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFC84825).withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(weatherIcon, color: Colors.white, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${w.description.isNotEmpty ? w.description : 'Cerah'}, ${w.temp}°C — ${contextModel.greeting}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Rekomendasi untuk kamu sekarang',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
