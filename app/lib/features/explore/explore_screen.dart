import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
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
  GoogleMapController? _mapController;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Set<Marker> _buildMarkers(List<PlaceModel> places, ExploreController ctrl) {
    return places.map((p) {
      return Marker(
        markerId: MarkerId(p.id),
        position: LatLng(p.lat, p.lng),
        infoWindow: InfoWindow(
          title: p.name,
          snippet: '${p.priceRangeFormatted} • ${p.isOpen ? "Buka" : "Tutup"}',
        ),
        onTap: () => ctrl.selectPlace(p),
      );
    }).toSet();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(exploreControllerProvider);
    final ctrl = ref.read(exploreControllerProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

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
                  const SizedBox(height: 72), // Ruang untuk Search Bar mengambang
                  Expanded(
                    child: state.isMapView
                        ? _buildMapView(context, state, ctrl, placesList)
                        : _buildListView(context, state, ctrl, placesList),
                  ),
                ],
              ),
            ),

            // ── Top Search & Filter Bar (Mengambang di Atas) ────────────
            Positioned(
              top: 10,
              left: 14,
              right: 14,
              child: _buildSearchBar(context, state, ctrl, activeFilters),
            ),

            // ── Tombol "Cari di area ini" saat menggeser peta ──────────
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
                    // Fitur 06: Detail Tempat
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Detail: ${state.selectedPlace!.name} (Fitur 06)'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
      // Tombol Re-center GPS (hanya tampil di mode peta)
      floatingActionButton: state.isMapView && state.selectedPlace == null
          ? FloatingActionButton.small(
              heroTag: 'my_location_fab',
              backgroundColor: scheme.surface,
              foregroundColor: scheme.primary,
              tooltip: 'Lokasi Saya',
              onPressed: () async {
                await ctrl.centerToMyLocation();
                if (_mapController != null && state.userLat != null && state.userLng != null) {
                  _mapController!.animateCamera(
                    CameraUpdate.newLatLng(
                      LatLng(state.userLat!, state.userLng!),
                    ),
                  );
                }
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
            // Tombol Filter dengan Badge Jumlah Filter Aktif
            Badge(
              label: Text('$activeFilters'),
              isLabelVisible: activeFilters > 0,
              child: IconButton(
                icon: Icon(
                  Icons.tune,
                  color: activeFilters > 0 ? scheme.primary : null,
                ),
                tooltip: 'Filter',
                onPressed: () => _openFilterBottomSheet(context, state, ctrl),
              ),
            ),
            // Tombol Switch Mode Peta / Daftar
            IconButton(
              icon: Icon(
                state.isMapView ? Icons.format_list_bulleted : Icons.map_outlined,
              ),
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
    final center = LatLng(state.centerLat, state.centerLng);

    // Jika di Web atau jika Google Maps gagal diinisialisasi
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(
            target: center,
            zoom: 13.0,
          ),
          onMapCreated: (mapCtrl) => _mapController = mapCtrl,
          markers: _buildMarkers(places, ctrl),
          onCameraMove: (pos) {
            ctrl.onMapCameraMoved(pos.target.latitude, pos.target.longitude);
          },
          myLocationEnabled: false, // menggunakan marker manual/custom
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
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
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Detail: ${place.name} (Fitur 06)'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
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
