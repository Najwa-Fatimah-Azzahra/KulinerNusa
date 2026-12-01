import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/recommendation_service.dart';

final recommendationServiceProvider =
    Provider<RecommendationService>((_) => RecommendationService());
