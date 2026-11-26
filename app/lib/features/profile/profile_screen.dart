import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/user_profile_model.dart';
import '../auth/auth_controller.dart';
import '../onboarding/onboarding_controller.dart';
import 'notification_settings_screen.dart';
import 'profile_controller.dart';

// ── Warna tema ──────────────────────────────────────────────────────────────
const _terracotta = Color(0xFFC84825);
const _terracottaLight = Color(0xFFFBEDDF);
const _green = Color(0xFF2E6B4D);
const _greenLight = Color(0xFFE8F5EE);
const _cream = Color(0xFFFAF6F1);

String rupiah(int val) {
  if (val >= 1000) return 'Rp ${val ~/ 1000}rb';
  return 'Rp $val';
}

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
            backgroundColor: _green,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: _cream,
      body: state.profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: _terracotta),
                const SizedBox(height: 12),
                const Text('Gagal memuat profil',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('$err', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: _terracotta),
                  onPressed: () => ctrl.load(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
        data: (profile) => RefreshIndicator(
          color: _terracotta,
          onRefresh: () => ctrl.load(),
          child: CustomScrollView(
            slivers: [
              // ── Sliver AppBar dengan gradasi & avatar ─────────────
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                backgroundColor: _terracotta,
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
                    // ── Kartu Preferensi Kuliner ──────────────────────
                    _sectionLabel('🍽️ Preferensi Kuliner'),
                    const SizedBox(height: 8),
                    _buildPreferencesCard(context, profile, ctrl),
                    const SizedBox(height: 20),

                    // ── Kartu Profil Selera ───────────────────────────
                    _sectionLabel('📊 Profil Seleraku'),
                    const SizedBox(height: 8),
                    _buildTasteProfileCard(context, profile, ctrl),
                    const SizedBox(height: 20),

                    // ── Radius Pencarian ──────────────────────────────
                    _sectionLabel('📍 Radius Pencarian'),
                    const SizedBox(height: 8),
                    _buildRadiusCard(context, state.searchRadiusKm, ctrl),
                    const SizedBox(height: 20),

                    // ── Notifikasi ────────────────────────────────────
                    _sectionLabel('🔔 Notifikasi'),
                    const SizedBox(height: 8),
                    _buildNotificationCard(context),
                    const SizedBox(height: 20),

                    // ── Admin Panel ───────────────────────────────────
                    if (profile.role == 'ADMIN') ...[
                      _sectionLabel('🛡️ Mode Admin'),
                      const SizedBox(height: 8),
                      _buildAdminCard(context),
                      const SizedBox(height: 20),
                    ],

                    // ── Logout & Hapus Akun ───────────────────────────
                    _buildLogoutButton(context, ref),
                    const SizedBox(height: 8),
                    _buildDeleteAccountButton(context, ctrl),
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

  // ══════════════════════════════════════════════════════════════════════════
  // HEADER BANNER (SliverAppBar background)
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildHeaderBanner(
    BuildContext context,
    UserProfileModel profile,
    ProfileController ctrl,
  ) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_terracotta, Color(0xFFB33A1A)],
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
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 44),

            // ── Avatar dengan tombol kamera ───────────────────────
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
                  // Badge kamera di sudut kanan bawah
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: _green,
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

            // ── Nama + edit ───────────────────────────────────────
            GestureDetector(
              onTap: () => _showEditNameDialog(context, profile.name, ctrl),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    profile.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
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
                color: profile.role == 'ADMIN' ? _green : Colors.white.withValues(alpha: 0.2),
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

  // ══════════════════════════════════════════════════════════════════════════
  // SECTION LABEL
  // ══════════════════════════════════════════════════════════════════════════
  Widget _sectionLabel(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF7A6960)),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // KARTU PREFERENSI KULINER
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildPreferencesCard(BuildContext context, UserProfileModel profile, ProfileController ctrl) {
    final spiceLabel = profile.spiceLevel < kSpiceLabels.length
        ? kSpiceLabels[profile.spiceLevel]
        : 'Level ${profile.spiceLevel}';

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.tune, color: _terracotta, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Preferensi Kuliner',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold, color: const Color(0xFF2D2522)),
                  ),
                ],
              ),
              TextButton(
                onPressed: () async {
                  await context.push('/onboarding');
                  await ctrl.load();
                },
                style: TextButton.styleFrom(foregroundColor: _terracotta),
                child: const Text('Ubah', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const Divider(height: 12),
          _prefRow('Tingkat Pedas', '$spiceLabel (${profile.spiceLevel}/3)', Icons.local_fire_department_outlined),
          _prefRow('Filter Halal', profile.halalOnly ? 'Hanya Halal' : 'Semua', Icons.check_circle_outline),
          _prefRow('Budget', '${rupiah(profile.budgetMin)} – ${rupiah(profile.budgetMax)}', Icons.wallet_outlined),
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
                    color: _terracottaLight,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _terracotta.withValues(alpha: 0.3)),
                  ),
                  child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _terracotta)),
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

  // ══════════════════════════════════════════════════════════════════════════
  // KARTU PROFIL SELERA
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildTasteProfileCard(BuildContext context, UserProfileModel profile, ProfileController ctrl) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_graph, color: _green, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Profil Selera Awal',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold, color: const Color(0xFF2D2522)),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => _confirmResetTaste(context, ctrl),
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
                            backgroundColor: _greenLight,
                            valueColor: const AlwaysStoppedAnimation<Color>(_green),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        t.weight.toStringAsFixed(2),
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _green),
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
                foregroundColor: _green,
                side: const BorderSide(color: _green),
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

  // ══════════════════════════════════════════════════════════════════════════
  // KARTU RADIUS
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildRadiusCard(BuildContext context, int radiusKm, ProfileController ctrl) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.near_me_outlined, color: _terracotta, size: 20),
              const SizedBox(width: 8),
              Text(
                'Radius Pencarian Default',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold, color: const Color(0xFF2D2522)),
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
              activeTrackColor: _terracotta,
              thumbColor: _terracotta,
              inactiveTrackColor: _terracottaLight,
              overlayColor: _terracotta.withValues(alpha: 0.15),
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

  // ══════════════════════════════════════════════════════════════════════════
  // KARTU NOTIFIKASI
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildNotificationCard(BuildContext context) {
    return _card(
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(color: _greenLight, shape: BoxShape.circle),
          child: const Icon(Icons.notifications_active_outlined, color: _green, size: 22),
        ),
        title: const Text('Pengingat Jam Makan',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: const Text('Jadwal sarapan, makan siang & malam',
            style: TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, color: _green),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NotificationSettingsScreen()),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // KARTU ADMIN
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildAdminCard(BuildContext context) {
    return _card(
      borderColor: _terracotta.withValues(alpha: 0.5),
      backgroundColor: _terracottaLight,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(color: _terracotta, shape: BoxShape.circle),
          child: const Icon(Icons.admin_panel_settings, color: Colors.white, size: 22),
        ),
        title: const Text('Dashboard Admin',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: _terracotta)),
        subtitle: const Text('Verifikasi tempat, moderasi & bobot rekomendasi',
            style: TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, color: _terracotta),
        onTap: () => context.push('/admin'),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // LOGOUT & DELETE
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildLogoutButton(BuildContext context, WidgetRef ref) {
    return OutlinedButton.icon(
      onPressed: () async {
        await ref.read(authControllerProvider.notifier).logout();
        if (context.mounted) context.go('/login');
      },
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        side: const BorderSide(color: _terracotta),
        foregroundColor: _terracotta,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: const Icon(Icons.logout),
      label: const Text('Keluar dari Akun', style: TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildDeleteAccountButton(BuildContext context, ProfileController ctrl) {
    return Center(
      child: TextButton.icon(
        onPressed: () => _confirmDeleteAccount(context, ctrl),
        icon: const Icon(Icons.delete_forever, color: Colors.red, size: 18),
        label: const Text('Hapus Akun Permanen', style: TextStyle(color: Colors.red, fontSize: 13)),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // HELPER: Kartu generik
  // ══════════════════════════════════════════════════════════════════════════
  Widget _card({
    required Widget child,
    Color? borderColor,
    Color? backgroundColor,
  }) {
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

  // ══════════════════════════════════════════════════════════════════════════
  // DIALOGS
  // ══════════════════════════════════════════════════════════════════════════
  void _showEditNameDialog(BuildContext context, String currentName, ProfileController ctrl) {
    final tc = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Nama Lengkap'),
        content: TextField(
          controller: tc,
          decoration: const InputDecoration(labelText: 'Nama Lengkap', hintText: 'Masukkan nama baru'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _terracotta),
            onPressed: () async {
              final newName = tc.text.trim();
              if (newName.isNotEmpty && newName != currentName) {
                Navigator.of(ctx).pop();
                await ctrl.updateName(newName);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _confirmResetTaste(BuildContext context, ProfileController ctrl) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Profil Selera?'),
        content: const Text('Semua bobot preferensi selera awal akan dikosongkan kembali.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _terracotta),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ctrl.resetTasteProfile();
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAccount(BuildContext context, ProfileController ctrl) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Akun Permanen?'),
        content: const Text(
          'Akunmu, preferensi, ulasan, dan semua data akan dihapus selamanya. Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final ok = await ctrl.deleteAccount();
              if (ok && context.mounted) context.go('/login');
            },
            child: const Text('Ya, Hapus Akun'),
          ),
        ],
      ),
    );
  }
}
