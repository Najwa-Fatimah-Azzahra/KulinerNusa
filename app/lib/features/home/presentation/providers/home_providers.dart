import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/models/place_model.dart';
import '../../../../core/services/notification_service.dart';
import '../../../onboarding/data/onboarding_service.dart';
import '../../../recommendation/domain/recommendation_model.dart';
import '../../../recommendation/presentation/providers/recommendation_providers.dart';
import '../../domain/context_model.dart';

final demoModeProvider = StateProvider<String>((_) => 'REALTIME');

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
  return svc.fetchContext(
    lat: lat,
    lng: lng,
    demoCondition: demoCondition,
    demoHour: demoHour,
  );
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
    NotificationService.instance.saveLastRecommendation(recs.first.place.name, recs.first.place.city);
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
