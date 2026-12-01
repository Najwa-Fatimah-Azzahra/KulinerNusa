import {
  GooglePlaceRaw,
  ImportPreviewItem,
  isDuplicatePlace,
  suggestTags,
} from './placesImportHelpers';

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
      const dup = await isDuplicatePlace(p.id, lat, lng, p.displayName.text);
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

const CITY_PHOTON_BBOX: Record<string, string> = {
  Surabaya: '112.60,-7.35,112.85,-7.18',
  Sidoarjo: '112.55,-7.55,112.83,-7.33',
  Gresik: '112.45,-7.30,112.70,-7.05',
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
      Accept: 'application/json',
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
  const rawQuery = keywords.join(' ').replace(/-/g, ' ').trim();
  if (!rawQuery) return [];

  const words = rawQuery.toLowerCase().split(/\s+/).filter((w) => w.length >= 2);
  let features = await fetchPhoton(rawQuery, cityBbox);

  if (features.length === 0 && cityBbox !== GERBANG_BBOX) {
    features = await fetchPhoton(rawQuery, GERBANG_BBOX);
  }

  const seenIds = new Set<string>();
  const items: ImportPreviewItem[] = [];

  for (const f of features) {
    const props = f.properties ?? {};
    const coords = f.geometry?.coordinates;
    const name = props.name?.trim();
    if (!name || !coords || coords.length < 2) continue;

    const osmVal = (props.osm_value ?? '').toLowerCase();
    if (!CULINARY_OSM_VALUES.has(osmVal)) continue;

    const nameLower = name.toLowerCase().replace(/-/g, ' ');
    const matchesKeyword =
      nameLower.includes(rawQuery.toLowerCase()) ||
      (words.length > 0 && words.every((w) => nameLower.includes(w)));
    if (!matchesKeyword) continue;

    const lng = coords[0];
    const lat = coords[1];
    const osmId = `osm_${props.osm_type ?? 'N'}_${props.osm_id ?? `${lat.toFixed(5)}_${lng.toFixed(5)}`}`;
    if (seenIds.has(osmId)) continue;
    seenIds.add(osmId);

    const addrParts = [props.street, props.housenumber, props.district, props.city ?? city].filter(Boolean);
    const address = addrParts.length > 0 ? addrParts.join(', ') : `${city}, Jawa Timur`;

    const types = [osmVal || 'restaurant'];
    const dup = await isDuplicatePlace(osmId, lat, lng, name);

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
