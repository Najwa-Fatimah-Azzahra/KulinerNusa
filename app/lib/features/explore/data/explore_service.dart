import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/models/place_model.dart';
import '../domain/explore_filter.dart';

class ExploreService {
  final Dio _dio = ApiClient.instance.dio;

  Future<List<PlaceModel>> fetchPlaces(
    ExploreFilter filter, {
    double? lat,
    double? lng,
  }) async {
    final queryParams = filter.toQueryParams(lat, lng);
    final res = await _dio.get('/places', queryParameters: queryParams);
    final data = res.data as Map<String, dynamic>;
    final innerData = (data['data'] as Map<String, dynamic>)['data'] as List<dynamic>;

    return innerData
        .map((item) => PlaceModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
