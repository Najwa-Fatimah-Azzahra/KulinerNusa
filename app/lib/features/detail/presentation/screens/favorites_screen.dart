import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/place_photo_image.dart';
import '../providers/detail_providers.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(favoritesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Favorit Saya')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat: $e')),
        data: (places) {
          if (places.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_border, size: 56, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('Belum ada favorit'),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(favoritesProvider.future),
            child: ListView.builder(
              itemCount: places.length,
              itemBuilder: (ctx, i) {
                final p = places[i];
                return ListTile(
                  leading: PlacePhotoImage(
                    place: p,
                    width: 48,
                    height: 48,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  title: Text(p.name),
                  subtitle: Text('${p.city} • ${p.priceRangeFormatted}'),
                  trailing: p.isOpen
                      ? const Text('Buka', style: TextStyle(color: Colors.green, fontSize: 12))
                      : const Text('Tutup', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  onTap: () => context.push('/places/${p.id}'),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
