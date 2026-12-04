import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_feedback_widgets.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../providers/profile_controller.dart';
import '../widgets/profile_cards.dart';
import '../widgets/profile_dialogs.dart';
import '../widgets/profile_settings_cards.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileControllerProvider);
    final ctrl = ref.read(profileControllerProvider.notifier);

    ref.listen(profileControllerProvider, (_, next) {
      if (next.message != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.message!), behavior: SnackBarBehavior.floating),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: state.profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: AppColors.danger),
                const SizedBox(height: 12),
                const Text('Gagal memuat profil', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.ink)),
                const SizedBox(height: 8),
                Text('$err', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                const SizedBox(height: 16),
                PrimaryButton(label: 'Coba Lagi', icon: Icons.refresh, fullWidth: false, onPressed: () => ctrl.load()),
              ],
            ),
          ),
        ),
        data: (profile) {
          final initials = profile.name.isNotEmpty ? profile.name[0].toUpperCase() : 'U';
          return RefreshIndicator(
            onRefresh: () => ctrl.load(),
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                AppHeader.profile(
                  initials: initials,
                  name: profile.name,
                  email: profile.email,
                  roleLabel: profile.role,
                  avatarImage: profile.photoUrl != null ? _buildImageProvider(profile.photoUrl!) : null,
                  onAvatarTap: () => ctrl.uploadPhoto(),
                  onNameTap: () => showEditNameDialog(context, profile.name, ctrl),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel('Preferensi Kuliner'),
                      const SizedBox(height: 8),
                      ProfilePreferencesCard(profile: profile, ctrl: ctrl),
                      const SizedBox(height: 20),
                      const _SectionLabel('Profil Seleraku'),
                      const SizedBox(height: 8),
                      ProfileTasteCard(profile: profile, ctrl: ctrl),
                      const SizedBox(height: 20),
                      const _SectionLabel('Radius Pencarian'),
                      const SizedBox(height: 8),
                      ProfileRadiusCard(radiusKm: state.searchRadiusKm, ctrl: ctrl),
                      const SizedBox(height: 20),
                      const _SectionLabel('Notifikasi'),
                      const SizedBox(height: 8),
                      const ProfileNotificationCard(),
                      const SizedBox(height: 20),
                      const _SectionLabel('Kontribusi Tempat'),
                      const SizedBox(height: 8),
                      const ProfileSubmissionCard(),
                      const SizedBox(height: 20),
                      if (profile.role == 'ADMIN') ...[
                        const _SectionLabel('Mode Admin'),
                        const SizedBox(height: 8),
                        const ProfileAdminCard(),
                        const SizedBox(height: 20),
                      ],
                      PrimaryButton(
                        label: 'Keluar dari Akun',
                        icon: Icons.logout,
                        onPressed: () async {
                          await ref.read(authControllerProvider.notifier).logout();
                          if (context.mounted) context.go('/login');
                        },
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: TextButton.icon(
                          onPressed: () => confirmDeleteAccountDialog(context, ctrl),
                          icon: const Icon(Icons.delete_forever, color: AppColors.danger, size: 18),
                          label: const Text('Hapus Akun Permanen', style: TextStyle(color: AppColors.danger, fontSize: 13, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 3,
        items: const [
          AppBottomNavItem(label: 'Beranda', icon: Icons.home_outlined, activeIcon: Icons.home),
          AppBottomNavItem(label: 'Jelajah', icon: Icons.map_outlined, activeIcon: Icons.map),
          AppBottomNavItem(label: 'Makan Apa', icon: Icons.restaurant_outlined, activeIcon: Icons.restaurant),
          AppBottomNavItem(label: 'Profil', icon: Icons.person_outline, activeIcon: Icons.person),
        ],
        onTap: (idx) {
          switch (idx) {
            case 0:
              context.go('/home');
            case 1:
              context.push('/explore');
            case 2:
              context.push('/what-to-eat');
          }
        },
      ),
    );
  }

  ImageProvider? _buildImageProvider(String url) {
    if (url.startsWith('data:')) {
      try {
        return MemoryImage(base64Decode(url.split(',').last));
      } catch (_) {
        return null;
      }
    }
    return NetworkImage(url);
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;

  const _SectionLabel(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.muted),
    );
  }
}
