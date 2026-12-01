import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../domain/user_profile_model.dart';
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
          SnackBar(
            content: Text(next.message!),
            behavior: SnackBarBehavior.floating,
            backgroundColor: kProfileGreen,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: kProfileCream,
      body: state.profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: kProfileTerracotta),
                const SizedBox(height: 12),
                const Text('Gagal memuat profil',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('$err', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: kProfileTerracotta),
                  onPressed: () => ctrl.load(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
        data: (profile) => RefreshIndicator(
          color: kProfileTerracotta,
          onRefresh: () => ctrl.load(),
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                backgroundColor: kProfileTerracotta,
                foregroundColor: Colors.white,
                flexibleSpace: FlexibleSpaceBar(
                  background: _buildHeaderBanner(context, profile, ctrl),
                  collapseMode: CollapseMode.pin,
                ),
                title: const Text(
                  'Profil & Pengaturan',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                centerTitle: true,
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _sectionLabel('🍽️ Preferensi Kuliner'),
                    const SizedBox(height: 8),
                    ProfilePreferencesCard(profile: profile, ctrl: ctrl),
                    const SizedBox(height: 20),
                    _sectionLabel('📊 Profil Seleraku'),
                    const SizedBox(height: 8),
                    ProfileTasteCard(profile: profile, ctrl: ctrl),
                    const SizedBox(height: 20),
                    _sectionLabel('📍 Radius Pencarian'),
                    const SizedBox(height: 8),
                    ProfileRadiusCard(radiusKm: state.searchRadiusKm, ctrl: ctrl),
                    const SizedBox(height: 20),
                    _sectionLabel('🔔 Notifikasi'),
                    const SizedBox(height: 8),
                    const ProfileNotificationCard(),
                    const SizedBox(height: 20),
                    if (profile.role == 'ADMIN') ...[
                      _sectionLabel('🛡️ Mode Admin'),
                      const SizedBox(height: 8),
                      const ProfileAdminCard(),
                      const SizedBox(height: 20),
                    ],
                    OutlinedButton.icon(
                      onPressed: () async {
                        await ref.read(authControllerProvider.notifier).logout();
                        if (context.mounted) context.go('/login');
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        side: const BorderSide(color: kProfileTerracotta),
                        foregroundColor: kProfileTerracotta,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.logout),
                      label: const Text('Keluar dari Akun', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton.icon(
                        onPressed: () => confirmDeleteAccountDialog(context, ctrl),
                        icon: const Icon(Icons.delete_forever, color: Colors.red, size: 18),
                        label: const Text('Hapus Akun Permanen', style: TextStyle(color: Colors.red, fontSize: 13)),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderBanner(
    BuildContext context,
    UserProfileModel profile,
    ProfileController ctrl,
  ) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [kProfileTerracotta, Color(0xFFB33A1A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 44),
                GestureDetector(
                  onTap: () => ctrl.uploadPhoto(),
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        backgroundImage: profile.photoUrl != null
                            ? _buildImageProvider(profile.photoUrl!)
                            : null,
                        child: profile.photoUrl == null
                            ? Text(
                                profile.name.isNotEmpty ? profile.name[0].toUpperCase() : 'U',
                                style: const TextStyle(
                                  fontSize: 38,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              )
                            : null,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: kProfileGreen,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => showEditNameDialog(context, profile.name, ctrl),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        profile.name,
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.edit_outlined, color: Colors.white70, size: 18),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  profile.email,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: profile.role == 'ADMIN' ? kProfileGreen : Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    profile.role,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  ImageProvider _buildImageProvider(String url) {
    if (url.startsWith('data:')) {
      final base64Data = url.split(',').last;
      return MemoryImage(base64Decode(base64Data));
    }
    return NetworkImage(url);
  }

  Widget _sectionLabel(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF7A6960)),
    );
  }
}
