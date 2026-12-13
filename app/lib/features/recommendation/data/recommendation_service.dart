import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../home/domain/context_model.dart';
import '../../../core/models/place_model.dart';
import '../domain/recommendation_model.dart';

class RecommendationService {
  final Dio _dio = ApiClient.instance.dio;

  Future<ContextModel> fetchContext({
    double? lat,
    double? lng,
    String? demoCondition,
    int? demoHour,
  }) async {
    final query = <String, dynamic>{};
    if (lat != null) query['lat'] = lat;
    if (lng != null) query['lng'] = lng;
    if (demoCondition != null) query['demoCondition'] = demoCondition;
    if (demoHour != null) query['demoHour'] = demoHour;

    final res = await _dio.get('/weather/context', queryParameters: query);
    final raw = res.data;
    final map = (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? raw['data'] as Map<String, dynamic>
        : raw as Map<String, dynamic>;

    return ContextModel.fromJson(map);
  }

  Future<List<RecommendationModel>> fetchRecommendations({
    double? lat,
    double? lng,
    int? budget,
    double? radiusKm,
    int limit = 10,
    String? demoCondition,
    int? demoHour,
  }) async {
    final query = <String, dynamic>{
      'limit': limit,
    };
    if (lat != null) query['lat'] = lat;
    if (lng != null) query['lng'] = lng;
    if (budget != null) query['budget'] = budget;
    if (radiusKm != null) query['radiusKm'] = radiusKm;
    if (demoCondition != null) query['demoCondition'] = demoCondition;
    if (demoHour != null) query['demoHour'] = demoHour;

    final res = await _dio.get('/recommendations', queryParameters: query);
    final raw = res.data;
    final list = (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? (raw['data'] as List<dynamic>? ?? [])
        : (raw as List<dynamic>? ?? []);

    return list
        .map((e) => RecommendationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<RecommendationModel>> whatToEat({
    required int budget,
    int peopleCount = 1,
    double? lat,
    double? lng,
    double? radiusKm,
    String? preference,
  }) async {
    final body = <String, dynamic>{
      'budget': budget,
      'peopleCount': peopleCount,
    };
    if (lat != null) body['lat'] = lat;
    if (lng != null) body['lng'] = lng;
    if (radiusKm != null) body['radiusKm'] = radiusKm;
    if (preference != null && preference.isNotEmpty) {
      body['preference'] = preference;
    }

    final res = await _dio.post('/recommendations/what-to-eat', data: body);
    final raw = res.data;
    final list = (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? (raw['data'] as List<dynamic>? ?? [])
        : (raw as List<dynamic>? ?? []);

    return list
        .map((e) => RecommendationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<RecommendationModel?> getRandomRecommendation({
    int? budget,
    int peopleCount = 1,
    double? lat,
    double? lng,
    double? radiusKm,
  }) async {
    final body = <String, dynamic>{
      'peopleCount': peopleCount,
    };
    if (budget != null) body['budget'] = budget;
    if (lat != null) body['lat'] = lat;
    if (lng != null) body['lng'] = lng;
    if (radiusKm != null) body['radiusKm'] = radiusKm;

    final res = await _dio.post('/recommendations/random', data: body);
    final raw = res.data;
    final data = (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? raw['data']
        : raw;

    if (data == null || data is! Map<String, dynamic>) return null;
    return RecommendationModel.fromJson(data);
  }

  Future<List<PlaceModel>> fetchNearbyPlaces({
    double? lat,
    double? lng,
    int limit = 5,
  }) async {
    final query = <String, dynamic>{
      'limit': limit,
      'sort': 'distance_asc',
      'openNow': 'true',
    };
    if (lat != null) query['lat'] = lat;
    if (lng != null) query['lng'] = lng;

    final res = await _dio.get('/places', queryParameters: query);
    final raw = res.data;
    final list = (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? ((raw['data'] as Map<String, dynamic>?)?['data'] as List<dynamic>? ?? [])
        : [];

    return list
        .map((e) => PlaceModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
