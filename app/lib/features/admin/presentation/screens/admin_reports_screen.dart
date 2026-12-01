import 'package:flutter/material.dart';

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
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified_user_outlined, size: 64, color: Colors.green.shade400),
            const SizedBox(height: 12),
            const Text('Tidak Ada Laporan Aktif', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Semua laporan pengguna sudah diselesaikan.', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: reports.length,
      itemBuilder: (_, idx) {
        final r = reports[idx];
        final targetType = r['targetType'] as String? ?? 'REVIEW';
        final reason = r['reason'] as String? ?? '';
        final reporter = r['reporter'] as Map<String, dynamic>?;
        final review = r['review'] as Map<String, dynamic>?;
        final place = r['place'] as Map<String, dynamic>?;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Chip(
                      label: Text(targetType, style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                      backgroundColor: Colors.deepOrange,
                      padding: EdgeInsets.zero,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Pelapor: ${reporter?['name'] ?? 'Pengguna'}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Alasan Laporan: "$reason"', style: const TextStyle(fontWeight: FontWeight.bold)),
                if (review != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                    child: Text('Isi Ulasan: "${review['comment'] ?? '-'}" (${review['rating']} ⭐)'),
                  ),
                ],
                if (place != null) ...[
                  const SizedBox(height: 6),
                  Text('Tempat Terkait: ${place['name']} (${place['city']})'),
                ],
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (targetType == 'REVIEW' && review != null && review['status'] == 'VISIBLE')
                      OutlinedButton.icon(
                        icon: const Icon(Icons.visibility_off, size: 16),
                        label: const Text('Sembunyikan Ulasan'),
                        onPressed: () => onHideReviewAndResolve(review['id'], r['id']),
                      ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => onResolveReport(r['id']),
                      child: const Text('Tandai Selesai'),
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
