import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_feedback_widgets.dart';
import '../../../place_submission/presentation/screens/my_submissions_screen.dart';
import '../../../place_submission/presentation/screens/submit_place_screen.dart';
import '../providers/profile_controller.dart';
import '../screens/notification_settings_screen.dart';
import 'profile_cards.dart';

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
          const Row(
            children: [
              Icon(Icons.near_me_outlined, color: AppColors.brown, size: 20),
              SizedBox(width: 8),
              Text('Radius Pencarian Default', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Jarak pencarian tempat kuliner di sekitarmu: $radiusKm km',
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          AppSlider(
            value: radiusKm.toDouble(),
            min: 1,
            max: 25,
            divisions: 24,
            onChanged: (val) => ctrl.setRadius(val.round()),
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
      backgroundColor: AppColors.cream,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(color: AppColors.yellow, shape: BoxShape.circle),
          child: const Icon(Icons.notifications_active_outlined, color: AppColors.brownDark, size: 22),
        ),
        title: const Text('Pengingat Jam Makan', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.ink)),
        subtitle: const Text('Jadwal sarapan, makan siang & malam', style: TextStyle(fontSize: 12, color: AppColors.muted)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.brown),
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
      borderColor: AppColors.brown.withValues(alpha: 0.4),
      backgroundColor: AppColors.cream,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(color: AppColors.brown, shape: BoxShape.circle),
          child: const Icon(Icons.admin_panel_settings, color: Colors.white, size: 22),
        ),
        title: const Text('Dashboard Admin', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.brown)),
        subtitle: const Text('Verifikasi tempat, moderasi & bobot rekomendasi', style: TextStyle(fontSize: 12, color: AppColors.muted)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.brown),
        onTap: () => context.push('/admin'),
      ),
    );
  }
}

class ProfileSubmissionCard extends StatelessWidget {
  const ProfileSubmissionCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileCardContainer(
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(color: AppColors.cream, shape: BoxShape.circle),
              child: const Icon(Icons.add_location_alt_outlined, color: AppColors.brownDark, size: 22),
            ),
            title: const Text('Ajukan tempat', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.ink)),
            subtitle: const Text('Tambahkan tempat kuliner baru untuk diverifikasi', style: TextStyle(fontSize: 12, color: AppColors.muted)),
            trailing: const Icon(Icons.chevron_right, color: AppColors.brown),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SubmitPlaceScreen()),
            ),
          ),
          const Divider(height: 12, color: AppColors.border),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(color: AppColors.creamSoft, shape: BoxShape.circle),
              child: const Icon(Icons.fact_check_outlined, color: AppColors.brownDark, size: 22),
            ),
            title: const Text('Pengajuanku', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.ink)),
            subtitle: const Text('Lihat status tempat yang pernah kamu ajukan', style: TextStyle(fontSize: 12, color: AppColors.muted)),
            trailing: const Icon(Icons.chevron_right, color: AppColors.brown),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MySubmissionsScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
