import { prisma } from '../../config/database';

export interface GooglePlaceRaw {
  id: string;
  displayName: { text: string; languageCode: string };
  formattedAddress: string;
  location: { latitude: number; longitude: number };
  types?: string[];
  priceLevel?: string;
  rating?: number;
  userRatingCount?: number;
  primaryTypeDisplayName?: { text: string };
}

export interface ImportPreviewItem {
  googlePlaceId: string;
  name: string;
  address: string;
  lat: number;
  lng: number;
  types: string[];
  priceLevel: string | null;
  googleRating: number | null;
  isDuplicate: boolean;
  suggestedTags: string[];
}

export interface ImportResult {
  imported: number;
  skipped: number;
  ids: string[];
}

export function priceLevelToRange(level?: string): { min: number; max: number } {
  switch (level) {
    case 'PRICE_LEVEL_FREE':
      return { min: 0, max: 0 };
    case 'PRICE_LEVEL_INEXPENSIVE':
      return { min: 5000, max: 25000 };
    case 'PRICE_LEVEL_MODERATE':
      return { min: 25000, max: 75000 };
    case 'PRICE_LEVEL_EXPENSIVE':
      return { min: 75000, max: 200000 };
    case 'PRICE_LEVEL_VERY_EXPENSIVE':
      return { min: 200000, max: 500000 };
    default:
      return { min: 10000, max: 50000 };
  }
}

export function haversineMeters(lat1: number, lng1: number, lat2: number, lng2: number): number {
  const R = 6371000;
  const dLat = ((lat2 - lat1) * Math.PI) / 180;
  const dLng = ((lng2 - lng1) * Math.PI) / 180;
  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos((lat1 * Math.PI) / 180) *
      Math.cos((lat2 * Math.PI) / 180) *
      Math.sin(dLng / 2) ** 2;
  return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

export function suggestTags(keywords: string[], types: string[]): string[] {
  const text = [...keywords, ...types].join(' ').toLowerCase();
  const words = text.split(/[\s_,-]+/);
  const tags: string[] = [];

  const hasWord = (...targets: string[]) =>
    targets.some((t) => words.includes(t) || words.some((w) => w.startsWith(t)));

  if (hasWord('pedas', 'sambal', 'rica', 'cabe', 'cabai')) tags.push('pedas');
  if (hasWord('manis', 'dessert', 'kue', 'roti')) tags.push('manis');
  if (hasWord('gurih', 'rawon', 'soto', 'asin', 'nasi', 'bebek', 'ayam')) tags.push('gurih');
  if (hasWord('kuah', 'soto', 'rawon', 'bakso', 'sup', 'soup', 'gulai')) tags.push('kuah');
  if (hasWord('es', 'ice', 'dingin', 'gelato')) tags.push('dingin');
  if (hasWord('hangat', 'panas', 'hot', 'warm')) tags.push('hangat');
  if (hasWord('berat', 'nasi', 'rawon', 'soto', 'bebek', 'ayam', 'mie', 'meal')) tags.push('berat');
  if (hasWord('camilan', 'snack', 'ringan', 'kue', 'gorengan')) tags.push('ringan');

  return [...new Set(tags)];
}

export async function isDuplicatePlace(
  googlePlaceId: string,
  lat: number,
  lng: number,
  name: string,
): Promise<boolean> {
  const byId = await prisma.place.findUnique({ where: { googlePlaceId } });
  if (byId) return true;

  const nearby = await prisma.place.findMany({
    where: {
      lat: { gte: lat - 0.001, lte: lat + 0.001 },
      lng: { gte: lng - 0.001, lte: lng + 0.001 },
    },
    select: { name: true, lat: true, lng: true },
  });

  for (const p of nearby) {
    const dist = haversineMeters(lat, lng, p.lat, p.lng);
    const nameLower = name.toLowerCase();
    const dbNameLower = p.name.toLowerCase();
    if (dist < 50 && (nameLower.includes(dbNameLower) || dbNameLower.includes(nameLower))) {
      return true;
    }
  }

  return false;
}
