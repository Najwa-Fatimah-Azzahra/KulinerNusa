import '../../core/api_client.dart';
import '../../models/place_model.dart';

class DetailService {
  final _dio = ApiClient.instance.dio;

  Future<PlaceModel> fetchPlace(String id) async {
    final res = await _dio.get('/places/$id');
    return PlaceModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<bool> getFavoriteStatus(String placeId) async {
    final res = await _dio.get('/favorites');
    final list = res.data as List<dynamic>;
    return list.any((p) => (p as Map<String, dynamic>)['id'] == placeId);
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
    return (res.data as List<dynamic>)
        .map((e) => PlaceModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Map<String, dynamic>>> getHistory() async {
    final res = await _dio.get('/events/history');
    return (res.data as List<dynamic>).cast<Map<String, dynamic>>();
  }

  Future<void> reportPlace(String placeId, String reason) async {
    await _dio.post('/places/$placeId/report', data: {'reason': reason});
  }
}
