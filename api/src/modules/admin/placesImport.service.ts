import { prisma } from '../../config/database';
import {
  ImportPreviewItem,
  ImportResult,
  isDuplicatePlace,
  priceLevelToRange,
  suggestTags,
} from './placesImportHelpers';
import { previewImport, previewOsmImport } from './placesImportProviders';

export type { GooglePlaceRaw, ImportPreviewItem, ImportResult } from './placesImportHelpers';
export { suggestTags, previewImport, previewOsmImport };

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
    const lat = base.lat + i * 0.005 - 0.01;
    const lng = base.lng + i * 0.005 - 0.01;
    const dup = await isDuplicatePlace(id, lat, lng, name);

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
  void keywords;
  let imported = 0;
  let skipped = 0;
  const ids: string[] = [];

  for (const item of selectedItems) {
    const dup = await isDuplicatePlace(item.googlePlaceId, item.lat, item.lng, item.name);
    if (dup) {
      skipped++;
      continue;
    }

    const { min: priceMin, max: priceMax } = priceLevelToRange(item.priceLevel ?? undefined);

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
