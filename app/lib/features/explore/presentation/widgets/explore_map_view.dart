import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/models/place_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../place_submission/presentation/screens/submit_place_screen.dart';
import '../providers/explore_controller.dart';

class ExploreMapView extends StatefulWidget {
  final MapController mapController;
  final ExploreState state;
  final ExploreController controller;
  final List<PlaceModel> places;
  final VoidCallback onResetFilter;
  final bool usePriceMarkers;

  const ExploreMapView({
    super.key,
    required this.mapController,
    required this.state,
    required this.controller,
    required this.places,
    required this.onResetFilter,
    this.usePriceMarkers = false,
  });

  @override
  State<ExploreMapView> createState() => _ExploreMapViewState();
}

class _ExploreMapViewState extends State<ExploreMapView> {
  static const int _maxMarkers = 100;
  List<Marker> _cachedMarkers = const [];

  @override
  void initState() {
    super.initState();
    _rebuildMarkers();
  }

  @override
  void didUpdateWidget(covariant ExploreMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.places, widget.places) ||
        oldWidget.state.selectedPlace?.id != widget.state.selectedPlace?.id ||
        oldWidget.usePriceMarkers != widget.usePriceMarkers) {
      _rebuildMarkers();
    }
  }

  void _rebuildMarkers() {
    LatLngBounds? bounds;
    try {
      bounds = widget.mapController.camera.visibleBounds;
    } catch (_) {
      bounds = null;
    }

    Iterable<PlaceModel> visible = widget.places;
    if (bounds != null) {
      final b = bounds;
      final inBounds = widget.places.where(
        (p) =>
            p.lat >= b.south &&
            p.lat <= b.north &&
            p.lng >= b.west &&
            p.lng <= b.east,
      );
      if (inBounds.isNotEmpty) {
        visible = inBounds;
      }
    }

    final limited = visible.take(_maxMarkers);
    final selectedId = widget.state.selectedPlace?.id;

    _cachedMarkers = limited.map((p) {
      final isSelected = selectedId == p.id;
      if (widget.usePriceMarkers) {
        return Marker(
          point: LatLng(p.lat, p.lng),
          width: 72,
          height: 30,
          child: GestureDetector(
            onTap: () => widget.controller.selectPlace(p),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.yellow
                    : (p.isOpen ? AppColors.brown : AppColors.mapGrey),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Center(
                child: Text(
                  'Rp ${(p.priceMin / 1000).round()}rb',
                  style: TextStyle(
                    color: isSelected ? AppColors.brownDark : Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        );
      }

      final markerColor = isSelected
          ? AppColors.orange
          : (p.isOpen ? AppColors.brown : AppColors.mapGrey);

      return Marker(
        point: LatLng(p.lat, p.lng),
        width: 34,
        height: 34,
        child: GestureDetector(
          onTap: () => widget.controller.selectPlace(p),
          child: Tooltip(
            message: '${p.name}\n${p.priceRangeFormatted}',
            child: Container(
              decoration: BoxDecoration(
                color: markerColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
              ),
              child: Icon(
                Icons.restaurant,
                size: 15,
                color: isSelected ? AppColors.brownDark : Colors.white,
              ),
            ),
          ),
        ),
      );
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final places = widget.places;
    final controller = widget.controller;
    final usePriceMarkers = widget.usePriceMarkers;

    return Stack(
      children: [
        FlutterMap(
          mapController: widget.mapController,
          options: MapOptions(
            initialCenter: LatLng(state.centerLat, state.centerLng),
            initialZoom: 13.0,
            onPositionChanged: (pos, hasGesture) {
              if (hasGesture) {
                controller.onMapCameraMoved(pos.center.latitude, pos.center.longitude);
              }
            },
            onMapEvent: (event) {
              if (event is MapEventMoveEnd || event is MapEventFlingAnimationEnd) {
                setState(_rebuildMarkers);
              }
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.kulinernusa.app',
            ),
            MarkerLayer(markers: _cachedMarkers),
            const RichAttributionWidget(
              attributions: [TextSourceAttribution('© OpenStreetMap contributors')],
            ),
          ],
        ),
        if (state.places.isLoading)
          const Positioned(
            top: 76,
            left: 0,
            right: 0,
            child: Center(
              child: Card(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
                      SizedBox(width: 8),
                      Text('Memuat tempat kuliner...', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (state.places.hasError)
          Positioned(
            bottom: 20,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.danger,
                borderRadius: BorderRadius.circular(14),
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
                    onPressed: () => controller.refreshPlaces(),
                    child: const Text('Coba Lagi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
                  ),
                ],
              ),
            ),
          ),
        if (!state.places.isLoading && !state.places.hasError && places.isEmpty && !usePriceMarkers)
          Positioned(
            bottom: 24,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.brownDark,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.yellow, size: 18),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Tidak ada tempat sesuai filter',
                      style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SubmitPlaceScreen()),
                    ),
                    child: const Text('Ajukan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
                  ),
                  TextButton(
                    onPressed: widget.onResetFilter,
                    child: const Text('Reset', style: TextStyle(color: AppColors.yellow, fontWeight: FontWeight.w800, fontSize: 12)),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
