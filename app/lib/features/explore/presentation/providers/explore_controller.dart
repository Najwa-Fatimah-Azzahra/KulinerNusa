import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/models/place_model.dart';
import '../../../onboarding/data/onboarding_service.dart';
import '../../domain/explore_filter.dart';
import '../../data/explore_service.dart';

final exploreServiceProvider = Provider<ExploreService>((_) => ExploreService());

class ExploreState {
  final AsyncValue<List<PlaceModel>> places;
  final ExploreFilter filter;
  final double? userLat;
  final double? userLng;
  final double centerLat;
  final double centerLng;
  final PlaceModel? selectedPlace;
  final bool isMapView;
  final bool canSearchThisArea;

  const ExploreState({
    required this.places,
    this.filter = const ExploreFilter(),
    this.userLat,
    this.userLng,
    this.centerLat = kDefaultLat,
    this.centerLng = kDefaultLng,
    this.selectedPlace,
    this.isMapView = true,
    this.canSearchThisArea = false,
  });

  ExploreState copyWith({
    AsyncValue<List<PlaceModel>>? places,
    ExploreFilter? filter,
    double? userLat,
    double? userLng,
    double? centerLat,
    double? centerLng,
    PlaceModel? selectedPlace,
    bool clearSelectedPlace = false,
    bool? isMapView,
    bool? canSearchThisArea,
  }) =>
      ExploreState(
        places: places ?? this.places,
        filter: filter ?? this.filter,
        userLat: userLat ?? this.userLat,
        userLng: userLng ?? this.userLng,
        centerLat: centerLat ?? this.centerLat,
        centerLng: centerLng ?? this.centerLng,
        selectedPlace:
            clearSelectedPlace ? null : (selectedPlace ?? this.selectedPlace),
        isMapView: isMapView ?? this.isMapView,
        canSearchThisArea: canSearchThisArea ?? this.canSearchThisArea,
      );
}

class ExploreController extends AutoDisposeNotifier<ExploreState> {
  Timer? _debounceTimer;
  CancelToken? _cancelToken;
  double? _pendingLat;
  double? _pendingLng;

  @override
  ExploreState build() {
    ref.onDispose(() {
      _debounceTimer?.cancel();
      _cancelToken?.cancel('disposed');
    });
    Future.microtask(() => _init());
    return const ExploreState(places: AsyncLoading());
  }

  Future<void> _init() async {
    // 1. Ambil lokasi terakhir dari SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final lastLat = prefs.getDouble('last_lat') ?? kDefaultLat;
    final lastLng = prefs.getDouble('last_lng') ?? kDefaultLng;

    // 2. Ambil radius default dari settings jika ada (default 50 km mencakup Surabaya, Sidoarjo, Gresik)
    final defaultRadius = prefs.getInt('default_search_radius_km') ?? 50;

    state = state.copyWith(
      userLat: lastLat,
      userLng: lastLng,
      centerLat: lastLat,
      centerLng: lastLng,
      filter: state.filter.copyWith(radiusKm: defaultRadius.toDouble()),
    );

    await refreshPlaces();
  }

  Future<void> refreshPlaces() async {
    _cancelToken?.cancel('superseded');
    final token = CancelToken();
    _cancelToken = token;

    state = state.copyWith(places: const AsyncLoading(), canSearchThisArea: false);
    try {
      final svc = ref.read(exploreServiceProvider);
      final list = await svc.fetchPlaces(
        state.filter,
        lat: state.centerLat,
        lng: state.centerLng,
        cancelToken: token,
      );
      if (token.isCancelled) return;
      state = state.copyWith(places: AsyncData(list));
    } on DioException catch (e, st) {
      if (e.type == DioExceptionType.cancel || token.isCancelled) return;
      state = state.copyWith(places: AsyncError(e, st));
    } catch (e, st) {
      if (token.isCancelled) return;
      state = state.copyWith(places: AsyncError(e, st));
    }
  }

  void onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      state = state.copyWith(filter: state.filter.copyWith(q: query));
      refreshPlaces();
    });
  }

  void applyFilter(ExploreFilter newFilter) {
    // Jika user pilih filter kota, pindah center peta ke kota tersebut
    // supaya marker langsung terlihat di layar
    double newLat = state.centerLat;
    double newLng = state.centerLng;
    if (newFilter.city != null && newFilter.city!.isNotEmpty) {
      switch (newFilter.city!.toLowerCase()) {
        case 'surabaya':
          newLat = -7.2575; newLng = 112.7521;
        case 'sidoarjo':
          newLat = -7.4463; newLng = 112.7183;
        case 'gresik':
          newLat = -7.1569; newLng = 112.6553;
      }
    }
    state = state.copyWith(
      filter: newFilter,
      centerLat: newLat,
      centerLng: newLng,
      canSearchThisArea: false,
    );
    refreshPlaces();
  }

  void resetFilter() {
    state = state.copyWith(
      filter: ExploreFilter(
        radiusKm: state.filter.radiusKm,
        q: state.filter.q,
      ),
    );
    refreshPlaces();
  }

  void selectPlace(PlaceModel? place) {
    state = state.copyWith(
      selectedPlace: place,
      clearSelectedPlace: place == null,
    );
  }

  void toggleViewMode() {
    state = state.copyWith(isMapView: !state.isMapView);
  }

  void onMapCameraMoved(double lat, double lng) {
    _pendingLat = lat;
    _pendingLng = lng;
    if (!state.canSearchThisArea) {
      state = state.copyWith(canSearchThisArea: true);
    }
  }

  Future<void> searchCurrentArea() async {
    if (_pendingLat != null && _pendingLng != null) {
      state = state.copyWith(centerLat: _pendingLat, centerLng: _pendingLng);
    }
    await refreshPlaces();
  }

  Future<void> centerToMyLocation() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );
      state = state.copyWith(
        userLat: pos.latitude,
        userLng: pos.longitude,
        centerLat: pos.latitude,
        centerLng: pos.longitude,
      );
      await refreshPlaces();
    } catch (_) {
      // Fallback tetap di posisi sebelumnya
    }
  }
}

final exploreControllerProvider =
    AutoDisposeNotifierProvider<ExploreController, ExploreState>(
  ExploreController.new,
);
