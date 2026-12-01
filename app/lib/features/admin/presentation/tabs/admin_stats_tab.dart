import 'package:flutter/material.dart';
import '../widgets/admin_cards.dart';

class AdminStatsTab extends StatelessWidget {
  final Map<String, dynamic> stats;
  final int pendingCount;
  final int untaggedCount;
  final int reportsCount;
  final ValueChanged<int> onSwitchTab;
  final VoidCallback onOpenUsers;
  final VoidCallback onOpenReports;
  final VoidCallback onOpenImport;

  const AdminStatsTab({
    super.key,
    required this.stats,
    required this.pendingCount,
    required this.untaggedCount,
    required this.reportsCount,
    required this.onSwitchTab,
    required this.onOpenUsers,
    required this.onOpenReports,
    required this.onOpenImport,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            AdminStatCard(
              label: 'Pengguna',
              value: '${stats['totalUsers'] ?? 0}',
              sublabel: 'Akun terdaftar',
              icon: Icons.people_outline,
              accent: const Color(0xFF1D5FB8),
              gradientColors: const [Color(0xFFEAF3FE), Color(0xFFF6FAFF)],
              onTap: onOpenUsers,
            ),
            const SizedBox(width: 12),
            AdminStatCard(
              label: 'Tempat',
              value: '${stats['totalPlaces'] ?? 0}',
              sublabel: 'Kuliner terdata',
              icon: Icons.location_on_outlined,
              accent: const Color(0xFF2E6B4D),
              gradientColors: const [Color(0xFFE8F5EE), Color(0xFFF5FBF7)],
              onTap: () => onSwitchTab(2),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            AdminStatCard(
              label: 'Ulasan',
              value: '${stats['totalReviews'] ?? 0}',
              sublabel: '$reportsCount dilaporkan',
              icon: Icons.chat_bubble_outline,
              accent: const Color(0xFF6B3FA0),
              gradientColors: const [Color(0xFFF3EEFA), Color(0xFFFAF8FD)],
              onTap: onOpenReports,
            ),
            const SizedBox(width: 12),
            AdminStatCard(
              label: 'Menunggu',
              value: '${stats['pendingPlaces'] ?? pendingCount}',
              sublabel: 'Perlu verifikasi',
              icon: Icons.access_time,
              accent: const Color(0xFFC84825),
              gradientColors: const [Color(0xFFFDF0E9), Color(0xFFFFF8F4)],
              onTap: () => onSwitchTab(1),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: adminElevatedCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Perlu perhatian', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D2522))),
              const SizedBox(height: 12),
              AdminAttentionRow(
                icon: Icons.access_time,
                iconBg: const Color(0xFFFDF0E9),
                iconColor: const Color(0xFFC84825),
                title: 'Menunggu verifikasi',
                subtitle: 'Tempat baru dari pengguna dan import',
                count: pendingCount,
                badgeColor: const Color(0xFFC84825),
                onTap: () => onSwitchTab(1),
              ),
              const Divider(height: 18, color: Color(0xFFF2ECE4)),
              AdminAttentionRow(
                icon: Icons.local_offer_outlined,
                iconBg: const Color(0xFFF3EEFA),
                iconColor: const Color(0xFF6B3FA0),
                title: 'Atribut belum lengkap',
                subtitle: 'Berkuah, pedas, waktu cocok',
                count: untaggedCount,
                badgeColor: const Color(0xFF6B3FA0),
                onTap: () => onSwitchTab(2),
              ),
              const Divider(height: 18, color: Color(0xFFF2ECE4)),
              AdminAttentionRow(
                icon: Icons.flag_outlined,
                iconBg: const Color(0xFFFCECEC),
                iconColor: const Color(0xFFB92B27),
                title: 'Laporan ulasan',
                subtitle: 'Perlu dimoderasi',
                count: reportsCount,
                badgeColor: const Color(0xFFB92B27),
                onTap: onOpenReports,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: adminElevatedCardDecoration(),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Terpopuler minggu ini', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D2522))),
              SizedBox(height: 14),
              AdminPopularRow(rank: 1, name: 'Rawon Setan', city: 'Surabaya', count: 214, progress: 0.88, color: Color(0xFFC84825)),
              SizedBox(height: 14),
              AdminPopularRow(rank: 2, name: 'Lontong Balap Rajawali', city: 'Surabaya', count: 187, progress: 0.74, color: Color(0xFF1D5FB8)),
              SizedBox(height: 14),
              AdminPopularRow(rank: 3, name: 'Nasi Krawu Buk Marjani', city: 'Gresik', count: 152, progress: 0.60, color: Color(0xFF2E6B4D)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: adminElevatedCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Aksi Cepat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D2522))),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFC84825),
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: onOpenImport,
                  icon: const Icon(Icons.cloud_download_outlined, size: 18),
                  label: const Text('Import Tempat (OpenStreetMap / Google)', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF2E6B4D),
                        side: const BorderSide(color: Color(0xFF2E6B4D)),
                        minimumSize: const Size.fromHeight(42),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: onOpenUsers,
                      icon: const Icon(Icons.people_outline, size: 16),
                      label: const Text('Kelola Pengguna', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF6B3FA0),
                        side: const BorderSide(color: Color(0xFF6B3FA0)),
                        minimumSize: const Size.fromHeight(42),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: onOpenReports,
                      icon: const Icon(Icons.shield_outlined, size: 16),
                      label: const Text('Moderasi Ulasan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
