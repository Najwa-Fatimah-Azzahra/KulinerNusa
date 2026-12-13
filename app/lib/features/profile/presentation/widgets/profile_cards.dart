import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_chips.dart';
import '../../../../core/widgets/app_feedback_widgets.dart';
import '../../../onboarding/presentation/providers/onboarding_controller.dart';
import '../../domain/user_profile_model.dart';
import '../providers/profile_controller.dart';
import 'profile_dialogs.dart';

String formatProfileRupiah(int val) {
  if (val >= 1000) return 'Rp ${val ~/ 1000}rb';
  return 'Rp $val';
}

class ProfileCardContainer extends StatelessWidget {
  final Widget child;
  final Color? borderColor;
  final Color? backgroundColor;

  const ProfileCardContainer({
    super.key,
    required this.child,
    this.borderColor,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor ?? AppColors.border),
      ),
      child: child,
    );
  }
}

class ProfilePreferencesCard extends StatelessWidget {
  final UserProfileModel profile;
  final ProfileController ctrl;

  const ProfilePreferencesCard({super.key, required this.profile, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final spiceLabel = profile.spiceLevel < kSpiceLabels.length
        ? kSpiceLabels[profile.spiceLevel]
        : 'Level ${profile.spiceLevel}';

    return ProfileCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.tune, color: AppColors.brown, size: 20),
                  SizedBox(width: 8),
                  Text('Preferensi Kuliner', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                ],
              ),
              TextButton(
                onPressed: () async {
                  await context.push('/onboarding');
                  await ctrl.load();
                },
                child: const Text('Ubah', style: TextStyle(color: AppColors.orangeText, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const Divider(height: 12, color: AppColors.border),
          _prefRow('Tingkat Pedas', '$spiceLabel (${profile.spiceLevel}/3)', Icons.local_fire_department_outlined),
          _prefRow('Filter Halal', profile.halalOnly ? 'Hanya Halal' : 'Semua', Icons.check_circle_outline),
          _prefRow('Budget', '${formatProfileRupiah(profile.budgetMin)} – ${formatProfileRupiah(profile.budgetMax)}', Icons.wallet_outlined),
          if (profile.cuisines.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text('Masakan Favorit:', style: TextStyle(fontSize: 12, color: AppColors.muted)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: profile.cuisines.map((c) => TagPill(label: kCuisines[c] ?? c, variant: TagPillVariant.cream)).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _prefRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.muted),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.muted))),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink)),
        ],
      ),
    );
  }
}

class ProfileTasteCard extends StatelessWidget {
  final UserProfileModel profile;
  final ProfileController ctrl;

  const ProfileTasteCard({super.key, required this.profile, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return ProfileCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_graph, color: AppColors.brown, size: 20),
                  SizedBox(width: 8),
                  Text('Profil Selera Awal', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                ],
              ),
              TextButton(
                onPressed: () => confirmResetTasteDialog(context, ctrl),
                child: const Text('Reset', style: TextStyle(color: AppColors.orangeText, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const Text(
            'Dibentuk otomatis dari onboarding untuk menyajikan rekomendasi.',
            style: TextStyle(fontSize: 11, color: AppColors.muted),
          ),
          const Divider(height: 16, color: AppColors.border),
          if (profile.tasteProfile.isEmpty)
            const Text('Profil selera masih kosong.', style: TextStyle(color: AppColors.muted))
          else
            Column(
              children: profile.tasteProfile
                  .where((t) => !{'halal', 'murah', 'sedang', 'mahal'}.contains(t.tagKey.toLowerCase()))
                  .take(6)
                  .map((t) {
                final label = kCuisines[t.tagKey] ?? t.tagKey;
                final barColor = t.tagKey.toLowerCase().contains('pedas')
                    ? AppColors.orange
                    : (t.tagKey.toLowerCase().contains('hangat') || t.tagKey.toLowerCase().contains('manis')
                        ? AppColors.yellow
                        : AppColors.brown);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TasteBar(
                    label: label,
                    value: t.weight,
                    valueText: t.weight.toStringAsFixed(2),
                    fillColor: barColor,
                  ),
                );
              }).toList(),
            ),
          const SizedBox(height: 8),
          OutlineButton(
            label: 'Buka Layar Seleraku Lengkap',
            icon: Icons.insights,
            onPressed: () => context.push('/taste-profile'),
          ),
        ],
      ),
    );
  }
}
