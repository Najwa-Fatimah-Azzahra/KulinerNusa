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
  calculateWeatherScore,
  calculateTimeScore,
  calculateFinalScore,
  DEFAULT_WEIGHTS,
  FALLBACK_WEIGHTS,
  ScoreWeights,
} from './scoringEngine';
import { buildExplanation } from './explanationBuilder';
import { getContext, ContextData } from '../weather/weather.service';

export interface RecommendationQuery {
  userId?: string;
  lat?: number;
  lng?: number;
  budget?: number;
  radiusKm?: number;
  limit?: number;
  demoCondition?: string;
  demoHour?: number;
}

export interface RecommendationResult {
  place: any;
  score: number;
  components: {
    taste: number;
    distance: number;
    budget: number;
    weather?: number;
    time?: number;
  };
  explanation: string;
}

export interface RecommendationsResponse {
  context: ContextData;
  recommendations: RecommendationResult[];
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

  // 2. Ambil konteks cuaca & waktu makan
  const context = await getContext(
    query.lat ?? -7.2575,
    query.lng ?? 112.7521,
    query.demoCondition,
    query.demoHour,
  );

  // Bobot default (0.35 selera, 0.20 cuaca, 0.15 waktu, 0.15 jarak, 0.15 budget)
  let weights: ScoreWeights = context.weather.isFallback ? FALLBACK_WEIGHTS : DEFAULT_WEIGHTS;
  try {
    const configRow = await prisma.appConfig.findUnique({
      where: { key: 'recommendation_weights' },
    });
    if (configRow && typeof configRow.value === 'object' && configRow.value !== null) {
      const val = configRow.value as any;
      weights = {
        taste: typeof val.taste === 'number' ? val.taste : weights.taste,
        distance: typeof val.distance === 'number' ? val.distance : weights.distance,
        budget: typeof val.budget === 'number' ? val.budget : weights.budget,
        weather: typeof val.weather === 'number' ? val.weather : weights.weather,
        time: typeof val.time === 'number' ? val.time : weights.time,
      };
    }
  } catch (_) {
    // Gunakan bobot default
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
    const weatherScore = calculateWeatherScore(place, context.weather.condition);
    const timeScore = calculateTimeScore(place, context.mealTime);

    const finalScore = calculateFinalScore(
      {
        taste: tasteScore,
        distance: distanceScore,
        budget: budgetScore,
        weather: weatherScore,
        time: timeScore,
      },
      weights,
    );

    const explanation = buildExplanation({
      placeName: place.name,
      tasteScore,
      distanceScore,
      budgetScore,
      weatherScore,
      timeScore,
      weatherCondition: context.weather.condition,
      mealTime: context.mealTime,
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
        weather: Math.round(weatherScore * 1000) / 1000,
        time: Math.round(timeScore * 1000) / 1000,
      },
      explanation,
    });
  }

  // 4. Urutkan berdasarkan skor akhir tertinggi
  scoredPlaces.sort((a, b) => b.score - a.score);

  return scoredPlaces.slice(0, limit);
}

export interface WhatToEatInput {
  userId?: string;
  budget: number;
  peopleCount?: number;
  lat?: number;
  lng?: number;
  radiusKm?: number;
  preference?: string;
  demoCondition?: string;
  demoHour?: number;
}

/**
 * Fitur 08: 'Makan Apa Hari Ini' — 3 pilihan terbaik sesuai budget dan jumlah orang
 */
export async function getWhatToEat(input: WhatToEatInput): Promise<RecommendationResult[]> {
  const people = Math.max(1, input.peopleCount || 1);
  const budgetPerPerson = Math.floor(input.budget / people);

  // Ambil hingga 100 kandidat dengan radius 25 km agar masakan spesifik (misal Bebek) tidak terpotong
  const candidates = await getRecommendations({
    userId: input.userId,
    lat: input.lat,
    lng: input.lng,
    budget: budgetPerPerson,
    radiusKm: input.radiusKm || 25,
    limit: 100,
    demoCondition: input.demoCondition,
    demoHour: input.demoHour,
  });

  // Jika ada preferensi cepat (misal: 'bebek', 'kuah', 'pedas', 'cemilan manis', 'camilan', atau masakan tertentu)
  if (input.preference) {
    const pref = input.preference.trim().toLowerCase();

    const isMatch = (place: any) => {
      if (pref === 'cemilan manis' || pref === 'camilan manis' || pref === 'manis') {
        return (
          (place.type === 'camilan' || place.type === 'minuman') &&
          (place.manis ?? 0) >= 2 &&
          (place.pedas ?? 0) <= 1
        );
      }
      if (pref === 'camilan') {
        return place.type === 'camilan';
      }
      return (
        (place.cuisine || []).some((c: string) => c.toLowerCase().includes(pref)) ||
        (place.name || '').toLowerCase().includes(pref) ||
        (pref === 'kuah' && place.kuah) ||
        (pref === 'pedas' && place.pedas >= 2)
      );
    };

    const matched = candidates.filter((c) => isMatch(c.place));
    return matched.slice(0, 3);
  }

  return candidates.slice(0, 3);
}

export interface RandomRecommendationInput {
  userId?: string;
  budget?: number;
  peopleCount?: number;
  lat?: number;
  lng?: number;
  radiusKm?: number;
  demoCondition?: string;
  demoHour?: number;
}

/**
 * Fitur 08: Acak berbobot dari kandidat teratas yang lolos filter
 */
export async function getRandomRecommendation(
  input: RandomRecommendationInput,
): Promise<RecommendationResult | null> {
  const people = Math.max(1, input.peopleCount || 1);
  const budgetPerPerson = input.budget ? Math.floor(input.budget / people) : undefined;

  const candidates = await getRecommendations({
    userId: input.userId,
    lat: input.lat,
    lng: input.lng,
    budget: budgetPerPerson,
    radiusKm: input.radiusKm || 10,
    limit: 8,
    demoCondition: input.demoCondition,
    demoHour: input.demoHour,
  });

  if (candidates.length === 0) return null;
  if (candidates.length === 1) return candidates[0];

  // Acak berbobot (weighted random) proporsional kuadrat skor
  const weights = candidates.map((c) => Math.pow(Math.max(0.1, c.score), 2));
  const totalWeight = weights.reduce((sum, w) => sum + w, 0);

  let rand = Math.random() * totalWeight;
  for (let i = 0; i < candidates.length; i++) {
    rand -= weights[i];
    if (rand <= 0) {
      return candidates[i];
    }
  }

  return candidates[0];
}
