class ExploreFilter {
  final String? q;
  final String? city;
  final String? type;
  final String? cuisine;
  final bool? halal;
  final bool? openNow;
  final int? priceMin;
  final int? priceMax;
  final double? ratingMin;
  final double radiusKm;
  final String sort;

  const ExploreFilter({
    this.q,
    this.city,
    this.type,
    this.cuisine,
    this.halal,
    this.openNow,
    this.priceMin,
    this.priceMax,
    this.ratingMin,
    this.radiusKm = 50.0,
    this.sort = 'distance_asc',
  });

  int get activeFilterCount {
    int count = 0;
    if (city != null && city!.isNotEmpty) count++;
    if (type != null && type!.isNotEmpty) count++;
    if (cuisine != null && cuisine!.isNotEmpty) count++;
    if (halal == true) count++;
    if (openNow == true) count++;
    if (priceMin != null || priceMax != null) count++;
    if (ratingMin != null && ratingMin! > 0) count++;
    if (radiusKm < 45.0) count++;
    return count;
  }

  ExploreFilter copyWith({
    String? q,
    String? city,
    String? type,
    String? cuisine,
    bool? halal,
    bool? openNow,
    int? priceMin,
    int? priceMax,
    double? ratingMin,
    double? radiusKm,
    String? sort,
    bool clearCity = false,
    bool clearType = false,
    bool clearCuisine = false,
    bool clearHalal = false,
    bool clearOpenNow = false,
    bool clearPrice = false,
    bool clearRating = false,
  }) {
    return ExploreFilter(
      q: q ?? this.q,
      city: clearCity ? null : (city ?? this.city),
      type: clearType ? null : (type ?? this.type),
      cuisine: clearCuisine ? null : (cuisine ?? this.cuisine),
      halal: clearHalal ? null : (halal ?? this.halal),
      openNow: clearOpenNow ? null : (openNow ?? this.openNow),
      priceMin: clearPrice ? null : (priceMin ?? this.priceMin),
      priceMax: clearPrice ? null : (priceMax ?? this.priceMax),
      ratingMin: clearRating ? null : (ratingMin ?? this.ratingMin),
      radiusKm: radiusKm ?? this.radiusKm,
      sort: sort ?? this.sort,
    );
  }

  Map<String, dynamic> toQueryParams(double? lat, double? lng) {
    final map = <String, dynamic>{
      'radiusKm': radiusKm,
      'sort': (lat == null || lng == null) && sort == 'distance_asc' ? 'newest' : sort,
      'limit': 50,
    };
    if (q != null && q!.trim().isNotEmpty) map['q'] = q!.trim();
    if (city != null && city!.isNotEmpty) map['city'] = city;
    if (type != null && type!.isNotEmpty) map['type'] = type;
    if (cuisine != null && cuisine!.isNotEmpty) map['cuisine'] = cuisine;
    if (halal != null) map['halal'] = halal.toString();
    if (openNow != null) map['openNow'] = openNow.toString();
    if (priceMin != null) map['priceMin'] = priceMin;
    if (priceMax != null) map['priceMax'] = priceMax;
    if (ratingMin != null && ratingMin! > 0) map['ratingMin'] = ratingMin;
    if (lat != null && lng != null) {
      map['lat'] = lat;
      map['lng'] = lng;
    }
    return map;
  }
}
