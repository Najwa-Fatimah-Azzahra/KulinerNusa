import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_chips.dart';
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
              bgColor: AppColors.surface,
              fgColor: AppColors.ink,
              subColor: AppColors.muted,
              onTap: onOpenUsers,
            ),
            const SizedBox(width: 12),
            AdminStatCard(
              label: 'Tempat',
              value: '${stats['totalPlaces'] ?? 0}',
              sublabel: 'Kuliner terdata',
              icon: Icons.location_on_outlined,
              bgColor: AppColors.orange,
              fgColor: AppColors.brownDark,
              subColor: AppColors.brownDark,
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
              bgColor: AppColors.cream,
              fgColor: AppColors.ink,
              subColor: AppColors.muted,
              onTap: onOpenReports,
            ),
            const SizedBox(width: 12),
            AdminStatCard(
              label: 'Menunggu',
              value: '${stats['pendingPlaces'] ?? pendingCount}',
              sublabel: 'Perlu verifikasi',
              icon: Icons.access_time,
              bgColor: AppColors.yellow,
              fgColor: AppColors.brownDark,
              subColor: AppColors.brownDark,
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
              const Text('Perlu perhatian', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.ink)),
              const SizedBox(height: 12),
              AdminAttentionRow(
                icon: Icons.access_time,
                iconBg: AppColors.cream,
                iconColor: AppColors.brown,
                title: 'Menunggu verifikasi',
                subtitle: 'Tempat baru dari pengguna dan import',
                trailing: TagPill(label: '$pendingCount', variant: TagPillVariant.yellow),
                onTap: () => onSwitchTab(1),
              ),
              const Divider(height: 18, color: AppColors.border),
              AdminAttentionRow(
                icon: Icons.local_offer_outlined,
                iconBg: AppColors.creamSoft,
                iconColor: AppColors.brown,
                title: 'Atribut belum lengkap',
                subtitle: 'Berkuah, pedas, waktu cocok',
                trailing: CountBadge(count: untaggedCount),
                onTap: () => onSwitchTab(2),
              ),
              const Divider(height: 18, color: AppColors.border),
              AdminAttentionRow(
                icon: Icons.flag_outlined,
                iconBg: AppColors.cream,
                iconColor: AppColors.danger,
                title: 'Laporan ulasan',
                subtitle: 'Perlu dimoderasi',
                trailing: TagPill(label: '$reportsCount', variant: TagPillVariant.cream),
                onTap: onOpenReports,
              ),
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
              const Text('Aksi Cepat', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.ink)),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: AppColors.brownDark,
                    minimumSize: const Size.fromHeight(48),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: onOpenImport,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cloud_download_outlined, size: 18, color: AppColors.brownDark),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Import Tempat (OpenStreetMap / Google)',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.brownDark),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlineButton(
                      label: 'Kelola Pengguna',
                      icon: Icons.people_outline,
                      onPressed: onOpenUsers,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlineButton(
                      label: 'Moderasi Ulasan',
                      icon: Icons.shield_outlined,
                      onPressed: onOpenReports,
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
