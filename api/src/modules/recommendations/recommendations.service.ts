import { prisma } from '../../config/database';
import { haversineDistance, isOpenNow } from '../places/places.utils';
import {
  cosineSimilarity,
  buildPlaceTasteVector,
  buildUserTasteVector,
} from './tasteProfile';
import {
  passesHardFilter,
  calculateDistanceScore,
  calculateBudgetScore,
  calculateFinalScore,
  DEFAULT_WEIGHTS,
  ScoreWeights,
} from './scoringEngine';
import { buildExplanation } from './explanationBuilder';

export interface RecommendationQuery {
  userId?: string;
  lat?: number;
  lng?: number;
  budget?: number;
  radiusKm?: number;
  limit?: number;
}

export interface RecommendationResult {
  place: any;
  score: number;
  components: {
    taste: number;
    distance: number;
    budget: number;
  };
  explanation: string;
}

export async function getRecommendations(
  query: RecommendationQuery,
): Promise<RecommendationResult[]> {
  const limit = query.limit || 10;
  const radiusKm = query.radiusKm || 5;

  // 1. Ambil data profil & preferensi pengguna jika ada
  let userTasteVector: Record<string, number> = {};
  let userBudgetMin = 10000;
  let userBudgetMax = query.budget || 50000;
  let userHalalOnly = false;

  if (query.userId) {
    const user = await prisma.user.findUnique({
      where: { id: query.userId },
      include: {
        tasteProfile: true,
      },
    });

    if (user) {
      userHalalOnly = user.halalOnly;
      userBudgetMin = user.budgetMin;
      if (!query.budget) userBudgetMax = user.budgetMax;
      userTasteVector = buildUserTasteVector(user.tasteProfile, user.spiceLevel);
    }
  }

  // 2. Baca bobot dari app_config jika ada
  let weights: ScoreWeights = DEFAULT_WEIGHTS;
  try {
    const configRow = await prisma.appConfig.findUnique({
      where: { key: 'recommendation_weights' },
    });
    if (configRow && typeof configRow.value === 'object' && configRow.value !== null) {
      const val = configRow.value as any;
      weights = {
        taste: typeof val.taste === 'number' ? val.taste : DEFAULT_WEIGHTS.taste,
        distance: typeof val.distance === 'number' ? val.distance : DEFAULT_WEIGHTS.distance,
        budget: typeof val.budget === 'number' ? val.budget : DEFAULT_WEIGHTS.budget,
      };
    }
  } catch (_) {
    // Gunakan DEFAULT_WEIGHTS jika config belum ada
  }

  // 3. Ambil seluruh tempat kuliner terverifikasi
  const places = await prisma.place.findMany({
    where: { status: 'VERIFIED' },
    include: { photos: true },
  });

  const hasGps = query.lat !== undefined && query.lng !== undefined;
  const scoredPlaces: RecommendationResult[] = [];

  for (const place of places) {
    const openStatus = isOpenNow(place.openTime, place.closeTime, place.closedDays);
    const distance = hasGps
      ? haversineDistance(query.lat!, query.lng!, place.lat, place.lng)
      : undefined;

    // Hard filter
    const passed = passesHardFilter({
      status: place.status,
      isOpen: openStatus,
      halal: place.halal,
      priceMin: place.priceMin,
      distanceKm: distance,
      userHalalOnly,
      userBudgetMax,
      userRadiusKm: radiusKm,
    });

    if (!passed) continue;

    // Hitung Komponen Skor
    const placeVector = buildPlaceTasteVector(place);
    const tasteScore = cosineSimilarity(userTasteVector, placeVector);
    const distanceScore = distance !== undefined
      ? calculateDistanceScore(distance, radiusKm)
      : 0.5;
    const budgetScore = calculateBudgetScore(
      place.priceMin,
      place.priceMax,
      userBudgetMin,
      userBudgetMax,
    );

    const finalScore = calculateFinalScore(
      { taste: tasteScore, distance: distanceScore, budget: budgetScore },
      weights,
    );

    const explanation = buildExplanation({
      placeName: place.name,
      tasteScore,
      distanceScore,
      budgetScore,
      distanceKm: distance,
      priceMin: place.priceMin,
      priceMax: place.priceMax,
      cuisine: place.cuisine,
    });

    scoredPlaces.push({
      place: {
        ...place,
        isOpen: openStatus,
        distanceKm: distance,
      },
      score: finalScore,
      components: {
        taste: Math.round(tasteScore * 1000) / 1000,
        distance: Math.round(distanceScore * 1000) / 1000,
        budget: Math.round(budgetScore * 1000) / 1000,
      },
      explanation,
    });
  }

  // 4. Urutkan berdasarkan skor akhir tertinggi
  scoredPlaces.sort((a, b) => b.score - a.score);

  return scoredPlaces.slice(0, limit);
}
