import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/models/place_model.dart';
import '../providers/explore_controller.dart';
import 'place_card.dart';

class ExploreSearchBar extends StatelessWidget {
  final TextEditingController searchController;
  final ExploreState state;
  final ExploreController controller;
  final int activeFilters;
  final VoidCallback onOpenFilter;
  final VoidCallback onSearchTextChanged;

  const ExploreSearchBar({
    super.key,
    required this.searchController,
    required this.state,
    required this.controller,
    required this.activeFilters,
    required this.onOpenFilter,
    required this.onSearchTextChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(16),
      color: scheme.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Kembali',
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/home');
                }
              },
            ),
            Expanded(
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: 'Cari kuliner, rawon, soto...',
                  hintStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  suffixIcon: searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            searchController.clear();
                            controller.onSearchChanged('');
                          },
                        )
                      : null,
                ),
                onChanged: (val) {
                  onSearchTextChanged();
                  controller.onSearchChanged(val);
                },
              ),
            ),
            Badge(
              label: Text('$activeFilters'),
              isLabelVisible: activeFilters > 0,
              child: IconButton(
                icon: Icon(Icons.tune, color: activeFilters > 0 ? scheme.primary : null),
                tooltip: 'Filter',
                onPressed: onOpenFilter,
              ),
            ),
            IconButton(
              icon: Icon(state.isMapView ? Icons.format_list_bulleted : Icons.map_outlined),
              tooltip: state.isMapView ? 'Lihat Mode Daftar' : 'Lihat Mode Peta',
              onPressed: () => controller.toggleViewMode(),
            ),
          ],
        ),
      ),
    );
  }
}

class ExploreListView extends StatelessWidget {
  final ExploreState state;
  final ExploreController controller;
  final List<PlaceModel> places;
  final VoidCallback onResetFilter;

  const ExploreListView({
    super.key,
    required this.state,
    required this.controller,
    required this.places,
    required this.onResetFilter,
  });

  @override
  Widget build(BuildContext context) {
    return state.places.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              const Text('Gagal memuat tempat kuliner'),
              const SizedBox(height: 8),
              Text('$e', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => controller.refreshPlaces(),
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      ),
      data: (_) {
        if (places.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.search_off, size: 56, color: Colors.grey),
                  const SizedBox(height: 12),
                  const Text(
                    'Tidak ada tempat kuliner yang sesuai filter',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: onResetFilter,
                    child: const Text('Reset Filter'),
                  ),
                ],
              ),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () => controller.refreshPlaces(),
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 24),
            itemCount: places.length,
            itemBuilder: (ctx, idx) {
              final place = places[idx];
              return PlaceCard(
                place: place,
                onTap: () => context.push('/places/${place.id}'),
              );
            },
          ),
        );
      },
    );
  }
}
