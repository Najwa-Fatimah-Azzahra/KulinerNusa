import request from 'supertest';
import app from '../../../src/app';
import { prisma } from '../../../src/config/database';
import path from 'path';
import fs from 'fs';

// ── helpers ───────────────────────────────────────────────────────────────────
let userAToken = '';
let userBToken = '';
let userAId = '';
let placeId = '';
let reviewId = '';

const EMAIL_A = `review_a_${Date.now()}@test.com`;
const EMAIL_B = `review_b_${Date.now()}@test.com`;

beforeAll(async () => {
  // register & login user A
  await request(app).post('/api/v1/auth/register').send({ name: 'ReviewerA', email: EMAIL_A, password: 'Pass1234!' });
  const loginA = await request(app).post('/api/v1/auth/login').send({ email: EMAIL_A, password: 'Pass1234!' });
  userAToken = loginA.body.data?.accessToken ?? '';
  userAId = loginA.body.data?.user?.id ?? '';

  // register & login user B
  await request(app).post('/api/v1/auth/register').send({ name: 'ReviewerB', email: EMAIL_B, password: 'Pass1234!' });
  const loginB = await request(app).post('/api/v1/auth/login').send({ email: EMAIL_B, password: 'Pass1234!' });
  userBToken = loginB.body.data?.accessToken ?? '';

  // grab any seeded place
  const place = await prisma.place.findFirst();
  placeId = place?.id ?? '';
});

afterAll(async () => {
  // cleanup
  if (reviewId) {
    await prisma.reviewPhoto.deleteMany({ where: { reviewId } });
    await prisma.review.deleteMany({ where: { id: reviewId } });
  }
  await prisma.review.deleteMany({ where: { userId: userAId } });
  await prisma.user.deleteMany({ where: { email: { in: [EMAIL_A, EMAIL_B] } } });
  await prisma.$disconnect();
});

// ── tests ─────────────────────────────────────────────────────────────────────
describe('Reviews API', () => {
  test('GET /places/:id/reviews — empty list OK', async () => {
    const res = await request(app).get(`/api/v1/places/${placeId}/reviews`);
    expect(res.status).toBe(200);
    expect(res.body.success).toBe(true);
    expect(Array.isArray(res.body.data)).toBe(true);
  });

  test('POST /places/:id/reviews — create review OK', async () => {
    const res = await request(app)
      .post(`/api/v1/places/${placeId}/reviews`)
      .set('Authorization', `Bearer ${userAToken}`)
      .field('rating', '4')
      .field('comment', 'Enak banget!');
    expect(res.status).toBe(201);
    expect(res.body.success).toBe(true);
    reviewId = res.body.data?.id ?? '';
  });

  test('POST /places/:id/reviews — duplicate rejected (409)', async () => {
    const res = await request(app)
      .post(`/api/v1/places/${placeId}/reviews`)
      .set('Authorization', `Bearer ${userAToken}`)
      .field('rating', '3')
      .field('comment', 'Duplikat');
    expect(res.status).toBe(409);
  });

  test('POST /places/:id/reviews — invalid rating rejected (400)', async () => {
    const res = await request(app)
      .post(`/api/v1/places/${placeId}/reviews`)
      .set('Authorization', `Bearer ${userBToken}`)
      .field('rating', '10');
    expect(res.status).toBe(400);
  });

  test('POST — wrong file type rejected (500/400)', async () => {
    // create a fake txt file
    const tmpFile = path.join(process.cwd(), 'uploads', 'test_reject.txt');
    fs.writeFileSync(tmpFile, 'not an image');
    const res = await request(app)
      .post(`/api/v1/places/${placeId}/reviews`)
      .set('Authorization', `Bearer ${userBToken}`)
      .field('rating', '3')
      .attach('photos', tmpFile, { contentType: 'text/plain' });
    fs.unlinkSync(tmpFile);
    expect([400, 500]).toContain(res.status);
  });

  test('PATCH /reviews/:id — owner can edit', async () => {
    const res = await request(app)
      .patch(`/api/v1/reviews/${reviewId}`)
      .set('Authorization', `Bearer ${userAToken}`)
      .field('rating', '5')
      .field('comment', 'Diupdate');
    expect(res.status).toBe(200);
    expect(res.body.data.rating).toBe(5);
  });

  test('PATCH /reviews/:id — non-owner gets 403', async () => {
    const res = await request(app)
      .patch(`/api/v1/reviews/${reviewId}`)
      .set('Authorization', `Bearer ${userBToken}`)
      .field('rating', '1');
    expect(res.status).toBe(403);
  });

  test('DELETE /reviews/:id — non-owner gets 403', async () => {
    const res = await request(app)
      .delete(`/api/v1/reviews/${reviewId}`)
      .set('Authorization', `Bearer ${userBToken}`);
    expect(res.status).toBe(403);
  });

  test('DELETE /reviews/:id — owner can delete', async () => {
    const res = await request(app)
      .delete(`/api/v1/reviews/${reviewId}`)
      .set('Authorization', `Bearer ${userAToken}`);
    expect(res.status).toBe(200);
    reviewId = ''; // already deleted
  });
});
