import 'dotenv/config';
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();
const PLACES_SEARCH_URL = 'https://places.googleapis.com/v1/places:searchText';

function parseLimitArg(argv: string[]): number | undefined {
  const arg = argv.find((a) => a.startsWith('--limit='));
  if (!arg) return undefined;
  const n = parseInt(arg.split('=')[1] ?? '', 10);
  return Number.isFinite(n) && n > 0 ? n : undefined;
}

async function findGooglePhotoName(
  apiKey: string,
  place: { name: string; city: string; lat: number; lng: number; googlePlaceId: string | null },
): Promise<string | null> {
  if (
    place.googlePlaceId &&
    !place.googlePlaceId.startsWith('osm_') &&
    !place.googlePlaceId.startsWith('mock_place_')
  ) {
    const res = await fetch(`https://places.googleapis.com/v1/places/${place.googlePlaceId}`, {
      headers: {
        'X-Goog-Api-Key': apiKey,
        'X-Goog-FieldMask': 'photos',
      },
    });
    if (res.ok) {
      const data = (await res.json()) as { photos?: Array<{ name?: string }> };
      if (data.photos?.[0]?.name) return data.photos[0].name;
    }
  }

  const res = await fetch(PLACES_SEARCH_URL, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'X-Goog-Api-Key': apiKey,
      'X-Goog-FieldMask': 'places.id,places.photos',
    },
    body: JSON.stringify({
      textQuery: `${place.name} ${place.city}`,
      maxResultCount: 1,
      locationBias: {
        circle: {
          center: { latitude: place.lat, longitude: place.lng },
          radius: 500,
        },
      },
    }),
  });

  if (!res.ok) return null;
  const json = (await res.json()) as {
    places?: Array<{ photos?: Array<{ name?: string }> }>;
  };
  return json.places?.[0]?.photos?.[0]?.name ?? null;
}

async function resolvePublicPhotoUri(apiKey: string, photoName: string): Promise<string | null> {
  const url = `https://places.googleapis.com/v1/${photoName}/media?maxWidthPx=800&skipHttpRedirect=true`;
  const res = await fetch(url, {
    headers: { 'X-Goog-Api-Key': apiKey },
  });
  if (!res.ok) return null;
  const json = (await res.json()) as { photoUri?: string };
  return json.photoUri ?? null;
}

async function main() {
  const apiKey = (process.env.GOOGLE_PLACES_API_KEY ?? '').trim();
  if (!apiKey) {
    console.log(
      'ℹ️ GOOGLE_PLACES_API_KEY belum diatur di .env. Mode skip aktif — tidak ada error dan tidak ada perubahan ke database.',
    );
    return;
  }

  const limit = parseLimitArg(process.argv.slice(2));
  const placesWithoutPhotos = await prisma.place.findMany({
    where: { photos: { none: {} } },
    select: { id: true, name: true, city: true, lat: true, lng: true, googlePlaceId: true },
    orderBy: { createdAt: 'asc' },
    ...(limit ? { take: limit } : {}),
  });

  console.log(`Ditemukan ${placesWithoutPhotos.length} tempat tanpa foto. Memulai pengambilan foto...`);

  let added = 0;
  let skipped = 0;

  for (const place of placesWithoutPhotos) {
    try {
      const photoName = await findGooglePhotoName(apiKey, place);
      if (!photoName) {
        skipped++;
        continue;
      }

      const photoUri = await resolvePublicPhotoUri(apiKey, photoName);
      if (!photoUri) {
        skipped++;
        continue;
      }

      await prisma.placePhoto.create({
        data: { placeId: place.id, url: photoUri },
      });
      added++;
    } catch {
      skipped++;
    }
  }

  console.log(`Selesai: ${added} foto ditambahkan, ${skipped} dilewati (dari ${placesWithoutPhotos.length} tempat).`);
}

main()
  .catch((err) => {
    console.error('Gagal menjalankan fetch_place_photos:', err);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
