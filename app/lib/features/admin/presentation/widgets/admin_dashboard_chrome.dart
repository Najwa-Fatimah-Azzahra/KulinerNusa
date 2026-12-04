import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_feedback_widgets.dart';

class AdminDashboardAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String subtitle;
  final VoidCallback onRefresh;

  const AdminDashboardAppBar({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onRefresh,
  });

  @override
  Size get preferredSize => const Size.fromHeight(84);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.brownDark, AppColors.brownHeader],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 12, 14),
          child: Row(
            children: [
              if (Navigator.of(context).canPop()) ...[
                Material(
                  color: AppColors.surface,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(),
                    child: const SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(Icons.arrow_back, color: AppColors.ink, size: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 19),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style: const TextStyle(color: AppColors.cream, fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh, color: AppColors.cream),
                tooltip: 'Segarkan Data',
                onPressed: onRefresh,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AdminDashboardNavBar extends StatelessWidget {
  final int currentIndex;
  final int pendingCount;
  final int untaggedCount;
  final ValueChanged<int> onDestinationSelected;

  const AdminDashboardNavBar({
    super.key,
    required this.currentIndex,
    required this.pendingCount,
    required this.untaggedCount,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    return AppBottomNav(
      currentIndex: currentIndex,
      onTap: onDestinationSelected,
      items: [
        const AppBottomNavItem(label: 'Statistik', icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard),
        AppBottomNavItem(label: 'Verifikasi', icon: Icons.verified_outlined, activeIcon: Icons.verified, badgeCount: pendingCount),
        AppBottomNavItem(label: 'Atribut', icon: Icons.local_offer_outlined, activeIcon: Icons.local_offer, badgeCount: untaggedCount),
        const AppBottomNavItem(label: 'Pengaturan', icon: Icons.tune_outlined, activeIcon: Icons.tune),
      ],
    );
  }
}
