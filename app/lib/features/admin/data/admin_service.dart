import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/models/place_model.dart';

class AdminService {
  final _dio = ApiClient.instance.dio;

  Future<Map<String, dynamic>> getStats() async {
    final res = await _dio.get('/admin/stats');
    final raw = res.data;
    return (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? raw['data'] as Map<String, dynamic>
        : raw as Map<String, dynamic>;
  }

  Future<List<PlaceModel>> getPendingPlaces() async {
    final res = await _dio.get('/admin/places/pending');
    final raw = res.data;
    final list = (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? (raw['data'] as List<dynamic>? ?? [])
        : (raw as List<dynamic>? ?? []);
    return list.map((p) => PlaceModel.fromJson(p as Map<String, dynamic>)).toList();
  }

  Future<void> verifyPlace(String id) async {
    await _dio.patch('/admin/places/$id/verify');
  }

  Future<void> rejectPlace(String id) async {
    await _dio.patch('/admin/places/$id/reject');
  }

  Future<void> updatePlacePhotos(String placeId, List<String> photos) async {
    await _dio.patch('/admin/places/$placeId/photos', data: {'photos': photos});
  }

  Future<List<PlaceModel>> getUntaggedPlaces() async {
    final res = await _dio.get('/admin/places/untagged');
    final raw = res.data;
    final list = (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? (raw['data'] as List<dynamic>? ?? [])
        : (raw as List<dynamic>? ?? []);
    return list.map((p) => PlaceModel.fromJson(p as Map<String, dynamic>)).toList();
  }

  Future<void> updatePlaceTags(String id, Map<String, dynamic> tags) async {
    await _dio.patch('/admin/places/$id/tags', data: tags);
  }

  Future<List<Map<String, dynamic>>> getReports() async {
    final res = await _dio.get('/admin/reports');
    final raw = res.data;
    final list = (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? (raw['data'] as List<dynamic>? ?? [])
        : (raw as List<dynamic>? ?? []);
    return list.cast<Map<String, dynamic>>();
  }

  Future<void> resolveReport(String id) async {
    await _dio.patch('/admin/reports/$id/resolve');
  }

  Future<void> hideReview(String id) async {
    await _dio.patch('/admin/reviews/$id/hide');
  }

  Future<Map<String, dynamic>> getConfig() async {
    final res = await _dio.get('/admin/config');
    final raw = res.data;
    return (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? raw['data'] as Map<String, dynamic>
        : raw as Map<String, dynamic>;
  }

  Future<void> updateConfig(Map<String, dynamic> weights) async {
    await _dio.put('/admin/config', data: {'weights': weights});
  }

  Future<List<Map<String, dynamic>>> getUsers([String? query]) async {
    final res = await _dio.get(
      '/admin/users',
      queryParameters: query != null && query.isNotEmpty ? {'q': query} : null,
    );
    final raw = res.data;
    final list = (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? (raw['data'] as List<dynamic>? ?? [])
        : (raw as List<dynamic>? ?? []);
    return list.cast<Map<String, dynamic>>();
  }

  Future<void> updateUserRole(String id, String role) async {
    await _dio.patch('/admin/users/$id/role', data: {'role': role});
  }

  Future<void> deleteUser(String id) async {
    await _dio.delete('/admin/users/$id');
  }

  // ── Fitur 13: Import Google Places API ──────────────────────────────────────

  Future<Map<String, dynamic>> previewImportPlaces({
    required String city,
    required List<String> keywords,
    bool demo = false,
    String? source,
  }) async {
    final res = await _dio.post(
      '/admin/import/places-api',
      data: {
        'city': city,
        'keywords': keywords,
        'mode': 'preview',
        'demo': demo,
        if (source != null) 'source': source,
      },
      options: Options(receiveTimeout: const Duration(seconds: 25)),
    );
    final raw = res.data;
    return (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? raw['data'] as Map<String, dynamic>
        : raw as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> commitImportPlaces({
    required String city,
    required List<String> keywords,
    required List<Map<String, dynamic>> selectedItems,
  }) async {
    final res = await _dio.post('/admin/import/places-api', data: {
      'city': city,
      'keywords': keywords,
      'mode': 'commit',
      'selectedItems': selectedItems,
    });
    final raw = res.data;
    return (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? raw['data'] as Map<String, dynamic>
        : raw as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> getImportQueue() async {
    final res = await _dio.get('/admin/import/queue');
    final raw = res.data;
    final list = (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? (raw['data'] as List<dynamic>? ?? [])
        : (raw as List<dynamic>? ?? []);
    return list.cast<Map<String, dynamic>>();
  }
}
