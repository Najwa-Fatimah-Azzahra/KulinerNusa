import 'package:flutter/material.dart';

class AdminDashboardAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String subtitle;
  final int reportsCount;
  final VoidCallback onOpenUsers;
  final VoidCallback onOpenReports;
  final VoidCallback onOpenImport;
  final VoidCallback onRefresh;

  const AdminDashboardAppBar({
    super.key,
    required this.title,
    required this.subtitle,
    required this.reportsCount,
    required this.onOpenUsers,
    required this.onOpenReports,
    required this.onOpenImport,
    required this.onRefresh,
  });

  @override
  Size get preferredSize => const Size.fromHeight(76);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFFC84825), Color(0xFF963218)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              if (Navigator.of(context).canPop())
                IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.of(context).pop()),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 19), maxLines: 1, overflow: TextOverflow.ellipsis),
                    if (subtitle.isNotEmpty)
                      Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              IconButton(icon: const Icon(Icons.people_outline, color: Colors.white), tooltip: 'Kelola Pengguna', onPressed: onOpenUsers),
              IconButton(
                icon: Badge(isLabelVisible: reportsCount > 0, label: Text('$reportsCount'), child: const Icon(Icons.shield_outlined, color: Colors.white)),
                tooltip: 'Moderasi Laporan',
                onPressed: onOpenReports,
              ),
              IconButton(icon: const Icon(Icons.cloud_download_outlined, color: Colors.white), tooltip: 'Import Tempat', onPressed: onOpenImport),
              IconButton(icon: const Icon(Icons.refresh, color: Colors.white), tooltip: 'Segarkan Data', onPressed: onRefresh),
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
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onDestinationSelected,
      destinations: [
        const NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Statistik'),
        NavigationDestination(
          icon: Badge(isLabelVisible: pendingCount > 0, label: Text('$pendingCount'), child: const Icon(Icons.verified_outlined)),
          selectedIcon: const Icon(Icons.verified),
          label: 'Verifikasi',
        ),
        NavigationDestination(
          icon: Badge(isLabelVisible: untaggedCount > 0, label: Text('$untaggedCount'), child: const Icon(Icons.label_outline)),
          selectedIcon: const Icon(Icons.label),
          label: 'Atribut',
        ),
        const NavigationDestination(icon: Icon(Icons.tune_outlined), selectedIcon: Icon(Icons.tune), label: 'Pengaturan'),
      ],
    );
  }
}
