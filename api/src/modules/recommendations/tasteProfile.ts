/**
 * Perhitungan Cosine Similarity dan Pemetaan Vektor Rasa
 */

export interface PlaceAttributes {
  pedas?: number;   // 0 - 3
  manis?: number;   // 0 - 3
  gurih?: number;   // 0 - 3
  kuah?: boolean;
  hangat?: boolean;
  dingin?: boolean;
  berat?: boolean;
  ringan?: boolean;
  cuisine?: string[];
  type?: string;
}

/**
 * Hitung Cosine Similarity antara dua vektor dalam format key-value map.
 * Nilai kembalian berada pada rentang [0.0, 1.0].
 */
export function cosineSimilarity(
  v1: Record<string, number>,
  v2: Record<string, number>,
): number {
  const keys = new Set([...Object.keys(v1), ...Object.keys(v2)]);
  if (keys.size === 0) return 0.5;

  let dotProduct = 0;
  let norm1 = 0;
  let norm2 = 0;

  for (const k of keys) {
    const val1 = v1[k] ?? 0;
    const val2 = v2[k] ?? 0;
    dotProduct += val1 * val2;
    norm1 += val1 * val1;
    norm2 += val2 * val2;
  }

  if (norm1 === 0 || norm2 === 0) return 0.5;

  const sim = dotProduct / (Math.sqrt(norm1) * Math.sqrt(norm2));
  return Math.max(0, Math.min(1, sim));
}

/**
 * Konversi atribut tempat ke representasi vektor bobot [0.0 - 1.0]
 */
export function buildPlaceTasteVector(place: PlaceAttributes): Record<string, number> {
  const vec: Record<string, number> = {};

  if (place.pedas !== undefined) vec['pedas'] = Math.min(1, place.pedas / 3);
  if (place.manis !== undefined) vec['manis'] = Math.min(1, place.manis / 3);
  if (place.gurih !== undefined) vec['gurih'] = Math.min(1, place.gurih / 3);

  if (place.kuah) vec['kuah'] = 1.0;
  if (place.hangat) vec['hangat'] = 1.0;
  if (place.dingin) vec['dingin'] = 1.0;
  if (place.berat) vec['berat'] = 1.0;
  if (place.ringan) vec['ringan'] = 1.0;

  if (Array.isArray(place.cuisine)) {
    for (const c of place.cuisine) {
      if (c && c.trim()) vec[c.trim().toLowerCase()] = 1.0;
    }
  }

  if (place.type) {
    vec[place.type.toLowerCase()] = 0.8;
  }

  return vec;
}

/**
 * Konversi TasteProfile pengguna ke representasi vektor bobot
 */
export function buildUserTasteVector(
  tasteProfiles: Array<{ tagKey: string; weight: number }>,
  spiceLevel?: number,
): Record<string, number> {
  const vec: Record<string, number> = {};

  for (const tp of tasteProfiles) {
    vec[tp.tagKey.toLowerCase()] = Math.max(0, Math.min(1, tp.weight));
  }

  if (spiceLevel !== undefined && !vec['pedas']) {
    vec['pedas'] = Math.min(1, spiceLevel / 3);
  }

  return vec;
}
