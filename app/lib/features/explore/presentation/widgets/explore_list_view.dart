import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/models/place_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_chips.dart';
import '../../../../core/widgets/app_place_cards.dart';
import '../../../place_submission/presentation/screens/submit_place_screen.dart';
import '../providers/explore_controller.dart';

class ExploreSearchBar extends StatelessWidget {
  final TextEditingController searchController;
  final ExploreState state;
  final ExploreController controller;
  final int activeFilters;
  final VoidCallback onOpenFilter;
  final VoidCallback onSearchTextChanged;
  final VoidCallback? onBack;

  const ExploreSearchBar({
    super.key,
    required this.searchController,
    required this.state,
    required this.controller,
    required this.activeFilters,
    required this.onOpenFilter,
    required this.onSearchTextChanged,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.ink, size: 20),
            tooltip: 'Kembali',
            onPressed: onBack ??
                () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/home');
                  }
                },
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: state.isMapView ? AppColors.cream : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: TextField(
                controller: searchController,
                style: const TextStyle(color: AppColors.ink, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Cari rawon, soto, warung...',
                  hintStyle: const TextStyle(color: AppColors.muted, fontSize: 14),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  suffixIcon: searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18, color: AppColors.muted),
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
          ),
          const SizedBox(width: 6),
          Badge(
            backgroundColor: AppColors.danger,
            label: Text('$activeFilters', style: const TextStyle(color: Colors.white)),
            isLabelVisible: activeFilters > 0,
            child: Material(
              color: state.isMapView ? AppColors.brown : AppColors.cream,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onOpenFilter,
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.tune,
                    size: 18,
                    color: state.isMapView ? Colors.white : AppColors.brown,
                  ),
                ),
              ),
            ),
          ),
          if (state.isMapView)
            IconButton(
              icon: const Icon(Icons.format_list_bulleted, color: AppColors.ink),
              tooltip: 'Lihat Mode Daftar',
              onPressed: () => controller.toggleViewMode(),
            ),
        ],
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
              const Icon(Icons.cloud_off, size: 48, color: AppColors.muted),
              const SizedBox(height: 12),
              const Text('Gagal memuat tempat kuliner', style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text('$e', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              const SizedBox(height: 16),
              PrimaryButton(label: 'Coba Lagi', fullWidth: false, onPressed: () => controller.refreshPlaces()),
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
                  const Icon(Icons.search_off, size: 52, color: AppColors.muted),
                  const SizedBox(height: 12),
                  const Text(
                    'Tidak ada tempat kuliner yang sesuai filter',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 16),
                  OutlineButton(label: 'Reset Filter', fullWidth: false, onPressed: onResetFilter),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SubmitPlaceScreen()),
                    ),
                    icon: const Icon(Icons.add_location_alt_outlined, size: 18, color: AppColors.brown),
                    label: const Text(
                      'Tempat tidak ada? Ajukan',
                      style: TextStyle(color: AppColors.brown, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () => controller.refreshPlaces(),
          child: ListView.separated(
            scrollCacheExtent: const ScrollCacheExtent.pixels(600),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: places.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (ctx, idx) {
              final place = places[idx];
              return AppPlaceListTile(
                key: ValueKey(place.id),
                place: place,
                onTap: () => context.push('/places/${place.id}'),
                tags: [
                  TagPill(
                    label: place.isOpen ? 'Buka' : 'Tutup',
                    variant: place.isOpen ? TagPillVariant.cream : TagPillVariant.outlined,
                  ),
                  if (place.halal) const TagPill(label: 'Halal', variant: TagPillVariant.outlined),
                  if (place.distanceFormatted.isNotEmpty)
                    TagPill(label: place.distanceFormatted, variant: TagPillVariant.outlined),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class ExploreQuickFilterBar extends StatelessWidget {
  final ExploreState state;
  final ExploreController controller;

  const ExploreQuickFilterBar({
    super.key,
    required this.state,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final isNearby = state.filter.radiusKm <= 2.5;
    final isOpen = state.filter.openNow == true;
    final isUnder25k = state.filter.priceMax == 25000;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            AppChip(
              label: 'Dekat saya',
              selected: isNearby,
              onSelected: (_) => controller.applyFilter(
                state.filter.copyWith(radiusKm: isNearby ? 50.0 : 2.0, sort: 'distance_asc'),
              ),
            ),
            const SizedBox(width: 8),
            AppChip(
              label: 'Buka',
              selected: isOpen,
              onSelected: (_) => controller.applyFilter(
                state.filter.copyWith(openNow: !isOpen, clearOpenNow: isOpen),
              ),
            ),
            const SizedBox(width: 8),
            AppChip(
              label: 'Rp < 25rb',
              selected: isUnder25k,
              onSelected: (_) => controller.applyFilter(
                isUnder25k ? state.filter.copyWith(clearPrice: true) : state.filter.copyWith(priceMax: 25000),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
