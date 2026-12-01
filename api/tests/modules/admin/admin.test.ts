import request from 'supertest';
import app from '../../../src/app';
import { prisma } from '../../../src/config/database';

let adminToken = '';
let userToken = '';
let testPlaceId = '';

const ADMIN_EMAIL = `admin_${Date.now()}@test.com`;
const USER_EMAIL = `user_${Date.now()}@test.com`;

beforeAll(async () => {
  // Buat user biasa
  await request(app).post('/api/v1/auth/register').send({
    name: 'Normal User',
    email: USER_EMAIL,
    password: 'Pass1234!',
  });
  const userLogin = await request(app).post('/api/v1/auth/login').send({
    email: USER_EMAIL,
    password: 'Pass1234!',
  });
  userToken = userLogin.body.data.accessToken;

  // Buat admin user
  await request(app).post('/api/v1/auth/register').send({
    name: 'Admin User',
    email: ADMIN_EMAIL,
    password: 'Pass1234!',
  });
  // Update role jadi ADMIN langsung di database
  await prisma.user.update({
    where: { email: ADMIN_EMAIL },
    data: { role: 'ADMIN' },
  });
  const adminLogin = await request(app).post('/api/v1/auth/login').send({
    email: ADMIN_EMAIL,
    password: 'Pass1234!',
  });
  adminToken = adminLogin.body.data.accessToken;

  // Buat tempat PENDING untuk ditest
  const place = await prisma.place.create({
    data: {
      name: 'Warung Uji Admin',
      city: 'Surabaya',
      address: 'Jl. Uji Admin No. 1',
      lat: -7.25,
      lng: 112.75,
      priceMin: 10000,
      priceMax: 20000,
      type: 'makanan_berat',
      status: 'PENDING',
      taggedByAdmin: false,
    },
  });
  testPlaceId = place.id;
});

afterAll(async () => {
  if (testPlaceId) {
    await prisma.place.deleteMany({ where: { id: testPlaceId } });
  }
  await prisma.user.deleteMany({ where: { email: { in: [ADMIN_EMAIL, USER_EMAIL] } } });
  await prisma.$disconnect();
});

describe('Admin Dashboard API', () => {
  test('User biasa mengakses /admin/stats -> ditolak 403 FORBIDDEN', async () => {
    const res = await request(app)
      .get('/api/v1/admin/stats')
      .set('Authorization', `Bearer ${userToken}`);
    expect(res.status).toBe(403);
    expect(res.body.success).toBe(false);
  });

  test('Admin mengakses /admin/stats -> berhasil 200 dengan data statistik', async () => {
    const res = await request(app)
      .get('/api/v1/admin/stats')
      .set('Authorization', `Bearer ${adminToken}`);
    expect(res.status).toBe(200);
    expect(res.body.success).toBe(true);
    expect(res.body.data).toHaveProperty('totalUsers');
    expect(res.body.data).toHaveProperty('totalPlaces');
    expect(res.body.data).toHaveProperty('pendingPlaces');
  });

  test('Admin mengakses /admin/places/pending -> berhasil mengambil daftar', async () => {
    const res = await request(app)
      .get('/api/v1/admin/places/pending')
      .set('Authorization', `Bearer ${adminToken}`);
    expect(res.status).toBe(200);
    expect(Array.isArray(res.body.data)).toBe(true);
    const found = res.body.data.some((p: any) => p.id === testPlaceId);
    expect(found).toBe(true);
  });

  test('Admin PATCH /admin/places/:id/tags -> melengkapi tag tempat', async () => {
    const res = await request(app)
      .patch(`/api/v1/admin/places/${testPlaceId}/tags`)
      .set('Authorization', `Bearer ${adminToken}`)
      .send({
        kuah: true,
        pedas: 2,
        gurih: 3,
        manis: 1,
        signatureMenu: ['Soto Uji'],
        cuisine: ['soto'],
      });
    expect(res.status).toBe(200);
    expect(res.body.data.taggedByAdmin).toBe(true);
    expect(res.body.data.kuah).toBe(true);
  });

  test('Admin PATCH /admin/places/:id/verify -> mengubah status jadi VERIFIED', async () => {
    const res = await request(app)
      .patch(`/api/v1/admin/places/${testPlaceId}/verify`)
      .set('Authorization', `Bearer ${adminToken}`);
    expect(res.status).toBe(200);
    expect(res.body.data.status).toBe('VERIFIED');
  });

  test('Admin PUT /admin/config -> tolak jika total bobot bukan ~1.0 (400)', async () => {
    const res = await request(app)
      .put('/api/v1/admin/config')
      .set('Authorization', `Bearer ${adminToken}`)
      .send({
        weights: {
          taste: 0.5,
          weather: 0.5,
          time: 0.5,
          distance: 0.5,
          budget: 0.5, // total 2.5
        },
      });
    expect(res.status).toBe(400);
  });

  test('Admin PUT /admin/config -> simpan sukses jika total bobot = 1.0', async () => {
    const res = await request(app)
      .put('/api/v1/admin/config')
      .set('Authorization', `Bearer ${adminToken}`)
      .send({
        weights: {
          taste: 0.35,
          weather: 0.20,
          time: 0.15,
          distance: 0.15,
          budget: 0.15, // total 1.0
        },
      });
    expect(res.status).toBe(200);
    expect(res.body.success).toBe(true);
  });

  test('Admin GET /admin/config -> berhasil membaca config', async () => {
    const res = await request(app)
      .get('/api/v1/admin/config')
      .set('Authorization', `Bearer ${adminToken}`);
    expect(res.status).toBe(200);
    expect(res.body.data).toHaveProperty('weights');
  });

  test('Admin GET /admin/users -> berhasil membaca daftar pengguna', async () => {
    const res = await request(app)
      .get('/api/v1/admin/users')
      .set('Authorization', `Bearer ${adminToken}`);
    expect(res.status).toBe(200);
    expect(res.body.success).toBe(true);
    expect(Array.isArray(res.body.data)).toBe(true);
  });

  test('Admin PATCH /admin/users/:id/role -> mengubah USER jadi ADMIN', async () => {
    const normalUser = await prisma.user.findUnique({ where: { email: USER_EMAIL } });
    const res = await request(app)
      .patch(`/api/v1/admin/users/${normalUser!.id}/role`)
      .set('Authorization', `Bearer ${adminToken}`)
      .send({ role: 'ADMIN' });
    expect(res.status).toBe(200);
    expect(res.body.data.role).toBe('ADMIN');
  });
});
