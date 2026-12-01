class TasteWeight {
  final String tagKey;
  final double weight;

  const TasteWeight({required this.tagKey, required this.weight});

  factory TasteWeight.fromJson(Map<String, dynamic> json) => TasteWeight(
        tagKey: json['tagKey'] as String,
        weight: (json['weight'] as num).toDouble(),
      );
}

class UserProfileModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? photoUrl;
  final int spiceLevel;
  final bool halalOnly;
  final int budgetMin;
  final int budgetMax;
  final bool notificationsEnabled;
  final List<String> cuisines;
  final List<TasteWeight> tasteProfile;

  const UserProfileModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.photoUrl,
    required this.spiceLevel,
    required this.halalOnly,
    required this.budgetMin,
    required this.budgetMax,
    required this.notificationsEnabled,
    required this.cuisines,
    required this.tasteProfile,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final rawCuisines = json['cuisinePrefs'] as List<dynamic>? ?? [];
    final cuisineList = rawCuisines
        .map((c) => (c as Map<String, dynamic>)['cuisine'] as String)
        .toList();

    final rawTaste = json['tasteProfile'] as List<dynamic>? ?? [];
    final tasteList = rawTaste
        .map((t) => TasteWeight.fromJson(t as Map<String, dynamic>))
        .toList();

    return UserProfileModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String? ?? 'USER',
      photoUrl: json['photoUrl'] as String?,
      spiceLevel: (json['spiceLevel'] as num?)?.toInt() ?? 1,
      halalOnly: json['halalOnly'] as bool? ?? false,
      budgetMin: (json['budgetMin'] as num?)?.toInt() ?? 10000,
      budgetMax: (json['budgetMax'] as num?)?.toInt() ?? 50000,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      cuisines: cuisineList,
      tasteProfile: tasteList,
    );
  }

  UserProfileModel copyWith({
    String? name,
    bool? notificationsEnabled,
    String? photoUrl,
    int? spiceLevel,
    bool? halalOnly,
    int? budgetMin,
    int? budgetMax,
    List<String>? cuisines,
    List<TasteWeight>? tasteProfile,
  }) =>
      UserProfileModel(
        id: id,
        name: name ?? this.name,
        email: email,
        role: role,
        photoUrl: photoUrl ?? this.photoUrl,
        spiceLevel: spiceLevel ?? this.spiceLevel,
        halalOnly: halalOnly ?? this.halalOnly,
        budgetMin: budgetMin ?? this.budgetMin,
        budgetMax: budgetMax ?? this.budgetMax,
        notificationsEnabled:
            notificationsEnabled ?? this.notificationsEnabled,
        cuisines: cuisines ?? this.cuisines,
        tasteProfile: tasteProfile ?? this.tasteProfile,
      );
}
