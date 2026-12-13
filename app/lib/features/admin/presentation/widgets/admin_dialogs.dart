import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_header.dart';
import '../../data/admin_service.dart';
import '../screens/admin_reports_screen.dart';
import '../screens/admin_users_screen.dart';

Future<void> showConfirmChangeRoleDialog({
  required BuildContext context,
  required AdminService service,
  required String userId,
  required String userName,
  required String targetRole,
  required VoidCallback onSuccess,
}) async {
  final isPromote = targetRole == 'ADMIN';
  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(isPromote ? 'Jadikan Administrator?' : 'Cabut Hak Akses Admin?'),
      content: Text(
        isPromote
            ? 'Pengguna "$userName" akan memiliki hak akses penuh ke Dashboard Admin.'
            : 'Hak akses admin untuk "$userName" akan dicabut dan kembali menjadi pengguna biasa.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: isPromote ? Colors.green : Colors.orange),
          onPressed: () async {
            Navigator.pop(ctx);
            try {
              await service.updateUserRole(userId, targetRole);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(isPromote ? 'Sukses! $userName menjadi ADMIN.' : 'Hak admin $userName dicabut.')),
                );
                onSuccess();
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal mengubah role: $e')));
              }
            }
          },
          child: Text(isPromote ? 'Ya, Jadikan Admin' : 'Ya, Cabut Admin'),
        ),
      ],
    ),
  );
}

Future<void> showConfirmDeleteUserDialog({
  required BuildContext context,
  required AdminService service,
  required String userId,
  required String userName,
  required VoidCallback onSuccess,
}) async {
  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Hapus Akun Pengguna?'),
      content: Text(
        'Akun "$userName" beserta datanya akan dihapus permanen dan tidak bisa dikembalikan.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: () async {
            Navigator.pop(ctx);
            try {
              await service.deleteUser(userId);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Akun $userName berhasil dihapus')),
                );
                onSuccess();
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menghapus akun: $e')));
              }
            }
          },
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
}

Future<void> showPickAttrPhotoSheet({
  required BuildContext context,
  required ValueChanged<String> onPhotoPicked,
}) async {
  await showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Tambah Foto Tempat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFFC84825)),
              title: const Text('Pilih dari Galeri'),
              onTap: () => _pickFromSource(ctx, ImageSource.gallery, onPhotoPicked),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFFC84825)),
              title: const Text('Ambil dari Kamera'),
              onTap: () => _pickFromSource(ctx, ImageSource.camera, onPhotoPicked),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _pickFromSource(
  BuildContext ctx,
  ImageSource source,
  ValueChanged<String> onPhotoPicked,
) async {
  Navigator.pop(ctx);
  final picked = await ImagePicker().pickImage(source: source, maxWidth: 1024, maxHeight: 1024, imageQuality: 80);
  if (picked != null) {
    final bytes = await picked.readAsBytes();
    onPhotoPicked('data:image/jpeg;base64,${base64Encode(bytes)}');
  }
}

Future<void> showEditPriceRangeDialog({
  required BuildContext context,
  required int priceMin,
  required int priceMax,
  required void Function(int min, int max) onSave,
}) async {
  final minCtrl = TextEditingController(text: '$priceMin');
  final maxCtrl = TextEditingController(text: '$priceMax');
  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Ubah Rentang Harga', style: TextStyle(fontWeight: FontWeight.bold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: minCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Harga Minimum (Rp)', prefixText: 'Rp ')),
          const SizedBox(height: 12),
          TextField(controller: maxCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Harga Maksimum (Rp)', prefixText: 'Rp ')),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFFC84825)),
          onPressed: () {
            onSave(int.tryParse(minCtrl.text) ?? priceMin, int.tryParse(maxCtrl.text) ?? priceMax);
            Navigator.pop(ctx);
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
}

void openAdminSubPage({
  required BuildContext context,
  required String title,
  required ValueNotifier<int> version,
  required VoidCallback onRefresh,
  required Widget Function() bodyBuilder,
}) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            AppHeader.back(title: title, centerTitle: true, onRefresh: onRefresh),
            Expanded(
              child: ValueListenableBuilder<int>(valueListenable: version, builder: (_, __, ___) => bodyBuilder()),
            ),
          ],
        ),
      ),
    ),
  );
}

void openAdminUsersPage({
  required BuildContext context,
  required AdminService service,
  required ValueNotifier<int> version,
  required List<Map<String, dynamic>> Function() getUsers,
  required String? currentUserId,
  required ValueChanged<String> onSearchChanged,
  required VoidCallback onRefresh,
}) {
  openAdminSubPage(
    context: context,
    title: 'Kelola Pengguna',
    version: version,
    onRefresh: onRefresh,
    bodyBuilder: () => AdminUsersBody(
      users: getUsers(),
      currentUserId: currentUserId,
      onSearchChanged: onSearchChanged,
      onConfirmChangeRole: (uid, name, role) => showConfirmChangeRoleDialog(
        context: context,
        service: service,
        userId: uid,
        userName: name,
        targetRole: role,
        onSuccess: onRefresh,
      ),
      onConfirmDeleteUser: (uid, name) => showConfirmDeleteUserDialog(
        context: context,
        service: service,
        userId: uid,
        userName: name,
        onSuccess: onRefresh,
      ),
    ),
  );
}

void openAdminReportsPage({
  required BuildContext context,
  required AdminService service,
  required ValueNotifier<int> version,
  required List<Map<String, dynamic>> Function() getReports,
  required VoidCallback onRefresh,
}) {
  openAdminSubPage(
    context: context,
    title: 'Moderasi Laporan',
    version: version,
    onRefresh: onRefresh,
    bodyBuilder: () => AdminReportsBody(
      reports: getReports(),
      onHideReviewAndResolve: (reviewId, reportId) async {
        await service.hideReview(reviewId);
        await service.resolveReport(reportId);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ulasan disembunyikan & laporan ditutup')));
          onRefresh();
        }
      },
      onResolveReport: (reportId) async {
        await service.resolveReport(reportId);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Laporan ditandai selesai')));
          onRefresh();
        }
      },
    ),
  );
}

Future<bool> showEditPlacePhotosSheet({
  required BuildContext context,
  required String placeId,
  required String placeName,
  required List<String> initialPhotos,
}) async {
  final photos = List<String>.from(initialPhotos);
  var saving = false;

  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Edit Foto · $placeName',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink),
              ),
              const SizedBox(height: 4),
              const Text(
                'Foto pertama akan tampil di kartu Beranda & Jelajah (maks. 5 foto).',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 92,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    ...photos.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final url = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: _buildEditablePhotoThumb(url),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: saving ? null : () => setModalState(() => photos.removeAt(idx)),
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                                  child: const Icon(Icons.close, size: 14, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    if (photos.length < 5)
                      InkWell(
                        onTap: saving
                            ? null
                            : () => showPickAttrPhotoSheet(
                                  context: ctx,
                                  onPhotoPicked: (b64) => setModalState(() => photos.add(b64)),
                                ),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 92,
                          height: 92,
                          decoration: BoxDecoration(
                            color: AppColors.creamSoft,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo_outlined, color: AppColors.brown),
                              SizedBox(height: 4),
                              Text('Tambah', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: saving ? null : () => Navigator.pop(ctx, false),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.brown),
                      onPressed: saving
                          ? null
                          : () async {
                              setModalState(() => saving = true);
                              try {
                                await AdminService().updatePlacePhotos(placeId, photos);
                                if (ctx.mounted) Navigator.pop(ctx, true);
                              } catch (e) {
                                setModalState(() => saving = false);
                                if (ctx.mounted) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(content: Text('Gagal menyimpan foto: $e')),
                                  );
                                }
                              }
                            },
                      child: saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Simpan Foto'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );

  return saved == true;
}

Widget _buildEditablePhotoThumb(String url) {
  if (url.startsWith('data:')) {
    try {
      return Image.memory(
        base64Decode(url.split(',').last),
        width: 92,
        height: 92,
        fit: BoxFit.cover,
      );
    } catch (_) {}
  }
  final resolved = url.startsWith('http')
      ? url
      : '${kApiBaseUrl.replaceAll('/api/v1', '')}$url';
  return CachedNetworkImage(
    imageUrl: resolved,
    width: 92,
    height: 92,
    memCacheWidth: 240,
    fit: BoxFit.cover,
    errorWidget: (_, __, ___) => Container(
      width: 92,
      height: 92,
      color: AppColors.creamSoft,
      child: const Icon(Icons.broken_image, color: AppColors.muted),
    ),
  );
}
