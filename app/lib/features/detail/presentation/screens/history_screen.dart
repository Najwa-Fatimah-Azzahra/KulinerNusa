import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_header.dart';
import '../providers/detail_providers.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(historyProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AppHeader.back(title: 'Riwayat Aktivitas'),
          Expanded(
            child: state.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Gagal memuat: $e', style: const TextStyle(color: AppColors.muted))),
              data: (events) {
                if (events.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.history, size: 52, color: AppColors.muted),
                        SizedBox(height: 12),
                        Text('Belum ada aktivitas', style: TextStyle(color: AppColors.muted)),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () => ref.refresh(historyProvider.future),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: events.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (ctx, i) {
                      final e = events[i];
                      final place = e['place'] as Map<String, dynamic>?;
                      final action = e['action'] as String? ?? '';
                      final placeId = place?['id'] as String? ?? '';
                      final placeName = place?['name'] as String? ?? 'Tempat';
                      final icon = switch (action) {
                        'FAVORITE' => Icons.favorite_outline,
                        'ROUTE_OPENED' => Icons.map_outlined,
                        'REVIEW' => Icons.rate_review_outlined,
                        _ => Icons.visibility_outlined,
                      };
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.cream,
                            child: Icon(icon, color: AppColors.brown, size: 20),
                          ),
                          title: Text(placeName, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                          subtitle: Text(action.toLowerCase().replaceAll('_', ' '), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                          onTap: placeId.isNotEmpty ? () => context.push('/places/$placeId') : null,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
