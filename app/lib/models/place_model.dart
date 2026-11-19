class PlaceModel {
  final String id;
  final String name;
  final String? description;
  final String address;
  final String city;
  final double lat;
  final double lng;
  final String type;
  final List<String> cuisine;
  final List<String> signatureMenu;
  final int priceMin;
  final int priceMax;
  final bool halal;
  final double ratingAvg;
  final int ratingCount;
  final String? openTime;
  final String? closeTime;
  final bool isOpen;
  final double? distanceKm;
  final List<String> photoUrls;

  const PlaceModel({
    required this.id,
    required this.name,
    this.description,
    required this.address,
    required this.city,
    required this.lat,
    required this.lng,
    required this.type,
    required this.cuisine,
    required this.signatureMenu,
    required this.priceMin,
    required this.priceMax,
    required this.halal,
    required this.ratingAvg,
    required this.ratingCount,
    this.openTime,
    this.closeTime,
    required this.isOpen,
    this.distanceKm,
    this.photoUrls = const [],
  });

  factory PlaceModel.fromJson(Map<String, dynamic> json) {
    final rawPhotos = json['photos'] as List<dynamic>? ?? [];
    final photoList = rawPhotos
        .map((p) => (p as Map<String, dynamic>)['url'] as String? ?? '')
        .where((u) => u.isNotEmpty)
        .toList();

    return PlaceModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      address: json['address'] as String,
      city: json['city'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      type: json['type'] as String,
      cuisine: (json['cuisine'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      signatureMenu: (json['signatureMenu'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      priceMin: (json['priceMin'] as num?)?.toInt() ?? 0,
      priceMax: (json['priceMax'] as num?)?.toInt() ?? 0,
      halal: json['halal'] as bool? ?? true,
      ratingAvg: (json['ratingAvg'] as num?)?.toDouble() ?? 0.0,
      ratingCount: (json['ratingCount'] as num?)?.toInt() ?? 0,
      openTime: json['openTime'] as String?,
      closeTime: json['closeTime'] as String?,
      isOpen: json['isOpen'] as bool? ?? true,
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
      photoUrls: photoList,
    );
  }

  String get priceRangeFormatted {
    if (priceMin == 0 && priceMax == 0) return 'Harga bervariasi';
    return 'Rp ${priceMin ~/ 1000}rb - ${priceMax ~/ 1000}rb';
  }

  String get distanceFormatted {
    if (distanceKm == null) return '';
    if (distanceKm! < 1.0) {
      return '${(distanceKm! * 1000).round()} m';
    }
    return '${distanceKm!.toStringAsFixed(1)} km';
  }
}
