/**
 * placesImport.service.ts
 * Fitur 13: Import tempat dari Google Places API (Text Search v1)
 *
 * Strategi:
 * - Gunakan Google Places API v1 (New) Text Search dengan field mask minimal
 * - Mode "preview" → kembalikan hasil tanpa simpan
 * - Mode "commit"  → simpan yang dipilih, skip duplikat
 * - Deteksi duplikat: googlePlaceId EXACT, atau nama mirip + jarak < 50m
 * - Simpan sebagai source=GOOGLE_PLACES, status=PENDING, taggedByAdmin=false
 * - Usulan tag otomatis dari kata kunci (pedas, manis, gurih, dll.)
 * - TIDAK menyimpan foto atau ulasan Google
 */

import { prisma } from '../../config/database';

// ── Tipe ─────────────────────────────────────────────────────────────────────

export interface GooglePlaceRaw {
  id: string;             // Google Place ID
  displayName: { text: string; languageCode: string };
  formattedAddress: string;
  location: { latitude: number; longitude: number };
  types?: string[];
  priceLevel?: string;    // PRICE_LEVEL_INEXPENSIVE, etc.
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
  isDuplicate: boolean;    // sudah ada di DB
  suggestedTags: string[]; // usulan dari kata kunci
}

export interface ImportResult {
  imported: number;
  skipped: number;
  ids: string[];           // ID baris yang baru dibuat
}

// ── Helper: harga estimasi dari priceLevel ────────────────────────────────────

function priceLevelToRange(level?: string): { min: number; max: number } {
  switch (level) {
    case 'PRICE_LEVEL_FREE':         return { min: 0,     max: 0 };
    case 'PRICE_LEVEL_INEXPENSIVE':  return { min: 5000,  max: 25000 };
    case 'PRICE_LEVEL_MODERATE':     return { min: 25000, max: 75000 };
    case 'PRICE_LEVEL_EXPENSIVE':    return { min: 75000, max: 200000 };
    case 'PRICE_LEVEL_VERY_EXPENSIVE': return { min: 200000, max: 500000 };
    default:                         return { min: 10000, max: 50000 };
  }
}

// ── Helper: jarak Haversine (meter) ──────────────────────────────────────────

function haversineMeters(lat1: number, lng1: number, lat2: number, lng2: number): number {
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

// ── Helper: usulan tag dari kata kunci & tipe ─────────────────────────────────

export function suggestTags(keywords: string[], types: string[]): string[] {
  // Pecah semua kata jadi token lowercase
  const text = [...keywords, ...types].join(' ').toLowerCase();
  const words = text.split(/[\s_,-]+/);
  const tags: string[] = [];

  const hasWord = (...targets: string[]) => targets.some((t) => words.includes(t) || words.some((w) => w.startsWith(t)));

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

// ── Helper: deteksi duplikat di DB ────────────────────────────────────────────

async function isDuplicate(googlePlaceId: string, lat: number, lng: number, name: string): Promise<boolean> {
  // 1. Cek exact googlePlaceId
  const byId = await prisma.place.findUnique({ where: { googlePlaceId } });
  if (byId) return true;

  // 2. Cek proximity: nama mirip (case-insensitive contains) + jarak < 50m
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

// ── Fetch ke Google Places API v1 (Text Search) ───────────────────────────────

const PLACES_API_BASE = 'https://places.googleapis.com/v1/places:searchText';
const FIELD_MASK = [
  'places.id',
  'places.displayName',
  'places.formattedAddress',
  'places.location',
  'places.types',
  'places.priceLevel',
  'places.rating',
  'places.userRatingCount',
  'places.primaryTypeDisplayName',
].join(',');

async function fetchPlacesPage(
  apiKey: string,
  textQuery: string,
  pageToken?: string,
): Promise<{ places: GooglePlaceRaw[]; nextPageToken?: string }> {
  const body: Record<string, any> = { textQuery, maxResultCount: 20 };
  if (pageToken) body.pageToken = pageToken;

  const res = await fetch(PLACES_API_BASE, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'X-Goog-Api-Key': apiKey,
      'X-Goog-FieldMask': FIELD_MASK,
    },
    body: JSON.stringify(body),
  });

  if (!res.ok) {
    const text = await res.text();
    throw new Error(`Google Places API error ${res.status}: ${text}`);
  }

  const json = (await res.json()) as { places?: GooglePlaceRaw[]; nextPageToken?: string };
  return { places: json.places ?? [], nextPageToken: json.nextPageToken };
}

// ── Service: Preview ──────────────────────────────────────────────────────────

/**
 * Ambil hasil dari Google Places API + tandai duplikat, tapi TIDAK simpan ke DB.
 * Batas: maks 2 halaman (40 tempat) per sesi untuk hemat kuota.
 */
export async function previewImport(
  apiKey: string,
  city: string,
  keywords: string[],
): Promise<ImportPreviewItem[]> {
  const textQuery = `${keywords.join(' ')} ${city}`;
  const items: ImportPreviewItem[] = [];

  let pageToken: string | undefined;
  let pages = 0;
  const MAX_PAGES = 2;

  do {
    const { places, nextPageToken } = await fetchPlacesPage(apiKey, textQuery, pageToken);
    pageToken = nextPageToken;
    pages++;

    for (const p of places) {
      const lat = p.location.latitude;
      const lng = p.location.longitude;
      const dup = await isDuplicate(p.id, lat, lng, p.displayName.text);
      items.push({
        googlePlaceId: p.id,
        name: p.displayName.text,
        address: p.formattedAddress,
        lat,
        lng,
        types: p.types ?? [],
        priceLevel: p.priceLevel ?? null,
        googleRating: p.rating ?? null,
        isDuplicate: dup,
        suggestedTags: suggestTags(keywords, p.types ?? []),
      });
    }
  } while (pageToken && pages < MAX_PAGES);

  return items;
}

// ── Service: Preview OpenStreetMap (Photon API - Cepat & Gratis tanpa API Key) ─

const CITY_PHOTON_BBOX: Record<string, string> = {
  Surabaya: '112.60,-7.35,112.85,-7.18',
  Sidoarjo: '112.55,-7.55,112.83,-7.33',
  Gresik:   '112.45,-7.30,112.70,-7.05',
};

const CULINARY_OSM_VALUES = new Set([
  'restaurant',
  'fast_food',
  'cafe',
  'food_court',
  'ice_cream',
  'bakery',
  'beverage',
  'bar',
  'pub',
  'biergarten',
]);

const OSM_FOOD_TAGS = [
  'amenity:restaurant',
  'amenity:fast_food',
  'amenity:cafe',
  'amenity:food_court',
  'amenity:ice_cream',
  'amenity:bakery',
]
  .map((t) => `osm_tag=${encodeURIComponent(t)}`)
  .join('&');

async function fetchPhoton(q: string, bbox: string) {
  const url = `https://photon.komoot.io/api/?q=${encodeURIComponent(q)}&bbox=${bbox}&limit=25&${OSM_FOOD_TAGS}`;
  const res = await fetch(url, {
    headers: {
      'Accept': 'application/json',
      'User-Agent': 'KulinerNusa/1.0',
    },
    signal: AbortSignal.timeout(8000),
  });
  if (!res.ok) {
    throw new Error(`OpenStreetMap Photon error ${res.status}`);
  }
  const json = (await res.json()) as {
    features?: Array<{
      geometry?: { coordinates?: [number, number] };
      properties?: {
        osm_id?: number;
        osm_type?: string;
        osm_key?: string;
        osm_value?: string;
        name?: string;
        street?: string;
        housenumber?: string;
        district?: string;
        city?: string;
      };
    }>;
  };
  return json.features ?? [];
}

export async function previewOsmImport(
  city: string,
  keywords: string[],
): Promise<ImportPreviewItem[]> {
  const GERBANG_BBOX = '112.45,-7.55,112.88,-7.05';
  const cityBbox = CITY_PHOTON_BBOX[city] ?? GERBANG_BBOX;
  const rawQuery = keywords.join(' ').trim();
  if (!rawQuery) return [];

  const words = rawQuery.toLowerCase().split(/\s+/).filter((w) => w.length >= 3);
  const mainWord = words.length > 1 ? words[words.length - 1] : rawQuery;

  let features = await fetchPhoton(rawQuery, cityBbox);

  // Jika frasa multi-kata (misal "nasi pecel") terlalu spesifik, coba kata kunci utama ("pecel")
  if (features.length === 0 && words.length > 1) {
    features = await fetchPhoton(mainWord, cityBbox);
  }

  // Jika di kota target (misal Sidoarjo/Gresik) data OSM kosong, perluas ke Surabaya & sekitarnya
  if (features.length === 0 && cityBbox !== GERBANG_BBOX) {
    features = await fetchPhoton(rawQuery, GERBANG_BBOX);
    if (features.length === 0 && words.length > 1) {
      features = await fetchPhoton(mainWord, GERBANG_BBOX);
    }
  }

  const seenIds = new Set<string>();
  const items: ImportPreviewItem[] = [];

  for (const f of features) {
    const props = f.properties ?? {};
    const coords = f.geometry?.coordinates;
    const name = props.name?.trim();
    if (!name || !coords || coords.length < 2) continue;

    // Wajib tempat kuliner asli & namanya relevan dengan kata kunci
    const osmVal = (props.osm_value ?? '').toLowerCase();
    if (!CULINARY_OSM_VALUES.has(osmVal)) continue;

    const nameLower = name.toLowerCase();
    const matchesKeyword = words.length === 0 || words.some((w) => nameLower.includes(w));
    if (!matchesKeyword) continue;

    const lng = coords[0];
    const lat = coords[1];
    const osmId = `osm_${props.osm_type ?? 'N'}_${props.osm_id ?? `${lat.toFixed(5)}_${lng.toFixed(5)}`}`;
    if (seenIds.has(osmId)) continue;
    seenIds.add(osmId);

    const addrParts = [
      props.street,
      props.housenumber,
      props.district,
      props.city ?? city,
    ].filter(Boolean);
    const address = addrParts.length > 0 ? addrParts.join(', ') : `${city}, Jawa Timur`;

    const types = [osmVal || 'restaurant'];
    const dup = await isDuplicate(osmId, lat, lng, name);

    items.push({
      googlePlaceId: osmId,
      name,
      address,
      lat,
      lng,
      types,
      priceLevel: 'PRICE_LEVEL_INEXPENSIVE',
      googleRating: null,
      isDuplicate: dup,
      suggestedTags: suggestTags(keywords, types),
    });
  }

  return items;
}

// ── Service: Preview Mock (Simulasi Demo bila tanpa API Key) ───────────────────

export async function getMockPreview(city: string, keywords: string[]): Promise<ImportPreviewItem[]> {
  const kw = keywords.join(' ');
  const cityCoords: Record<string, { lat: number; lng: number }> = {
    Surabaya: { lat: -7.2575, lng: 112.7521 },
    Sidoarjo: { lat: -7.4478, lng: 112.7183 },
    Gresik: { lat: -7.1566, lng: 112.6555 },
  };
  const base = cityCoords[city] ?? cityCoords['Surabaya'];

  const templates = [
    { suffix: 'Asli Warisan', road: 'Jl. Pemuda No. 12', rating: 4.7, price: 'PRICE_LEVEL_INEXPENSIVE' },
    { suffix: 'Khas Legendaris', road: 'Jl. Basuki Rahmat No. 45', rating: 4.8, price: 'PRICE_LEVEL_MODERATE' },
    { suffix: 'Spesial Sedap Mantap', road: 'Jl. Raya Darmo No. 88', rating: 4.5, price: 'PRICE_LEVEL_INEXPENSIVE' },
    { suffix: 'Pojok Rasa Tradisional', road: 'Jl. Pahlawan No. 23', rating: 4.6, price: 'PRICE_LEVEL_INEXPENSIVE' },
  ];

  const items: ImportPreviewItem[] = [];
  for (let i = 0; i < templates.length; i++) {
    const t = templates[i];
    const name = `${kw.charAt(0).toUpperCase() + kw.slice(1)} ${t.suffix} ${city}`;
    const id = `mock_place_${city.toLowerCase()}_${kw.replace(/\s+/g, '_')}_${i + 1}`;
    const lat = base.lat + (i * 0.005) - 0.01;
    const lng = base.lng + (i * 0.005) - 0.01;
    const dup = await isDuplicate(id, lat, lng, name);

    items.push({
      googlePlaceId: id,
      name,
      address: `${t.road}, ${city}`,
      lat,
      lng,
      types: ['restaurant', 'food', 'point_of_interest'],
      priceLevel: t.price,
      googleRating: t.rating,
      isDuplicate: dup,
      suggestedTags: suggestTags(keywords, ['restaurant']),
    });
  }

  return items;
}

// ── Service: Commit ───────────────────────────────────────────────────────────

/**
 * Simpan tempat yang dipilih admin ke DB.
 * googlePlaceIds yang sudah ada akan di-skip (tidak error).
 */
export async function commitImport(
  adminId: string,
  city: string,
  keywords: string[],
  selectedItems: ImportPreviewItem[],
): Promise<ImportResult> {
  let imported = 0;
  let skipped = 0;
  const ids: string[] = [];

  for (const item of selectedItems) {
    // Cek duplikat sekali lagi saat commit (bisa saja race condition)
    const dup = await isDuplicate(item.googlePlaceId, item.lat, item.lng, item.name);
    if (dup) {
      skipped++;
      continue;
    }

    const { min: priceMin, max: priceMax } = priceLevelToRange(item.priceLevel ?? undefined);

    // Inferensi type dari types Google
    let type: 'makanan_berat' | 'camilan' | 'minuman' = 'makanan_berat';
    const typesLower = item.types.map((t) => t.toLowerCase()).join(' ');
    if (typesLower.includes('cafe') || typesLower.includes('bar') || typesLower.includes('beverage')) {
      type = 'minuman';
    } else if (typesLower.includes('bakery') || typesLower.includes('dessert') || typesLower.includes('ice_cream')) {
      type = 'camilan';
    }

    const place = await prisma.place.create({
      data: {
        name: item.name,
        address: item.address,
        city,
        lat: item.lat,
        lng: item.lng,
        googlePlaceId: item.googlePlaceId,
        type,
        source: 'GOOGLE_PLACES',
        status: 'PENDING',
        taggedByAdmin: false,
        lastSyncedAt: new Date(),
        priceMin,
        priceMax,
        // Usulan tag: set boolean hints, admin konfirmasi lewat PATCH /places/:id/tags
        kuah: item.suggestedTags.includes('kuah'),
        dingin: item.suggestedTags.includes('dingin'),
        hangat: item.suggestedTags.includes('hangat'),
        berat: item.suggestedTags.includes('berat'),
        ringan: item.suggestedTags.includes('ringan'),
        createdById: adminId,
      },
      select: { id: true },
    });

    ids.push(place.id);
    imported++;
  }

  return { imported, skipped, ids };
}
