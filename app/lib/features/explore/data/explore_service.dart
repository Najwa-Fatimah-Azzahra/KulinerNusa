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
  int maxPages = 5,
  CancelToken? cancelToken,
}) async {
  final all = <PlaceModel>[];
  var page = 1;
  var totalPages = 1;

  do {
    final params = {
      ...filter.toQueryParams(lat, lng),
      'page': page,
      'limit': 20,
    };
    final res = await _dio.get(
      '/places',
      queryParameters: params,
      cancelToken: cancelToken,
    );
    final inner = (res.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    final list = inner['data'] as List<dynamic>;

    all.addAll(list.map((e) => PlaceModel.fromJson(e as Map<String, dynamic>)));

    final pagination = inner['pagination'] as Map<String, dynamic>?;
    totalPages = (pagination?['totalPages'] as num?)?.toInt() ?? 1;
    page++;
  } while (page <= totalPages && page <= maxPages);

  return all;
}
}
