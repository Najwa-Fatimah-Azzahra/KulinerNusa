import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/context_model.dart';

class WeatherContextBanner extends StatelessWidget {
  final ContextModel contextModel;

  const WeatherContextBanner({super.key, required this.contextModel});

  @override
  Widget build(BuildContext context) {
    final w = contextModel.weather;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: AppColors.yellow,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${w.temp.round()}°',
                style: const TextStyle(
                  color: AppColors.brownDark,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${w.description.isNotEmpty ? w.description : 'Cerah'} · ${contextModel.greeting}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Rekomendasi disesuaikan dengan cuaca dan jam makan sekarang',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
