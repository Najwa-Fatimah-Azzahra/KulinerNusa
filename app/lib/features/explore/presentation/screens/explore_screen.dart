import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/models/place_model.dart';
import '../providers/explore_controller.dart';
import '../widgets/explore_list_view.dart';
import '../widgets/explore_map_view.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../widgets/place_summary_bottom_card.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final MapController _mapController = MapController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(exploreControllerProvider);
    final ctrl = ref.read(exploreControllerProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    ref.listen<ExploreState>(exploreControllerProvider, (prev, next) {
      if (prev != null &&
          (prev.centerLat != next.centerLat || prev.centerLng != next.centerLng)) {
        try {
          _mapController.move(LatLng(next.centerLat, next.centerLng), 13.0);
        } catch (_) {}
      }

      if (next.isMapView &&
          prev?.places is AsyncLoading &&
          next.places is AsyncData<List<PlaceModel>>) {
        final list = next.places.valueOrNull ?? [];
        if (list.isNotEmpty) {
          try {
            if (list.length == 1) {
              _mapController.move(LatLng(list[0].lat, list[0].lng), 15.0);
            } else {
              final points = list.map((p) => LatLng(p.lat, p.lng)).toList();
              final bounds = LatLngBounds.fromPoints(points);
              _mapController.fitCamera(
                CameraFit.bounds(
                  bounds: bounds,
                  padding: const EdgeInsets.fromLTRB(48, 96, 48, 48),
                  maxZoom: 15.0,
                ),
              );
            }
          } catch (_) {}
        }
      }
    });

    final placesList = state.places.valueOrNull ?? [];
    final activeFilters = state.filter.activeFilterCount;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Column(
                children: [
                  const SizedBox(height: 72),
                  Expanded(
                    child: state.isMapView
                        ? ExploreMapView(
                            mapController: _mapController,
                            state: state,
                            controller: ctrl,
                            places: placesList,
                            onResetFilter: () {
                              _searchCtrl.clear();
                              ctrl.resetFilter();
                            },
                          )
                        : ExploreListView(
                            state: state,
                            controller: ctrl,
                            places: placesList,
                            onResetFilter: () {
                              _searchCtrl.clear();
                              ctrl.resetFilter();
                            },
                          ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 10,
              left: 14,
              right: 14,
              child: ExploreSearchBar(
                searchController: _searchCtrl,
                state: state,
                controller: ctrl,
                activeFilters: activeFilters,
                onOpenFilter: () => _openFilterBottomSheet(context, state, ctrl),
                onSearchTextChanged: () => setState(() {}),
              ),
            ),
            if (state.isMapView && state.canSearchThisArea)
              Positioned(
                top: 78,
                left: 0,
                right: 0,
                child: Center(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: scheme.surface,
                      foregroundColor: scheme.primary,
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    onPressed: () => ctrl.searchCurrentArea(),
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Cari di area ini'),
                  ),
                ),
              ),
            if (state.isMapView && state.selectedPlace != null)
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: PlaceSummaryBottomCard(
                  place: state.selectedPlace!,
                  onClose: () => ctrl.selectPlace(null),
                  onDetail: () => context.push('/places/${state.selectedPlace!.id}'),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: state.isMapView && state.selectedPlace == null
          ? FloatingActionButton.small(
              heroTag: 'my_location_fab',
              backgroundColor: scheme.surface,
              foregroundColor: scheme.primary,
              tooltip: 'Lokasi Saya',
              onPressed: () async {
                await ctrl.centerToMyLocation();
                final s = ref.read(exploreControllerProvider);
                _mapController.move(LatLng(s.centerLat, s.centerLng), 14.0);
              },
              child: const Icon(Icons.my_location),
            )
          : null,
    );
  }

  void _openFilterBottomSheet(
    BuildContext context,
    ExploreState state,
    ExploreController ctrl,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => FilterBottomSheet(
        initialFilter: state.filter,
        onApply: (f) => ctrl.applyFilter(f),
        onReset: () => ctrl.resetFilter(),
      ),
    );
  }
}
