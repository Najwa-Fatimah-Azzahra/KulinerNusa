import '../../../core/network/api_client.dart';
import '../../../core/models/place_model.dart';

class DetailService {
  final _dio = ApiClient.instance.dio;

  Future<PlaceModel> fetchPlace(String id) async {
    final res = await _dio.get('/places/$id');
    final raw = res.data;
    final map = (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? raw['data'] as Map<String, dynamic>
        : raw as Map<String, dynamic>;
    return PlaceModel.fromJson(map);
  }

  Future<bool> getFavoriteStatus(String placeId) async {
    try {
      final res = await _dio.get('/favorites');
      final raw = res.data;
      final list = (raw is Map<String, dynamic> && raw.containsKey('data'))
          ? (raw['data'] as List<dynamic>? ?? [])
          : (raw as List<dynamic>? ?? []);
      return list.any((p) => p is Map<String, dynamic> && p['id'] == placeId);
    } catch (_) {
      return false;
    }
  }

  Future<bool> toggleFavorite(String placeId, bool currentlyFavorited) async {
    if (currentlyFavorited) {
      await _dio.delete('/favorites/$placeId');
      return false;
    } else {
      await _dio.put('/favorites/$placeId');
      return true;
    }
  }

  Future<void> logEvent(String placeId, String action) async {
    try {
      await _dio.post('/events', data: {'placeId': placeId, 'action': action});
    } catch (_) {
      // event logging tidak boleh gagalkan UI
    }
  }

  Future<List<PlaceModel>> getFavorites() async {
    final res = await _dio.get('/favorites');
    final raw = res.data;
    final list = (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? (raw['data'] as List<dynamic>? ?? [])
        : (raw as List<dynamic>? ?? []);
    return list
        .map((e) => PlaceModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Map<String, dynamic>>> getHistory() async {
    final res = await _dio.get('/events/history');
    final raw = res.data;
    final list = (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? (raw['data'] as List<dynamic>? ?? [])
        : (raw as List<dynamic>? ?? []);
    return list.cast<Map<String, dynamic>>();
  }

  Future<void> reportPlace(String placeId, String reason) async {
    await _dio.post('/places/$placeId/report', data: {'reason': reason});
  }
}
