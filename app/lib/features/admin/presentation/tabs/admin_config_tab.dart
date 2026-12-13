import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_chips.dart';
import '../../../../core/widgets/app_feedback_widgets.dart';
import '../widgets/admin_cards.dart';

class AdminConfigTab extends StatelessWidget {
  final double wTaste;
  final double wWeather;
  final double wTime;
  final double wDistance;
  final double wBudget;
  final ValueChanged<double> onTasteChanged;
  final ValueChanged<double> onWeatherChanged;
  final ValueChanged<double> onTimeChanged;
  final ValueChanged<double> onDistanceChanged;
  final ValueChanged<double> onBudgetChanged;
  final VoidCallback onSaveConfig;
  final VoidCallback onLogout;

  const AdminConfigTab({
    super.key,
    required this.wTaste,
    required this.wWeather,
    required this.wTime,
    required this.wDistance,
    required this.wBudget,
    required this.onTasteChanged,
    required this.onWeatherChanged,
    required this.onTimeChanged,
    required this.onDistanceChanged,
    required this.onBudgetChanged,
    required this.onSaveConfig,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final total = wTaste + wWeather + wTime + wDistance + wBudget;
    final isTotalValid = (total - 1.0).abs() <= 0.02;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: adminElevatedCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWeightSlider('Selera', wTaste, onTasteChanged),
              _buildWeightSlider('Cuaca', wWeather, onWeatherChanged),
              _buildWeightSlider('Waktu makan', wTime, onTimeChanged),
              _buildWeightSlider('Jarak', wDistance, onDistanceChanged),
              _buildWeightSlider('Budget', wBudget, onBudgetChanged),
              const SizedBox(height: 8),
              if (isTotalValid)
                TagPill(label: 'Total ${(total * 100).toStringAsFixed(0)}%', variant: TagPillVariant.yellow)
              else ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Total ${(total * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.danger),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Total bobot wajib tepat 100% agar dapat disimpan.',
                  style: TextStyle(color: AppColors.danger, fontSize: 12),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: adminElevatedCardDecoration(),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Aturan cuaca', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.ink)),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Hujan atau mendung', style: TextStyle(fontSize: 13, color: AppColors.muted)),
                  Text('kuah dan hangat naik', style: TextStyle(fontSize: 13, color: AppColors.orangeText, fontWeight: FontWeight.w800)),
                ],
              ),
              Divider(height: 20, color: AppColors.border),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Panas 32°C ke atas', style: TextStyle(fontSize: 13, color: AppColors.muted)),
                  Text('dingin naik', style: TextStyle(fontSize: 13, color: AppColors.brown, fontWeight: FontWeight.w800)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        PrimaryButton(
          label: 'Simpan perubahan',
          onPressed: isTotalValid ? onSaveConfig : null,
        ),
        const SizedBox(height: 12),
        DangerOutlineButton(
          label: 'Keluar dari Akun Admin',
          icon: Icons.logout,
          onPressed: onLogout,
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildWeightSlider(String label, double value, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.ink)),
            Text('${(value * 100).toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.ink)),
          ],
        ),
        AppSlider(value: value, min: 0.0, max: 1.0, divisions: 20, onChanged: onChanged),
      ],
    );
  }
}
