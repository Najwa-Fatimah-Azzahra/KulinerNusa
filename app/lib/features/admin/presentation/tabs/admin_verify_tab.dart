import 'package:flutter/material.dart';
import '../../../../core/models/place_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_chips.dart';
import '../widgets/admin_cards.dart';

class AdminVerifyTab extends StatelessWidget {
  final List<PlaceModel> pendingPlaces;
  final String pendingFilter;
  final ValueChanged<String> onFilterChanged;
  final ValueChanged<String> onVerifyPlace;
  final ValueChanged<String> onRejectPlace;
  final VoidCallback onOpenImport;

  const AdminVerifyTab({
    super.key,
    required this.pendingPlaces,
    required this.pendingFilter,
    required this.onFilterChanged,
    required this.onVerifyPlace,
    required this.onRejectPlace,
    required this.onOpenImport,
  });

  @override
  Widget build(BuildContext context) {
    final userCount = pendingPlaces.where((p) => p.source != 'GOOGLE_PLACES').length;
    final googleCount = pendingPlaces.where((p) => p.source == 'GOOGLE_PLACES').length;
    final filtered = pendingPlaces.where((p) {
      if (pendingFilter == 'USER') return p.source != 'GOOGLE_PLACES';
      if (pendingFilter == 'IMPORT') return p.source == 'GOOGLE_PLACES';
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              AppChip(label: 'Semua (${pendingPlaces.length})', selected: pendingFilter == 'ALL', onSelected: (_) => onFilterChanged('ALL')),
              const SizedBox(width: 8),
              AppChip(label: 'Pengguna ($userCount)', selected: pendingFilter == 'USER', onSelected: (_) => onFilterChanged('USER')),
              const SizedBox(width: 8),
              AppChip(label: 'Google / OSM ($googleCount)', selected: pendingFilter == 'IMPORT', onSelected: (_) => onFilterChanged('IMPORT')),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            decoration: adminElevatedCardDecoration(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle_outline, size: 52, color: AppColors.brown),
                const SizedBox(height: 12),
                const Text('Semua Tempat Sudah Diverifikasi!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.ink)),
                const SizedBox(height: 4),
                const Text('Tidak ada antrean tempat baru pada filter ini.', style: TextStyle(color: AppColors.muted, fontSize: 13)),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Import Tempat Baru',
                  icon: Icons.cloud_download_outlined,
                  fullWidth: false,
                  onPressed: onOpenImport,
                ),
              ],
            ),
          )
        else
          ...filtered.map((p) {
            final isGoogle = p.source == 'GOOGLE_PLACES';
            final hasAttrs = p.kuah || p.hangat || p.dingin || p.pedas > 0 || p.manis > 0 || p.gurih > 0;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: adminElevatedCardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          p.name,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TagPill(
                        label: isGoogle ? 'Google / OSM' : 'Pengguna',
                        variant: isGoogle ? TagPillVariant.yellow : TagPillVariant.cream,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${p.address}, ${p.city}', style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                  const SizedBox(height: 6),
                  Text(
                    'Atribut: ${hasAttrs ? "lengkap" : "belum lengkap"} · ${p.priceRangeFormatted}',
                    style: const TextStyle(fontSize: 12, color: AppColors.ink, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: DangerOutlineButton(
                          label: 'Tolak',
                          onPressed: () => onRejectPlace(p.id),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AccentButton(
                          label: 'Verifikasi',
                          onPressed: () => onVerifyPlace(p.id),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
