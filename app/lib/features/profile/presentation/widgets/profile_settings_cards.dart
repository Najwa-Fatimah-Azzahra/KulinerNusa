import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../providers/profile_controller.dart';
import '../screens/notification_settings_screen.dart';
import 'profile_cards.dart';
import 'profile_dialogs.dart';

class ProfileRadiusCard extends StatelessWidget {
  final int radiusKm;
  final ProfileController ctrl;

  const ProfileRadiusCard({super.key, required this.radiusKm, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return ProfileCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.near_me_outlined, color: kProfileTerracotta, size: 20),
              const SizedBox(width: 8),
              Text(
                'Radius Pencarian Default',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D2522),
                    ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Jarak pencarian tempat kuliner di sekitarmu: $radiusKm km',
            style: const TextStyle(fontSize: 12, color: Color(0xFF7A6960)),
          ),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: kProfileTerracotta,
              thumbColor: kProfileTerracotta,
              inactiveTrackColor: kProfileTerracottaLight,
              overlayColor: kProfileTerracotta.withValues(alpha: 0.15),
            ),
            child: Slider(
              value: radiusKm.toDouble(),
              min: 1,
              max: 25,
              divisions: 24,
              label: '$radiusKm km',
              onChanged: (val) => ctrl.setRadius(val.round()),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileNotificationCard extends StatelessWidget {
  const ProfileNotificationCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileCardContainer(
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(color: kProfileGreenLight, shape: BoxShape.circle),
          child: const Icon(Icons.notifications_active_outlined, color: kProfileGreen, size: 22),
        ),
        title: const Text('Pengingat Jam Makan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: const Text('Jadwal sarapan, makan siang & malam', style: TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, color: kProfileGreen),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NotificationSettingsScreen()),
        ),
      ),
    );
  }
}

class ProfileAdminCard extends StatelessWidget {
  const ProfileAdminCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileCardContainer(
      borderColor: kProfileTerracotta.withValues(alpha: 0.5),
      backgroundColor: kProfileTerracottaLight,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(color: kProfileTerracotta, shape: BoxShape.circle),
          child: const Icon(Icons.admin_panel_settings, color: Colors.white, size: 22),
        ),
        title: const Text('Dashboard Admin',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: kProfileTerracotta)),
        subtitle: const Text('Verifikasi tempat, moderasi & bobot rekomendasi', style: TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, color: kProfileTerracotta),
        onTap: () => context.push('/admin'),
      ),
    );
  }
}
