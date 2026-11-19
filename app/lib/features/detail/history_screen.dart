import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../detail/detail_service.dart';

final historyProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  return DetailService().getHistory();
});

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(historyProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Aktivitas')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat: $e')),
        data: (events) {
          if (events.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history, size: 56, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('Belum ada aktivitas'),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(historyProvider.future),
            child: ListView.builder(
              itemCount: events.length,
              itemBuilder: (ctx, i) {
                final e = events[i];
                final place = e['place'] as Map<String, dynamic>?;
                final action = e['action'] as String? ?? '';
                final placeId = place?['id'] as String? ?? '';
                final placeName = place?['name'] as String? ?? 'Tempat';
                final icon = switch (action) {
                  'FAVORITE' => Icons.favorite,
                  'ROUTE_OPENED' => Icons.map,
                  'REVIEW' => Icons.rate_review,
                  _ => Icons.visibility,
                };
                return ListTile(
                  leading: Icon(icon, color: Colors.grey[600]),
                  title: Text(placeName),
                  subtitle: Text(action.toLowerCase().replaceAll('_', ' ')),
                  onTap: placeId.isNotEmpty ? () => context.push('/places/$placeId') : null,
                );
              },
            ),
          );
        },
      ),
    );
  }
}
