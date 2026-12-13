import '../../../core/network/api_client.dart';

class SubmittedPlaceItem {
  final String id;
  final String name;
  final String address;
  final String city;
  final String type;
  final String status;
  final String? photoUrl;
  final DateTime? createdAt;

  const SubmittedPlaceItem({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.type,
    required this.status,
    this.photoUrl,
    this.createdAt,
  });

  factory SubmittedPlaceItem.fromJson(Map<String, dynamic> json) {
    final photos = json['photos'] as List<dynamic>? ?? const [];
    String? firstPhoto;
    if (photos.isNotEmpty) {
      final first = photos.first;
      if (first is Map<String, dynamic>) {
        firstPhoto = first['url'] as String?;
      } else if (first is String) {
        firstPhoto = first;
      }
    }
    return SubmittedPlaceItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      type: json['type'] as String? ?? 'makanan_berat',
      status: json['status'] as String? ?? 'PENDING',
      photoUrl: firstPhoto,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}

class PlaceSubmissionService {
  final _dio = ApiClient.instance.dio;

  Future<void> submitPlace(Map<String, dynamic> payload) async {
    await _dio.post('/places', data: payload);
  }

  Future<List<SubmittedPlaceItem>> getMySubmissions() async {
    final res = await _dio.get('/places/mine');
    final raw = res.data;
    final list = (raw is Map<String, dynamic> && raw['data'] is List)
        ? raw['data'] as List<dynamic>
        : (raw is List ? raw : const <dynamic>[]);
    return list
        .map((e) => SubmittedPlaceItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
