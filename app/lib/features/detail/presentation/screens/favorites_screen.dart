import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_chips.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_place_cards.dart';
import '../providers/detail_providers.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(favoritesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AppHeader.back(title: 'Favorit Saya'),
          Expanded(
            child: state.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Gagal memuat: $e', style: const TextStyle(color: AppColors.muted))),
              data: (places) {
                if (places.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.favorite_border, size: 52, color: AppColors.muted),
                        SizedBox(height: 12),
                        Text('Belum ada favorit', style: TextStyle(color: AppColors.muted)),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () => ref.refresh(favoritesProvider.future),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: places.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (ctx, i) {
                      final p = places[i];
                      return AppPlaceListTile(
                        place: p,
                        onTap: () => context.push('/places/${p.id}'),
                        trailing: TagPill(
                          label: p.isOpen ? 'Buka' : 'Tutup',
                          variant: p.isOpen ? TagPillVariant.cream : TagPillVariant.outlined,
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
