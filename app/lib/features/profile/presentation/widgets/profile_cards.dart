import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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
        color: backgroundColor ?? Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor ?? const Color(0xFFEAE5DC)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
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
              Row(
                children: [
                  const Icon(Icons.tune, color: kProfileTerracotta, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Preferensi Kuliner',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2D2522),
                        ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () async {
                  await context.push('/onboarding');
                  await ctrl.load();
                },
                style: TextButton.styleFrom(foregroundColor: kProfileTerracotta),
                child: const Text('Ubah', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const Divider(height: 12),
          _prefRow('Tingkat Pedas', '$spiceLabel (${profile.spiceLevel}/3)', Icons.local_fire_department_outlined),
          _prefRow('Filter Halal', profile.halalOnly ? 'Hanya Halal' : 'Semua', Icons.check_circle_outline),
          _prefRow('Budget', '${formatProfileRupiah(profile.budgetMin)} – ${formatProfileRupiah(profile.budgetMax)}', Icons.wallet_outlined),
          if (profile.cuisines.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text('Masakan Favorit:', style: TextStyle(fontSize: 12, color: Color(0xFF7A6960))),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: profile.cuisines.map((c) {
                final label = kCuisines[c] ?? c;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: kProfileTerracottaLight,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: kProfileTerracotta.withValues(alpha: 0.3)),
                  ),
                  child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: kProfileTerracotta)),
                );
              }).toList(),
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
          Icon(icon, size: 16, color: const Color(0xFFB0A09A)),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF7A6960)))),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2D2522))),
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
              Row(
                children: [
                  const Icon(Icons.auto_graph, color: kProfileGreen, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Profil Selera Awal',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2D2522),
                        ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => confirmResetTasteDialog(context, ctrl),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Reset'),
              ),
            ],
          ),
          Text(
            'Dibentuk otomatis dari onboarding untuk menyajikan rekomendasi.',
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
          const Divider(height: 16),
          if (profile.tasteProfile.isEmpty)
            const Text('Profil selera masih kosong.')
          else
            Column(
              children: profile.tasteProfile
                  .where((t) => !{'halal', 'murah', 'sedang', 'mahal'}.contains(t.tagKey.toLowerCase()))
                  .take(6)
                  .map((t) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 90,
                        child: Text(kCuisines[t.tagKey] ?? t.tagKey,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: t.weight,
                            minHeight: 8,
                            backgroundColor: kProfileGreenLight,
                            valueColor: const AlwaysStoppedAnimation<Color>(kProfileGreen),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        t.weight.toStringAsFixed(2),
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: kProfileGreen),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: kProfileGreen,
                side: const BorderSide(color: kProfileGreen),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.insights, size: 18),
              label: const Text('Buka Layar Seleraku Lengkap'),
              onPressed: () => context.push('/taste-profile'),
            ),
          ),
        ],
      ),
    );
  }
}
