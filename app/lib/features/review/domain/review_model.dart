import '../../../core/config/api_config.dart';

class ReviewPhotoModel {
  final String id;
  final String url;

  const ReviewPhotoModel({
    required this.id,
    required this.url,
  });

  String get fullUrl {
    if (url.startsWith('http')) return url;
    final serverUrl = kApiBaseUrl.replaceAll('/api/v1', '');
    return '$serverUrl$url';
  }

  factory ReviewPhotoModel.fromJson(Map<String, dynamic> json) {
    return ReviewPhotoModel(
      id: json['id'] as String? ?? '',
      url: json['url'] as String? ?? '',
    );
  }
}

class ReviewModel {
  final String id;
  final String placeId;
  final String userId;
  final String userName;
  final int rating;
  final String? comment;
  final DateTime createdAt;
  final List<ReviewPhotoModel> photos;

  const ReviewModel({
    required this.id,
    required this.placeId,
    required this.userId,
    required this.userName,
    required this.rating,
    this.comment,
    required this.createdAt,
    this.photos = const [],
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final userObj = json['user'] as Map<String, dynamic>?;
    final photosList = json['photos'] as List<dynamic>? ?? [];

    return ReviewModel(
      id: json['id'] as String? ?? '',
      placeId: json['placeId'] as String? ?? '',
      userId: json['userId'] as String? ?? (userObj?['id'] as String? ?? ''),
      userName: userObj?['name'] as String? ?? 'Pengguna',
      rating: (json['rating'] as num?)?.toInt() ?? 5,
      comment: json['comment'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      photos: photosList
          .map((p) => ReviewPhotoModel.fromJson(p as Map<String, dynamic>))
          .toList(),
    );
  }
}
