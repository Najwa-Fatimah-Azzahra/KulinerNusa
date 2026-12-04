import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/profile_controller.dart';

void showEditNameDialog(BuildContext context, String currentName, ProfileController ctrl) {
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
          style: FilledButton.styleFrom(backgroundColor: AppColors.brown),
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

void confirmResetTasteDialog(BuildContext context, ProfileController ctrl) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Reset Profil Selera?'),
      content: const Text('Semua bobot preferensi selera awal akan dikosongkan kembali.'),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Batal')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.brown),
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

void confirmDeleteAccountDialog(BuildContext context, ProfileController ctrl) {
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
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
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
