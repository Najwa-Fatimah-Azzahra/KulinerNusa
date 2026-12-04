import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/models/place_model.dart';
import '../../../../core/services/notification_service.dart';
import '../../../onboarding/data/onboarding_service.dart';
import '../../../recommendation/domain/recommendation_model.dart';
import '../../../recommendation/presentation/providers/recommendation_providers.dart';
import '../../domain/context_model.dart';

final demoModeProvider = StateProvider<String>((_) => 'REALTIME');

String inferCityLabel(double lat, double lng) {
  if (lat < -7.36) return 'Sidoarjo';
  if (lat > -7.20 && lng < 112.70) return 'Gresik';
  return 'Surabaya';
}

Future<void> saveHomeLocation({
  required double lat,
  required double lng,
  required String label,
}) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setDouble('last_lat', lat);
  await prefs.setDouble('last_lng', lng);
  await prefs.setString('last_location_label', label);
}

final homeLocationLabelProvider = FutureProvider.autoDispose<String>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString('last_location_label');
  if (saved != null && saved.trim().isNotEmpty) return saved;
  final lat = prefs.getDouble('last_lat') ?? kDefaultLat;
  final lng = prefs.getDouble('last_lng') ?? kDefaultLng;
  return '${inferCityLabel(lat, lng)} (Default)';
});

final homeContextProvider = FutureProvider.autoDispose<ContextModel>((ref) async {
  final mode = ref.watch(demoModeProvider);
  final prefs = await SharedPreferences.getInstance();
  final lat = prefs.getDouble('last_lat') ?? kDefaultLat;
  final lng = prefs.getDouble('last_lng') ?? kDefaultLng;

  String? demoCondition;
  int? demoHour;

  if (mode == 'RAIN') {
    demoCondition = 'RAIN';
    demoHour = 12;
  } else if (mode == 'HOT') {
    demoCondition = 'HOT';
    demoHour = 15;
  } else if (mode == 'NIGHT') {
    demoCondition = 'CLEAR';
    demoHour = 19;
  }

  final svc = ref.read(recommendationServiceProvider);
  final ctx = await svc.fetchContext(
    lat: lat,
    lng: lng,
    demoCondition: demoCondition,
    demoHour: demoHour,
  );
  NotificationService.instance.saveWeatherCondition(ctx.weather.condition);
  return ctx;
});

final homeRecommendationsProvider =
    FutureProvider.autoDispose<List<RecommendationModel>>((ref) async {
  final mode = ref.watch(demoModeProvider);
  final prefs = await SharedPreferences.getInstance();
  final lat = prefs.getDouble('last_lat') ?? kDefaultLat;
  final lng = prefs.getDouble('last_lng') ?? kDefaultLng;

  String? demoCondition;
  int? demoHour;

  if (mode == 'RAIN') {
    demoCondition = 'RAIN';
    demoHour = 12;
  } else if (mode == 'HOT') {
    demoCondition = 'HOT';
    demoHour = 15;
  } else if (mode == 'NIGHT') {
    demoCondition = 'CLEAR';
    demoHour = 19;
  }

  final svc = ref.read(recommendationServiceProvider);
  final recs = await svc.fetchRecommendations(
    lat: lat,
    lng: lng,
    limit: 6,
    demoCondition: demoCondition,
    demoHour: demoHour,
  );
  if (recs.isNotEmpty) {
    final first = recs.first.place;
    NotificationService.instance.saveLastRecommendation(
      first.name,
      first.city,
      distanceText: first.distanceFormatted.isNotEmpty ? first.distanceFormatted : null,
      priceMin: first.priceMin > 0 ? first.priceMin : null,
      weatherCondition: demoCondition,
    );
  }
  return recs;
});

final homeNearbyPlacesProvider =
    FutureProvider.autoDispose<List<PlaceModel>>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final lat = prefs.getDouble('last_lat') ?? kDefaultLat;
  final lng = prefs.getDouble('last_lng') ?? kDefaultLng;

  final svc = ref.read(recommendationServiceProvider);
  return svc.fetchNearbyPlaces(lat: lat, lng: lng, limit: 5);
});
