import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../models/place_model.dart';
import 'explore_controller.dart';
import 'widgets/filter_bottom_sheet.dart';
import 'widgets/place_card.dart';
import 'widgets/place_summary_bottom_card.dart';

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

  List<Marker> _buildMarkers(List<PlaceModel> places, ExploreController ctrl) {
    return places.map((p) {
      return Marker(
        point: LatLng(p.lat, p.lng),
        width: 36,
        height: 36,
        child: GestureDetector(
          onTap: () => ctrl.selectPlace(p),
          child: Tooltip(
            message: '${p.name}\n${p.priceRangeFormatted}',
            child: Container(
              decoration: BoxDecoration(
                color: p.isOpen ? const Color(0xFFC84825) : const Color(0xFF7A726D),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.restaurant,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(exploreControllerProvider);
    final ctrl = ref.read(exploreControllerProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    // Geser peta otomatis jika koordinat pusat berubah atau setelah hasil filter/cari selesai dimuat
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
            // ── Konten Utama: Peta atau Daftar ────────────────────────
            Positioned.fill(
              child: Column(
                children: [
                  const SizedBox(height: 72),
                  Expanded(
                    child: state.isMapView
                        ? _buildMapView(context, state, ctrl, placesList)
                        : _buildListView(context, state, ctrl, placesList),
                  ),
                ],
              ),
            ),

            // ── Top Search & Filter Bar ────────────────────────────────
            Positioned(
              top: 10,
              left: 14,
              right: 14,
              child: _buildSearchBar(context, state, ctrl, activeFilters),
            ),

            // ── Tombol "Cari di area ini" ──────────────────────────────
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
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onPressed: () => ctrl.searchCurrentArea(),
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Cari di area ini'),
                  ),
                ),
              ),

            // ── Kartu Ringkas Tempat saat Marker Diketuk ───────────────
            if (state.isMapView && state.selectedPlace != null)
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: PlaceSummaryBottomCard(
                  place: state.selectedPlace!,
                  onClose: () => ctrl.selectPlace(null),
                  onDetail: () {
                    context.push('/places/${state.selectedPlace!.id}');
                  },
                ),
              ),
          ],
        ),
      ),
      // Tombol Re-center GPS
      floatingActionButton: state.isMapView && state.selectedPlace == null
          ? FloatingActionButton.small(
              heroTag: 'my_location_fab',
              backgroundColor: scheme.surface,
              foregroundColor: scheme.primary,
              tooltip: 'Lokasi Saya',
              onPressed: () async {
                await ctrl.centerToMyLocation();
                final s = ref.read(exploreControllerProvider);
                _mapController.move(
                  LatLng(s.centerLat, s.centerLng),
                  14.0,
                );
              },
              child: const Icon(Icons.my_location),
            )
          : null,
    );
  }

  Widget _buildSearchBar(
    BuildContext context,
    ExploreState state,
    ExploreController ctrl,
    int activeFilters,
  ) {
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
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: 'Cari kuliner, rawon, soto...',
                  hintStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchCtrl.clear();
                            ctrl.onSearchChanged('');
                          },
                        )
                      : null,
                ),
                onChanged: (val) {
                  setState(() {});
                  ctrl.onSearchChanged(val);
                },
              ),
            ),
            Badge(
              label: Text('$activeFilters'),
              isLabelVisible: activeFilters > 0,
              child: IconButton(
                icon: Icon(Icons.tune, color: activeFilters > 0 ? scheme.primary : null),
                tooltip: 'Filter',
                onPressed: () => _openFilterBottomSheet(context, state, ctrl),
              ),
            ),
            IconButton(
              icon: Icon(state.isMapView ? Icons.format_list_bulleted : Icons.map_outlined),
              tooltip: state.isMapView ? 'Lihat Mode Daftar' : 'Lihat Mode Peta',
              onPressed: () => ctrl.toggleViewMode(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapView(
    BuildContext context,
    ExploreState state,
    ExploreController ctrl,
    List<PlaceModel> places,
  ) {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: LatLng(state.centerLat, state.centerLng),
            initialZoom: 13.0,
            onPositionChanged: (pos, hasGesture) {
              if (hasGesture) {
                ctrl.onMapCameraMoved(pos.center.latitude, pos.center.longitude);
              }
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.kulinernusa.app',
            ),
            MarkerLayer(markers: _buildMarkers(places, ctrl)),
          ],
        ),
        if (state.places.isLoading)
          const Positioned(
            top: 16,
            left: 0,
            right: 0,
            child: Center(
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 8),
                      Text('Memuat tempat kuliner...', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
          ),

        // Indikator jika error
        if (state.places.hasError)
          Positioned(
            bottom: 24,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.red[800],
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 4),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Gagal memuat: ${state.places.error}',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton(
                    onPressed: () => ctrl.refreshPlaces(),
                    child: const Text('Coba Lagi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              ),
            ),
          ),

        // Indikator jika 0 tempat ditemukan (muncul di bawah agar tidak menabrak search bar)
        if (!state.places.isLoading && !state.places.hasError && places.isEmpty)
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF2D2522).withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 6),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.amber, size: 18),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Tidak ada tempat sesuai filter',
                      style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFE88A6E),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onPressed: () {
                      _searchCtrl.clear();
                      ctrl.resetFilter();
                    },
                    child: const Text('Reset', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildListView(
    BuildContext context,
    ExploreState state,
    ExploreController ctrl,
    List<PlaceModel> places,
  ) {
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
                onPressed: () => ctrl.refreshPlaces(),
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
                    onPressed: () {
                      _searchCtrl.clear();
                      ctrl.resetFilter();
                    },
                    child: const Text('Reset Filter'),
                  ),
                ],
              ),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () => ctrl.refreshPlaces(),
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 24),
            itemCount: places.length,
            itemBuilder: (ctx, idx) {
              final place = places[idx];
              return PlaceCard(
                place: place,
                onTap: () {
                  context.push('/places/${place.id}');
                },
              );
            },
          ),
        );
      },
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
