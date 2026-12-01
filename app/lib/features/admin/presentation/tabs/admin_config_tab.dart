import 'package:flutter/material.dart';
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
              _buildWeightSlider(context, 'Selera', wTaste, onTasteChanged),
              _buildWeightSlider(context, 'Cuaca', wWeather, onWeatherChanged),
              _buildWeightSlider(context, 'Waktu makan', wTime, onTimeChanged),
              _buildWeightSlider(context, 'Jarak', wDistance, onDistanceChanged),
              _buildWeightSlider(context, 'Budget', wBudget, onBudgetChanged),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isTotalValid ? const Color(0xFFE8F5EE) : const Color(0xFFFCECEC),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Total ${(total * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: isTotalValid ? const Color(0xFF2E6B4D) : const Color(0xFFB92B27),
                  ),
                ),
              ),
              if (!isTotalValid) ...[
                const SizedBox(height: 6),
                const Text(
                  'Total bobot wajib tepat 100% agar dapat disimpan.',
                  style: TextStyle(color: Color(0xFFB92B27), fontSize: 12),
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
              Text('Aturan cuaca', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D2522))),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Hujan atau mendung', style: TextStyle(fontSize: 13, color: Color(0xFF4A423E))),
                  Text('kuah dan hangat naik', style: TextStyle(fontSize: 13, color: Color(0xFF1D5FB8), fontWeight: FontWeight.w600)),
                ],
              ),
              Divider(height: 20, color: Color(0xFFF2ECE4)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Panas 32°C ke atas', style: TextStyle(fontSize: 13, color: Color(0xFF4A423E))),
                  Text('dingin naik', style: TextStyle(fontSize: 13, color: Color(0xFFC84825), fontWeight: FontWeight.w600)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFC84825),
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: isTotalValid ? onSaveConfig : null,
          child: const Text('Simpan perubahan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          icon: const Icon(Icons.logout, color: Color(0xFFA62C22)),
          label: const Text('Keluar dari Akun Admin', style: TextStyle(color: Color(0xFFA62C22), fontWeight: FontWeight.w600)),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFFA62C22)),
            minimumSize: const Size.fromHeight(46),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: onLogout,
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildWeightSlider(BuildContext context, String label, double value, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF2D2522))),
            Text('${(value * 100).toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2D2522))),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: const Color(0xFFC84825),
            inactiveTrackColor: const Color(0xFFF3EBE2),
            thumbColor: const Color(0xFFC84825),
            trackHeight: 6,
          ),
          child: Slider(
            value: value,
            min: 0.0,
            max: 1.0,
            divisions: 20,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
