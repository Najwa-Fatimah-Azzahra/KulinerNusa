import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/models/place_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_feedback_widgets.dart';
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
                CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.fromLTRB(48, 96, 48, 48), maxZoom: 15.0),
              );
            }
          } catch (_) {}
        }
      }
    });

    final placesList = state.places.valueOrNull ?? [];
    final activeFilters = state.filter.activeFilterCount;

    if (state.isMapView) {
      return _buildFullMapScaffold(context, state, ctrl, placesList, activeFilters);
    }
    return _buildExploreScaffold(context, state, ctrl, placesList, activeFilters);
  }

  Widget _buildExploreScaffold(
    BuildContext context,
    ExploreState state,
    ExploreController ctrl,
    List<PlaceModel> placesList,
    int activeFilters,
  ) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 225,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ExploreMapView(
                      mapController: _mapController,
                      state: state,
                      controller: ctrl,
                      places: placesList,
                      usePriceMarkers: true,
                      onResetFilter: () {
                        _searchCtrl.clear();
                        ctrl.resetFilter();
                      },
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
                  Positioned(
                    right: 14,
                    bottom: 14,
                    child: Material(
                      color: AppColors.surface,
                      shape: const StadiumBorder(side: BorderSide(color: AppColors.border)),
                      child: InkWell(
                        customBorder: const StadiumBorder(),
                        onTap: () => ctrl.toggleViewMode(),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.map_outlined, size: 16, color: AppColors.brown),
                              SizedBox(width: 6),
                              Text('Buka peta', style: TextStyle(color: AppColors.brown, fontWeight: FontWeight.w800, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExploreQuickFilterBar(state: state, controller: ctrl),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: Text(
                        '${placesList.length} tempat dalam ${state.filter.radiusKm.toStringAsFixed(0)} km',
                        style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Expanded(
                      child: ExploreListView(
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
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 1,
        items: const [
          AppBottomNavItem(label: 'Beranda', icon: Icons.home_outlined, activeIcon: Icons.home),
          AppBottomNavItem(label: 'Jelajah', icon: Icons.map_outlined, activeIcon: Icons.map),
          AppBottomNavItem(label: 'Makan Apa', icon: Icons.restaurant_outlined, activeIcon: Icons.restaurant),
          AppBottomNavItem(label: 'Profil', icon: Icons.person_outline, activeIcon: Icons.person),
        ],
        onTap: (idx) {
          switch (idx) {
            case 0:
              context.go('/home');
            case 2:
              context.push('/what-to-eat');
            case 3:
              context.push('/profile');
          }
        },
      ),
    );
  }

  Widget _buildFullMapScaffold(
    BuildContext context,
    ExploreState state,
    ExploreController ctrl,
    List<PlaceModel> placesList,
    int activeFilters,
  ) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: ExploreMapView(
                mapController: _mapController,
                state: state,
                controller: ctrl,
                places: placesList,
                onResetFilter: () {
                  _searchCtrl.clear();
                  ctrl.resetFilter();
                },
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
                onBack: () => ctrl.toggleViewMode(),
                onOpenFilter: () => _openFilterBottomSheet(context, state, ctrl),
                onSearchTextChanged: () => setState(() {}),
              ),
            ),
            if (state.canSearchThisArea)
              Positioned(
                top: 76,
                left: 0,
                right: 0,
                child: Center(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.brown,
                      side: const BorderSide(color: AppColors.border),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => ctrl.searchCurrentArea(),
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Cari di area ini', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
            if (state.selectedPlace != null)
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: PlaceSummaryBottomCard(
                  place: state.selectedPlace!,
                  onClose: () => ctrl.selectPlace(null),
                  onDetail: () => context.push('/places/${state.selectedPlace!.id}'),
                ),
              )
            else
              Positioned(
                right: 16,
                bottom: 20,
                child: Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () async {
                      await ctrl.centerToMyLocation();
                      final s = ref.read(exploreControllerProvider);
                      _mapController.move(LatLng(s.centerLat, s.centerLng), 14.0);
                    },
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(Icons.my_location, color: AppColors.brown, size: 20),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _openFilterBottomSheet(BuildContext context, ExploreState state, ExploreController ctrl) {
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
