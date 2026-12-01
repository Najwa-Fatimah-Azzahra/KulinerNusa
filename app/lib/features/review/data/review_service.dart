import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/network/api_client.dart';
import '../domain/review_model.dart';

class ReviewService {
  final _dio = ApiClient.instance.dio;

  Future<List<ReviewModel>> getReviews(String placeId) async {
    final res = await _dio.get('/places/$placeId/reviews');
    final raw = res.data;
    final list = (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? (raw['data'] as List<dynamic>? ?? [])
        : (raw as List<dynamic>? ?? []);
    return list
        .map((r) => ReviewModel.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  Future<ReviewModel> submitReview({
    required String placeId,
    required int rating,
    String? comment,
    List<XFile> photos = const [],
  }) async {
    final formData = FormData();
    formData.fields.add(MapEntry('rating', rating.toString()));
    if (comment != null && comment.trim().isNotEmpty) {
      formData.fields.add(MapEntry('comment', comment.trim()));
    }

    for (final photo in photos) {
      final bytes = await photo.readAsBytes();
      formData.files.add(
        MapEntry(
          'photos',
          MultipartFile.fromBytes(
            bytes,
            filename: photo.name.isNotEmpty ? photo.name : 'review.jpg',
          ),
        ),
      );
    }

    final res = await _dio.post(
      '/places/$placeId/reviews',
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );

    final raw = res.data;
    final map = (raw is Map<String, dynamic> && raw.containsKey('data'))
        ? raw['data'] as Map<String, dynamic>
        : raw as Map<String, dynamic>;
    return ReviewModel.fromJson(map);
  }

  Future<void> reportReview(String reviewId, String reason) async {
    await _dio.post(
      '/reviews/$reviewId/report',
      data: {'reason': reason},
    );
  }

  Future<void> deleteReview(String reviewId) async {
    await _dio.delete('/reviews/$reviewId');
  }
}
