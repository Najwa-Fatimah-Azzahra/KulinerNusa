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
  final String? photoVersion;
  final int pedas;
  final int manis;
  final int gurih;
  final bool kuah;
  final bool hangat;
  final bool dingin;
  final bool berat;
  final bool ringan;
  final bool mealSarapan;
  final bool mealSiang;
  final bool mealMalam;
  final bool mealCamilan;
  final String? source;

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
    this.photoVersion,
    this.pedas = 1,
    this.manis = 1,
    this.gurih = 2,
    this.kuah = false,
    this.hangat = true,
    this.dingin = false,
    this.berat = false,
    this.ringan = false,
    this.mealSarapan = false,
    this.mealSiang = false,
    this.mealMalam = false,
    this.mealCamilan = false,
    this.source,
  });

  factory PlaceModel.fromJson(Map<String, dynamic> json) {
    // Dukung format yang dibungkus { data: { ... } } atau langsung { ... }
    final map = (json.containsKey('data') && json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;

    final rawPhotos = map['photos'] as List<dynamic>? ?? [];
    final photoList = rawPhotos
        .map((p) => p is Map<String, dynamic> ? (p['url'] as String? ?? '') : p.toString())
        .where((u) => u.isNotEmpty)
        .toList();
    final firstPhotoMap = rawPhotos.isNotEmpty && rawPhotos.first is Map<String, dynamic>
        ? rawPhotos.first as Map<String, dynamic>
        : null;
    final photoVersion = (firstPhotoMap?['createdAt'] ?? firstPhotoMap?['id'] ?? map['updatedAt'])?.toString();

    return PlaceModel(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      description: map['description'] as String?,
      address: (map['address'] ?? '').toString(),
      city: (map['city'] ?? '').toString(),
      lat: (map['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (map['lng'] as num?)?.toDouble() ?? 0.0,
      type: (map['type'] ?? '').toString(),
      cuisine: (map['cuisine'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      signatureMenu: (map['signatureMenu'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      priceMin: (map['priceMin'] as num?)?.toInt() ?? 0,
      priceMax: (map['priceMax'] as num?)?.toInt() ?? 0,
      halal: map['halal'] as bool? ?? true,
      ratingAvg: (map['ratingAvg'] as num?)?.toDouble() ?? 0.0,
      ratingCount: (map['ratingCount'] as num?)?.toInt() ?? 0,
      openTime: map['openTime'] as String?,
      closeTime: map['closeTime'] as String?,
      isOpen: map['isOpen'] as bool? ?? true,
      distanceKm: (map['distanceKm'] as num?)?.toDouble(),
      photoUrls: photoList,
      photoVersion: photoVersion,
      pedas: (map['pedas'] as num?)?.toInt() ?? 1,
      manis: (map['manis'] as num?)?.toInt() ?? 1,
      gurih: (map['gurih'] as num?)?.toInt() ?? 2,
      kuah: map['kuah'] as bool? ?? false,
      hangat: map['hangat'] as bool? ?? true,
      dingin: map['dingin'] as bool? ?? false,
      berat: map['berat'] as bool? ?? false,
      ringan: map['ringan'] as bool? ?? false,
      mealSarapan: map['mealSarapan'] as bool? ?? false,
      mealSiang: map['mealSiang'] as bool? ?? false,
      mealMalam: map['mealMalam'] as bool? ?? false,
      mealCamilan: map['mealCamilan'] as bool? ?? false,
      source: map['source']?.toString(),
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
