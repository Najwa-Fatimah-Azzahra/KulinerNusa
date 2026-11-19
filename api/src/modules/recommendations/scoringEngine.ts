/**
 * Mesin Penilaian Rekomendasi (Hard Filter & Scoring)
 */

export interface HardFilterInput {
  status: string;
  isOpen: boolean;
  halal: boolean;
  priceMin: number;
  distanceKm?: number;
  userHalalOnly?: boolean;
  userBudgetMax: number;
  userRadiusKm: number;
}

export interface ScoreWeights {
  taste: number;
  distance: number;
  budget: number;
  weather?: number;
  time?: number;
}

export const BASE_WEIGHTS: ScoreWeights = {
  taste: 0.5,
  distance: 0.25,
  budget: 0.25,
  weather: 0.0,
  time: 0.0,
};

export const DEFAULT_WEIGHTS: ScoreWeights = {
  taste: 0.35,
  weather: 0.20,
  time: 0.15,
  distance: 0.15,
  budget: 0.15,
};

export const FALLBACK_WEIGHTS: ScoreWeights = {
  taste: 0.50,
  weather: 0.00,
  time: 0.20,
  distance: 0.15,
  budget: 0.15,
};

/**
 * Hard filter — tempat harus lolos seluruh kriteria sebelum dinilai
 */
export function passesHardFilter(input: HardFilterInput): boolean {
  if (input.status !== 'VERIFIED') return false;
  if (!input.isOpen) return false;
  if (input.userHalalOnly && !input.halal) return false;

  // Toleransi harga minimal maksimal 130% budget pengguna
  if (input.priceMin > input.userBudgetMax * 1.3) return false;

  // Jarak harus dalam radius
  if (input.distanceKm !== undefined && input.distanceKm > input.userRadiusKm) {
    return false;
  }

  return true;
}

/**
 * Skor Jarak (0.0 - 1.0): peluruhan linear Haversine terhadap radius
 */
export function calculateDistanceScore(distanceKm: number, radiusKm: number): number {
  if (radiusKm <= 0) return 0;
  if (distanceKm <= 0) return 1.0;
  const score = 1.0 - distanceKm / radiusKm;
  return Math.max(0, Math.min(1, score));
}

/**
 * Skor Budget (0.0 - 1.0):
 * - 1.0 jika berada dalam rentang [budgetMin, budgetMax]
 * - 0.9 - 1.0 jika di bawah budgetMin (tetap terjangkau)
 * - Menurun linear hingga 0 jika melebihi budgetMax sampai 130%
 */
export function calculateBudgetScore(
  priceMin: number,
  priceMax: number,
  budgetMin: number,
  budgetMax: number,
): number {
  const avgPrice = (priceMin + priceMax) / 2;

  if (avgPrice >= budgetMin && avgPrice <= budgetMax) {
    return 1.0;
  }

  if (avgPrice < budgetMin) {
    if (budgetMin <= 0) return 1.0;
    const ratio = avgPrice / budgetMin;
    return Math.max(0.5, Math.min(1.0, 0.9 + 0.1 * ratio));
  }

  // Melebihi budgetMax dengan toleransi 30%
  const tolerance = budgetMax * 0.3;
  if (tolerance <= 0) return 0;

  const excess = avgPrice - budgetMax;
  if (excess > tolerance) return 0;

  return Math.max(0, Math.min(1, 1.0 - excess / tolerance));
}

/**
 * Skor Cuaca (0.0 - 1.0):
 * - Hujan/Mendung: kuah/hangat bernilai tinggi, dingin bernilai rendah
 * - Panas (>= 32°C): dingin/minuman bernilai tinggi
 * - Cerah/Normal: netral
 */
export function calculateWeatherScore(
  place: { kuah?: boolean; hangat?: boolean; dingin?: boolean; type?: string },
  condition: string,
): number {
  const cond = condition.toUpperCase();

  if (cond === 'RAIN' || cond === 'CLOUDY') {
    if (place.kuah || place.hangat) return 1.0;
    if (place.dingin) return 0.3;
    return 0.7;
  }

  if (cond === 'HOT') {
    if (place.dingin || place.type === 'minuman') return 1.0;
    if (place.kuah) return 0.5;
    return 0.7;
  }

  return 0.75; // Cuaca netral/cerah
}

/**
 * Skor Waktu Makan (0.0 - 1.0):
 * - Cocokkan mealSarapan, mealSiang, mealMalam, mealCamilan dengan jam aktif
 */
export function calculateTimeScore(
  place: {
    mealSarapan?: boolean;
    mealSiang?: boolean;
    mealMalam?: boolean;
    mealCamilan?: boolean;
    type?: string;
  },
  mealTime: string,
): number {
  if (mealTime === 'sarapan' && place.mealSarapan) return 1.0;
  if (mealTime === 'siang' && place.mealSiang) return 1.0;
  if (mealTime === 'malam' && place.mealMalam) return 1.0;
  if (mealTime === 'camilan' && (place.mealCamilan || place.type === 'camilan')) return 1.0;

  // Jika tempat tidak memiliki tag waktu makan khusus, beri nilai default sedang
  const hasAnyTag =
    place.mealSarapan || place.mealSiang || place.mealMalam || place.mealCamilan;
  if (!hasAnyTag) return 0.6;

  return 0.3;
}

/**
 * Hitung Skor Akhir Gabungan (Mendukung 5 faktor: Selera, Cuaca, Waktu, Jarak, Budget)
 */
export function calculateFinalScore(
  scores: {
    taste: number;
    distance: number;
    budget: number;
    weather?: number;
    time?: number;
  },
  weights?: ScoreWeights,
): number {
  const effectiveWeights =
    weights ??
    (scores.weather !== undefined || scores.time !== undefined
      ? DEFAULT_WEIGHTS
      : BASE_WEIGHTS);

  const wTaste = effectiveWeights.taste ?? 0.35;
  const wDist = effectiveWeights.distance ?? 0.15;
  const wBudget = effectiveWeights.budget ?? 0.15;
  const wWeather = effectiveWeights.weather ?? 0;
  const wTime = effectiveWeights.time ?? 0;

  const sWeather = scores.weather ?? 0;
  const sTime = scores.time ?? 0;

  const totalWeight = wTaste + wDist + wBudget + wWeather + wTime;
  if (totalWeight <= 0) return 0;

  const finalScore =
    (scores.taste * wTaste +
      scores.distance * wDist +
      scores.budget * wBudget +
      sWeather * wWeather +
      sTime * wTime) /
    totalWeight;

  return Math.round(finalScore * 10000) / 10000;
}
