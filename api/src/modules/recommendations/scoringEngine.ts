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
}

export const DEFAULT_WEIGHTS: ScoreWeights = {
  taste: 0.5,
  distance: 0.25,
  budget: 0.25,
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
 * Hitung Skor Akhir Gabungan
 */
export function calculateFinalScore(
  scores: { taste: number; distance: number; budget: number },
  weights: ScoreWeights = DEFAULT_WEIGHTS,
): number {
  const totalWeight = weights.taste + weights.distance + weights.budget;
  if (totalWeight <= 0) return 0;

  const finalScore =
    (scores.taste * weights.taste +
      scores.distance * weights.distance +
      scores.budget * weights.budget) /
    totalWeight;

  return Math.round(finalScore * 10000) / 10000;
}
