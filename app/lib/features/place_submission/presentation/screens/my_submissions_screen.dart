import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../data/place_submission_service.dart';
import 'submit_place_screen.dart';

class MySubmissionsScreen extends StatefulWidget {
  const MySubmissionsScreen({super.key});

  @override
  State<MySubmissionsScreen> createState() => _MySubmissionsScreenState();
}

class _MySubmissionsScreenState extends State<MySubmissionsScreen> {
  final _service = PlaceSubmissionService();
  late Future<List<SubmittedPlaceItem>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = _service.getMySubmissions();
    setState(() {});
  }

  Future<void> _openSubmit() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const SubmitPlaceScreen()),
    );
    if (created == true) {
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: const Text(
          'Pengajuanku',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton.icon(
            onPressed: _openSubmit,
            icon: const Icon(Icons.add, size: 18, color: AppColors.brown),
            label: const Text(
              'Ajukan',
              style: TextStyle(color: AppColors.brown, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<SubmittedPlaceItem>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 42, color: AppColors.danger),
                    const SizedBox(height: 10),
                    const Text(
                      'Gagal memuat daftar pengajuan.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 12),
                    PrimaryButton(label: 'Coba Lagi', fullWidth: false, onPressed: _load),
                  ],
                ),
              ),
            );
          }

          final items = snap.data ?? const <SubmittedPlaceItem>[];
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.storefront_outlined, size: 52, color: AppColors.muted),
                    const SizedBox(height: 12),
                    const Text(
                      'Belum ada tempat yang kamu ajukan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 16),
                    AccentButton(
                      label: 'Ajukan Tempat Baru',
                      icon: Icons.add_location_alt_outlined,
                      fullWidth: false,
                      onPressed: _openSubmit,
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _load(),
            color: AppColors.brownDark,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) => _SubmissionTile(item: items[index]),
            ),
          );
        },
      ),
    );
  }
}

class _SubmissionTile extends StatelessWidget {
  final SubmittedPlaceItem item;

  const _SubmissionTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (item.status) {
      'VERIFIED' => ('Disetujui', const Color(0xFFE4F5EA), const Color(0xFF1F7A3F)),
      'REJECTED' => ('Ditolak', const Color(0xFFFCE8E6), AppColors.danger),
      _ => ('Menunggu', AppColors.creamSoft, AppColors.brownDark),
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: _buildThumb(item.photoUrl),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.city} • ${item.address}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: fg,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThumb(String? url) {
    if (url == null || url.isEmpty) {
      return Container(
        width: 56,
        height: 56,
        color: AppColors.creamSoft,
        child: const Icon(Icons.restaurant, color: AppColors.brown, size: 24),
      );
    }
    if (url.startsWith('data:')) {
      try {
        return Image.memory(
          base64Decode(url.split(',').last),
          width: 56,
          height: 56,
          fit: BoxFit.cover,
        );
      } catch (_) {}
    }
    final resolved = url.startsWith('http')
        ? url
        : '${kApiBaseUrl.replaceAll('/api/v1', '')}$url';
    return Image.network(
      resolved,
      width: 56,
      height: 56,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        width: 56,
        height: 56,
        color: AppColors.creamSoft,
        child: const Icon(Icons.restaurant, color: AppColors.brown, size: 24),
      ),
    );
  }
}
