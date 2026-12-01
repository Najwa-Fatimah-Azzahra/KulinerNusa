import { prisma } from '../../config/database';
import { buildUserTasteVector } from './tasteProfile';
import { DEFAULT_WEIGHTS, FALLBACK_WEIGHTS, ScoreWeights } from './scoringEngine';

export interface UserRecommendationPrefs {
  tasteVector: Record<string, number>;
  budgetMin: number;
  budgetMax: number;
  halalOnly: boolean;
}

export async function loadUserPreferences(
  userId: string | undefined,
  budgetOverride?: number,
): Promise<UserRecommendationPrefs> {
  let tasteVector: Record<string, number> = {};
  let budgetMin = 10000;
  let budgetMax = budgetOverride || 50000;
  let halalOnly = false;

  if (userId) {
    const user = await prisma.user.findUnique({
      where: { id: userId },
      include: { tasteProfile: true },
    });

    if (user) {
      halalOnly = user.halalOnly;
      budgetMin = user.budgetMin;
      if (!budgetOverride) budgetMax = user.budgetMax;
      tasteVector = buildUserTasteVector(user.tasteProfile, user.spiceLevel);
    }
  }

  return { tasteVector, budgetMin, budgetMax, halalOnly };
}

export async function loadRecommendationWeights(isFallbackWeather: boolean): Promise<ScoreWeights> {
  let weights: ScoreWeights = isFallbackWeather ? FALLBACK_WEIGHTS : DEFAULT_WEIGHTS;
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
  return weights;
}
