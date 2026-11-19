import { prisma } from '../../config/database';
import { buildPlaceTasteVector } from '../recommendations/tasteProfile';

export interface TasteDeltaOptions {
  action: 'FAVORITE' | 'UNFAVORITE' | 'REVIEW' | 'VIEW' | 'ROUTE_OPENED';
  rating?: number;
}

/**
 * Menghitung nilai delta bobot berdasarkan aksi pengguna.
 * - FAVORITE: +0.10
 * - UNFAVORITE: -0.10
 * - REVIEW rating >= 4: +0.15
 * - REVIEW rating <= 2: -0.15
 * - VIEW (detail): +0.02
 * - ROUTE_OPENED: +0.05
 */
export function getActionDelta(options: TasteDeltaOptions): number {
  switch (options.action) {
    case 'FAVORITE':
      return 0.10;
    case 'UNFAVORITE':
      return -0.10;
    case 'REVIEW':
      if (options.rating !== undefined && options.rating >= 4) return 0.15;
      if (options.rating !== undefined && options.rating <= 2) return -0.15;
      return 0.05; // rating 3: netral / sedikit positif
    case 'VIEW':
      return 0.02;
    case 'ROUTE_OPENED':
      return 0.05;
    default:
      return 0;
  }
}

/**
 * Memperbarui nilai bobot tunggal dengan decay dan batas rentang [0.0, 1.0].
 * Fungsi murni (pure function).
 */
export function calculateUpdatedWeight(
  currentWeight: number,
  delta: number,
  decayRate: number = 0.01,
): number {
  const decayed = currentWeight * (1 - decayRate);
  const updated = decayed + delta;
  const clamped = Math.max(0.0, Math.min(1.0, updated));
  return Math.round(clamped * 1000) / 1000;
}

/**
 * Menerapkan aksi tempat pada seluruh profil selera pengguna.
 * Fungsi murni (pure function) — mudah diuji dengan unit test.
 */
export function applyLearningToTasteProfile(
  currentProfile: Record<string, number>,
  placeVector: Record<string, number>,
  delta: number,
  decayRate: number = 0.01,
): Record<string, number> {
  const updated: Record<string, number> = {};
  const allKeys = new Set([...Object.keys(currentProfile), ...Object.keys(placeVector)]);

  for (const tag of allKeys) {
    const cur = currentProfile[tag] ?? 0.5;
    const placeInfluence = placeVector[tag] ?? 0;

    if (placeInfluence > 0) {
      // Tag ada pada tempat: dapatkan delta proporsional
      updated[tag] = calculateUpdatedWeight(cur, delta * placeInfluence, decayRate);
    } else {
      // Tag tidak ada pada tempat: sedikit decay
      const decayedOnly = cur * (1 - decayRate * 0.5);
      updated[tag] = Math.max(0.0, Math.min(1.0, Math.round(decayedOnly * 1000) / 1000));
    }
  }

  return updated;
}

/**
 * Hook asynchronous untuk memperbarui TasteProfile di database setelah interaksi.
 */
export async function learnFromPlaceAction(
  userId: string,
  placeId: string,
  options: TasteDeltaOptions,
): Promise<void> {
  try {
    const delta = getActionDelta(options);
    if (delta === 0) return;

    const place = await prisma.place.findUnique({
      where: { id: placeId },
      select: {
        pedas: true,
        manis: true,
        gurih: true,
        kuah: true,
        hangat: true,
        dingin: true,
        berat: true,
        ringan: true,
        cuisine: true,
        type: true,
      },
    });

    if (!place) return;

    const placeVector = buildPlaceTasteVector(place);
    const existing = await prisma.tasteProfile.findMany({ where: { userId } });
    const currentProfile: Record<string, number> = {};
    for (const t of existing) {
      currentProfile[t.tagKey] = t.weight;
    }

    const updatedProfile = applyLearningToTasteProfile(currentProfile, placeVector, delta);

    // Upsert hasil ke database
    for (const [tagKey, weight] of Object.entries(updatedProfile)) {
      await prisma.tasteProfile.upsert({
        where: { userId_tagKey: { userId, tagKey } },
        create: { userId, tagKey, weight },
        update: { weight },
      });
    }
  } catch (err) {
    // Learning hook tidak boleh memblokir respon utama jika gagal
    console.warn('[TasteLearning] Gagal update profil selera:', err);
  }
}
