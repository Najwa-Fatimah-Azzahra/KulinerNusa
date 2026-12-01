import request from 'supertest';
import app from '../../../src/app';
import { prisma } from '../../../src/config/database';
import { suggestTags, commitImport } from '../../../src/modules/admin/placesImport.service';

let adminToken = '';
let testAdminId = '';
const ADMIN_EMAIL = `admin_import_${Date.now()}@test.com`;

beforeAll(async () => {
  await request(app).post('/api/v1/auth/register').send({
    name: 'Admin Import Tester',
    email: ADMIN_EMAIL,
    password: 'Pass1234!',
  });
  const admin = await prisma.user.update({
    where: { email: ADMIN_EMAIL },
    data: { role: 'ADMIN' },
  });
  testAdminId = admin.id;

  const adminLogin = await request(app).post('/api/v1/auth/login').send({
    email: ADMIN_EMAIL,
    password: 'Pass1234!',
  });
  adminToken = adminLogin.body.data.accessToken;
});

afterAll(async () => {
  await prisma.place.deleteMany({ where: { source: 'GOOGLE_PLACES' } });
  await prisma.user.deleteMany({ where: { email: ADMIN_EMAIL } });
  await prisma.$disconnect();
});

describe('Fitur 13 - Import Places API Service & Endpoints', () => {
  test('suggestTags menghasilkan tag rasa & karakteristik yang tepat dari kata kunci', () => {
    const tags1 = suggestTags(['rawon', 'pedas', 'hangat'], ['indonesian_restaurant']);
    expect(tags1).toContain('pedas');
    expect(tags1).toContain('gurih');
    expect(tags1).toContain('kuah');
    expect(tags1).toContain('hangat');
    expect(tags1).toContain('berat');

    const tags2 = suggestTags(['es', 'krim', 'manis'], ['ice_cream_shop', 'dessert_shop']);
    expect(tags2).toContain('manis');
    expect(tags2).toContain('dingin');
  });

  test('POST /admin/import/places-api (preview) tanpa GOOGLE_PLACES_API_KEY mengembalikan 503', async () => {
    const res = await request(app)
      .post('/api/v1/admin/import/places-api')
      .set('Authorization', `Bearer ${adminToken}`)
      .send({
        city: 'Surabaya',
        keywords: ['rawon'],
        mode: 'preview',
      });

    // Karena GOOGLE_PLACES_API_KEY kosong di .env
    expect(res.status).toBe(503);
    expect(res.body.success).toBe(false);
    expect(res.body.error.message).toContain('GOOGLE_PLACES_API_KEY');
  });

  test('commitImport menyimpan tempat ke DB dengan status PENDING dan source GOOGLE_PLACES', async () => {
    const fakePlaceId = `g_place_${Date.now()}`;
    const result = await commitImport(testAdminId, 'Surabaya', ['rawon'], [
      {
        googlePlaceId: fakePlaceId,
        name: 'Rawon Uji Google',
        address: 'Jl. Uji No. 99, Surabaya',
        lat: -7.26,
        lng: 112.74,
        types: ['restaurant'],
        priceLevel: 'PRICE_LEVEL_INEXPENSIVE',
        googleRating: 4.5,
        isDuplicate: false,
        suggestedTags: ['kuah', 'gurih', 'berat'],
      },
    ]);

    expect(result.imported).toBe(1);
    expect(result.skipped).toBe(0);
    expect(result.ids.length).toBe(1);

    // Verifikasi data di DB
    const saved = await prisma.place.findUnique({ where: { googlePlaceId: fakePlaceId } });
    expect(saved).not.toBeNull();
    expect(saved?.source).toBe('GOOGLE_PLACES');
    expect(saved?.status).toBe('PENDING');
    expect(saved?.taggedByAdmin).toBe(false);
    expect(saved?.kuah).toBe(true);
    expect(saved?.priceMin).toBe(5000);
  });

  test('commitImport mencegah duplikat saat mengimpor googlePlaceId yang sama', async () => {
    // Ambil googlePlaceId yang sudah ada
    const existing = await prisma.place.findFirst({ where: { source: 'GOOGLE_PLACES' } });
    expect(existing).not.toBeNull();

    const result = await commitImport(testAdminId, 'Surabaya', ['rawon'], [
      {
        googlePlaceId: existing!.googlePlaceId!,
        name: existing!.name,
        address: existing!.address,
        lat: existing!.lat,
        lng: existing!.lng,
        types: ['restaurant'],
        priceLevel: null,
        googleRating: null,
        isDuplicate: true,
        suggestedTags: [],
      },
    ]);

    expect(result.imported).toBe(0);
    expect(result.skipped).toBe(1);
  });

  test('POST /admin/import/places-api (mode commit) memproses tempat dan skip duplikat', async () => {
    const newPlaceId = `g_place_commit_${Date.now()}`;
    const res = await request(app)
      .post('/api/v1/admin/import/places-api')
      .set('Authorization', `Bearer ${adminToken}`)
      .send({
        city: 'Gresik',
        keywords: ['nasi krawu'],
        mode: 'commit',
        selectedItems: [
          {
            googlePlaceId: newPlaceId,
            name: 'Nasi Krawu Google Uji',
            address: 'Jl. Krawu No. 1, Gresik',
            lat: -7.16,
            lng: 112.65,
            types: ['restaurant'],
            priceLevel: 'PRICE_LEVEL_MODERATE',
            googleRating: 4.6,
            isDuplicate: false,
            suggestedTags: ['berat', 'gurih'],
          },
        ],
      });

    expect(res.status).toBe(200);
    expect(res.body.success).toBe(true);
    expect(res.body.data.imported).toBe(1);
    expect(res.body.data.skipped).toBe(0);
  });

  test('GET /admin/import/queue mengembalikan antrean tempat GOOGLE_PLACES dengan status PENDING', async () => {
    const res = await request(app)
      .get('/api/v1/admin/import/queue')
      .set('Authorization', `Bearer ${adminToken}`);

    expect(res.status).toBe(200);
    expect(res.body.success).toBe(true);
    expect(Array.isArray(res.body.data)).toBe(true);
    expect(res.body.data.length).toBeGreaterThanOrEqual(1);
    expect(res.body.data[0].googlePlaceId).toBeTruthy();
  });
});
