import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_chips.dart';
import '../../../../core/widgets/app_feedback_widgets.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../onboarding/presentation/providers/onboarding_controller.dart';
import '../../data/profile_service.dart';

class TasteProfileScreen extends StatefulWidget {
  const TasteProfileScreen({super.key});

  @override
  State<TasteProfileScreen> createState() => _TasteProfileScreenState();
}

class _TasteProfileScreenState extends State<TasteProfileScreen> {
  final _service = ProfileService();
  late Future<Map<String, dynamic>> _profileFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _profileFuture = _service.getTasteProfileVisualization();
    });
  }

  Future<void> _handleReset() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Profil Selera?'),
        content: const Text(
          'Profil seleramu yang dipelajari dari riwayat interaksi akan dihapus dan kembali ke preferensi awal.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _service.resetTasteProfile();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profil selera berhasil direset')),
          );
          _load();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal mereset profil: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AppHeader.back(title: 'Seleraku', onRefresh: _load),
          Expanded(
            child: FutureBuilder<Map<String, dynamic>>(
              future: _profileFuture,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Gagal memuat profil: ${snap.error}', style: const TextStyle(color: AppColors.muted)),
                        const SizedBox(height: 12),
                        PrimaryButton(label: 'Coba Lagi', fullWidth: false, onPressed: _load),
                      ],
                    ),
                  );
                }

                final data = snap.data ?? {};
                final attrs = (data['attributes'] as Map<String, dynamic>?) ?? {};
                final topCuisines = (data['topCuisines'] as List<dynamic>?) ?? [];

                final pedas = (attrs['pedas'] as num?)?.toDouble() ?? 0.33;
                final kuah = (attrs['kuah'] as num?)?.toDouble() ?? 0.50;
                final manis = (attrs['manis'] as num?)?.toDouble() ?? 0.50;
                final gurih = (attrs['gurih'] as num?)?.toDouble() ?? 0.70;
                final dingin = (attrs['dingin'] as num?)?.toDouble() ?? 0.40;

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const Text('Seleraku', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.ink)),
                    const SizedBox(height: 4),
                    const Text(
                      'Profil belajar dari favorit dan ulasanmu',
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          _tasteRow('Pedas', pedas, AppColors.orange),
                          const SizedBox(height: 12),
                          _tasteRow('Berkuah', kuah, AppColors.brown),
                          const SizedBox(height: 12),
                          _tasteRow('Manis', manis, AppColors.yellow),
                          const SizedBox(height: 12),
                          _tasteRow('Gurih', gurih, AppColors.brown),
                          const SizedBox(height: 12),
                          _tasteRow('Dingin', dingin, AppColors.brown),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text('Masakan Teratas', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.ink)),
                    const SizedBox(height: 10),
                    if (topCuisines.isEmpty)
                      const Text('Belum ada preferensi spesifik', style: TextStyle(color: AppColors.muted, fontSize: 12))
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: topCuisines.map((c) {
                          final map = c as Map<String, dynamic>;
                          final rawName = map['name'] as String? ?? '';
                          return TagPill(label: kCuisines[rawName] ?? rawName, variant: TagPillVariant.cream);
                        }).toList(),
                      ),
                    const SizedBox(height: 28),
                    OutlineButton(
                      label: 'Edit Preferensi',
                      onPressed: () async {
                        await context.push('/onboarding');
                        _load();
                      },
                    ),
                    const SizedBox(height: 10),
                    DangerOutlineButton(
                      label: 'Reset Profil Selera',
                      onPressed: _handleReset,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _tasteRow(String label, double value, Color color) {
    final pct = (value.clamp(0.0, 1.0) * 100).toInt();
    return TasteBar(label: label, value: value, valueText: '$pct%', fillColor: color);
  }
}
