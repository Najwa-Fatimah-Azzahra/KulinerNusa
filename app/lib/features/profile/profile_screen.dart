import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/user_profile_model.dart';
import '../auth/auth_controller.dart';
import '../onboarding/onboarding_controller.dart';
import 'notification_settings_screen.dart';
import 'profile_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileControllerProvider);
    final ctrl = ref.read(profileControllerProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    // Tampilkan snackbar jika ada pesan
    ref.listen(profileControllerProvider, (_, next) {
      if (next.message != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.message!),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil & Pengaturan'),
        centerTitle: true,
      ),
      body: state.profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, size: 48, color: scheme.error),
                const SizedBox(height: 12),
                Text('Gagal memuat profil', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text('$err', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => ctrl.load(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
        data: (profile) => RefreshIndicator(
          onRefresh: () => ctrl.load(),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            children: [
              // ── Header Akun ──────────────────────────────────────────
              _buildUserHeader(context, profile, ctrl),
              const SizedBox(height: 24),

              // ── Kartu Preferensi Kuliner ──────────────────────────────
              _buildPreferencesCard(context, profile),
              const SizedBox(height: 20),

              // ── Kartu Profil Selera (Taste Profile) ───────────────────
              _buildTasteProfileCard(context, profile, ctrl),
              const SizedBox(height: 20),

              // ── Panel Admin (khusus role ADMIN) ────────────────────────
              if (profile.role == 'ADMIN') ...[
                Card(
                  color: scheme.primaryContainer.withValues(alpha: 0.3),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: scheme.primary.withValues(alpha: 0.5)),
                  ),
                  child: ListTile(
                    leading: Icon(Icons.admin_panel_settings, color: scheme.primary, size: 28),
                    title: const Text('Dashboard Admin', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Verifikasi tempat, moderasi laporan, & bobot rekomendasi'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/admin'),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // ── Pengaturan Radius Default ─────────────────────────────
              _buildRadiusCard(context, state.searchRadiusKm, ctrl),
              const SizedBox(height: 20),

              // ── Pengingat Jam Makan (Notifikasi Lokal) ────────────────
              _buildNotificationCard(context),
              const SizedBox(height: 28),

              // ── Tombol Logout ─────────────────────────────────────────
              OutlinedButton.icon(
                onPressed: () async {
                  await ref.read(authControllerProvider.notifier).logout();
                  if (context.mounted) context.go('/login');
                },
                icon: const Icon(Icons.logout),
                label: const Text('Keluar dari Akun'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
              const SizedBox(height: 12),

              // ── Tombol Hapus Akun (Zona Bahaya) ───────────────────────
              TextButton.icon(
                onPressed: () => _confirmDeleteAccount(context, ctrl),
                icon: Icon(Icons.delete_forever, color: scheme.error),
                label: Text(
                  'Hapus Akun Permanen',
                  style: TextStyle(color: scheme.error),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserHeader(
    BuildContext context,
    UserProfileModel profile,
    ProfileController ctrl,
  ) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: scheme.primaryContainer,
            child: Text(
              profile.name.isNotEmpty ? profile.name[0].toUpperCase() : 'U',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                profile.name,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 20),
                tooltip: 'Edit Nama',
                onPressed: () => _showEditNameDialog(context, profile.name, ctrl),
              ),
            ],
          ),
          Text(
            profile.email,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: profile.role == 'ADMIN'
                  ? scheme.primary
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              profile.role,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: profile.role == 'ADMIN'
                    ? scheme.onPrimary
                    : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferencesCard(BuildContext context, UserProfileModel profile) {
    final scheme = Theme.of(context).colorScheme;
    final spiceLabel = profile.spiceLevel < kSpiceLabels.length
        ? kSpiceLabels[profile.spiceLevel]
        : 'Level ${profile.spiceLevel}';

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.tune, color: scheme.primary),
                    const SizedBox(width: 8),
                    Text(
                      'Preferensi Kuliner',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () => context.push('/onboarding'),
                  child: const Text('Ubah'),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            _infoRow('Tingkat Pedas', '$spiceLabel (${profile.spiceLevel}/3)'),
            const SizedBox(height: 6),
            _infoRow(
              'Filter Halal',
              profile.halalOnly ? 'Hanya Tempat Halal' : 'Semua Tempat',
            ),
            const SizedBox(height: 6),
            _infoRow(
              'Rentang Budget',
              '${rupiah(profile.budgetMin)} - ${rupiah(profile.budgetMax)}',
            ),
            const SizedBox(height: 12),
            Text(
              'Masakan Favorit:',
              style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[700]),
            ),
            const SizedBox(height: 6),
            if (profile.cuisines.isEmpty)
              const Text('Belum ada masakan favorit yang dipilih.')
            else
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: profile.cuisines.map((c) {
                  final label = kCuisines[c] ?? c;
                  return Chip(
                    label: Text(label, style: const TextStyle(fontSize: 12)),
                    backgroundColor: scheme.primaryContainer.withAlpha(100),
                    padding: EdgeInsets.zero,
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTasteProfileCard(
    BuildContext context,
    UserProfileModel profile,
    ProfileController ctrl,
  ) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_graph, color: scheme.primary),
                    const SizedBox(width: 8),
                    Text(
                      'Profil Selera Awal',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () => _confirmResetTaste(context, ctrl),
                  child: const Text('Reset'),
                ),
              ],
            ),
            Text(
              'Dibentuk otomatis dari onboarding untuk menyajikan rekomendasi.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const Divider(),
            const SizedBox(height: 8),
            if (profile.tasteProfile.isEmpty)
              const Text('Profil selera masih kosong.')
            else
              Column(
                children: profile.tasteProfile.take(6).map((t) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 100,
                          child: Text(
                            kCuisines[t.tagKey] ?? t.tagKey,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                        ),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: t.weight,
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          t.weight.toStringAsFixed(2),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.insights, size: 18),
                label: const Text('Buka Layar Seleraku Lengkap'),
                onPressed: () => context.push('/taste-profile'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadiusCard(
    BuildContext context,
    int radiusKm,
    ProfileController ctrl,
  ) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.near_me_outlined, color: scheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Radius Pencarian Default',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Jarak pencarian tempat kuliner di sekitar lokasimu: $radiusKm km',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Slider(
              value: radiusKm.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              label: '$radiusKm km',
              onChanged: (val) => ctrl.setRadius(val.round()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: const CircleAvatar(
          backgroundColor: Colors.amber,
          child: Icon(Icons.notifications_active, color: Colors.white),
        ),
        title: const Text('Pengingat Jam Makan', style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: const Text('Jadwal sarapan, makan siang, & malam (Notifikasi Lokal)'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NotificationSettingsScreen()),
          );
        },
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[700])),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  void _showEditNameDialog(
    BuildContext context,
    String currentName,
    ProfileController ctrl,
  ) {
    final textController = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Nama Lengkap'),
        content: TextField(
          controller: textController,
          decoration: const InputDecoration(
            labelText: 'Nama Lengkap',
            hintText: 'Masukkan nama baru',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              final newName = textController.text.trim();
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
        content: const Text(
          'Semua bobot preferensi selera awal akan dikosongkan kembali.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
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
          'Akunmu, preferensi, ulasan, dan semua data tersimpan akan dihapus selamanya dari sistem. Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final ok = await ctrl.deleteAccount();
              if (ok && context.mounted) {
                context.go('/login');
              }
            },
            child: const Text('Ya, Hapus Akun'),
          ),
        ],
      ),
    );
  }
}
