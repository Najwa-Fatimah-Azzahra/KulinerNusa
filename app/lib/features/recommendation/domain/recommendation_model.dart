import '../../../core/models/place_model.dart';

class RecommendationModel {
  final PlaceModel place;
  final double score;
  final double tasteScore;
  final double distanceScore;
  final double budgetScore;
  final String explanation;

  const RecommendationModel({
    required this.place,
    required this.score,
    required this.tasteScore,
    required this.distanceScore,
    required this.budgetScore,
    required this.explanation,
  });

  factory RecommendationModel.fromJson(Map<String, dynamic> json) {
    final comps = json['components'] as Map<String, dynamic>? ?? {};

    return RecommendationModel(
      place: PlaceModel.fromJson(json['place'] as Map<String, dynamic>? ?? {}),
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
      tasteScore: (comps['taste'] as num?)?.toDouble() ?? 0.0,
      distanceScore: (comps['distance'] as num?)?.toDouble() ?? 0.0,
      budgetScore: (comps['budget'] as num?)?.toDouble() ?? 0.0,
      explanation: (json['explanation'] ?? '').toString(),
    );
  }

  /// Perkiraan waktu tempuh motor (kecepatan rata-rata ~25 km/jam di kota)
  String get travelTimeFormatted {
    if (place.distanceKm == null) return '';
    final minutes = (place.distanceKm! * 2.5).round();
    if (minutes <= 1) return '~1 mnt';
    return '~$minutes mnt';
  }
}
