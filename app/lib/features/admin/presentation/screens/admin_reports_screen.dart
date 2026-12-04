import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_chips.dart';

class AdminReportsBody extends StatelessWidget {
  final List<Map<String, dynamic>> reports;
  final Future<void> Function(String reviewId, String reportId) onHideReviewAndResolve;
  final Future<void> Function(String reportId) onResolveReport;

  const AdminReportsBody({
    super.key,
    required this.reports,
    required this.onHideReviewAndResolve,
    required this.onResolveReport,
  });

  @override
  Widget build(BuildContext context) {
    if (reports.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified_user_outlined, size: 56, color: AppColors.brown),
            SizedBox(height: 12),
            Text('Tidak Ada Laporan Aktif', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.ink)),
            SizedBox(height: 4),
            Text('Semua laporan pengguna sudah diselesaikan.', style: TextStyle(color: AppColors.muted)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: reports.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, idx) {
        final r = reports[idx];
        final targetType = r['targetType'] as String? ?? 'REVIEW';
        final reason = r['reason'] as String? ?? '';
        final reporter = r['reporter'] as Map<String, dynamic>?;
        final review = r['review'] as Map<String, dynamic>?;
        final place = r['place'] as Map<String, dynamic>?;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    TagPill(label: targetType, variant: TagPillVariant.orange),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Pelapor: ${reporter?['name'] ?? 'Pengguna'}',
                        style: const TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Alasan Laporan: "$reason"',
                  style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 14),
                ),
                if (review != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.creamSoft, borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      'Isi Ulasan: "${review['comment'] ?? '-'}" (${review['rating']} ★)',
                      style: const TextStyle(color: AppColors.ink, fontSize: 12),
                    ),
                  ),
                ],
                if (place != null) ...[
                  const SizedBox(height: 6),
                  Text('Tempat Terkait: ${place['name']} (${place['city']})', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                ],
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (targetType == 'REVIEW' && review != null && review['status'] == 'VISIBLE') ...[
                      OutlineButton(
                        label: 'Sembunyikan Ulasan',
                        icon: Icons.visibility_off,
                        fullWidth: false,
                        onPressed: () => onHideReviewAndResolve(review['id'], r['id']),
                      ),
                      const SizedBox(width: 8),
                    ],
                    AccentButton(
                      label: 'Tandai Selesai',
                      fullWidth: false,
                      onPressed: () => onResolveReport(r['id']),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
