import { Router } from 'express';
import { Role } from '@prisma/client';
import { authenticate, requireRole } from '../../middleware/authenticate';
import { prisma } from '../../config/database';
import * as controller from './places.controller';

const router = Router();

/**
 * @openapi
 * /places:
 *   get:
 *     tags: [Places]
 *     summary: Cari dan filter daftar tempat kuliner
 *     parameters:
 *       - in: query
 *         name: q
 *         schema: { type: string }
 *         description: Kata kunci pencarian (nama, alamat, masakan)
 *       - in: query
 *         name: city
 *         schema: { type: string, example: Surabaya }
 *       - in: query
 *         name: type
 *         schema: { type: string, enum: [makanan_berat, camilan, minuman] }
 *       - in: query
 *         name: cuisine
 *         schema: { type: string, example: rawon }
 *       - in: query
 *         name: halal
 *         schema: { type: boolean }
 *       - in: query
 *         name: priceMin
 *         schema: { type: integer, example: 10000 }
 *       - in: query
 *         name: priceMax
 *         schema: { type: integer, example: 40000 }
 *       - in: query
 *         name: openNow
 *         schema: { type: boolean }
 *         description: Hanya tempat yang buka saat ini (WIB)
 *       - in: query
 *         name: lat
 *         schema: { type: number, example: -7.2575 }
 *       - in: query
 *         name: lng
 *         schema: { type: number, example: 112.7521 }
 *       - in: query
 *         name: radiusKm
 *         schema: { type: number, example: 5 }
 *         description: Radius jarak dari titik lat/lng (default 10 km)
 *       - in: query
 *         name: sort
 *         schema: { type: string, enum: [rating_desc, price_asc, price_desc, distance_asc, newest] }
 *       - in: query
 *         name: page
 *         schema: { type: integer, default: 1 }
 *       - in: query
 *         name: limit
 *         schema: { type: integer, default: 20 }
 *     responses:
 *       200: { description: Daftar tempat kuliner }
 */
router.get('/', controller.listPlaces);

/**
 * @openapi
 * /places/import/csv:
 *   post:
 *     tags: [Places]
 *     summary: Import data tempat kuliner dari file CSV (khusus ADMIN)
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200: { description: Hasil import CSV }
 *       403: { description: Hanya admin }
 */
router.post(
  '/import/csv',
  authenticate,
  requireRole(Role.ADMIN),
  controller.triggerCsvImport,
);

/**
 * @openapi
 * /places/{id}:
 *   get:
 *     tags: [Places]
 *     summary: Ambil detail lengkap tempat kuliner berdasarkan ID
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: string }
 *     responses:
 *       200: { description: Detail tempat kuliner }
 *       404: { description: Tidak ditemukan }
 */
router.get('/:id', controller.getPlace);

/**
 * @openapi
 * /places:
 *   post:
 *     tags: [Places]
 *     summary: Tambah tempat kuliner baru (USER = PENDING, ADMIN = VERIFIED)
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [name, address, city, lat, lng, type, cuisine]
 *             properties:
 *               name: { type: string, example: Soto Lamongan Cak Har }
 *               address: { type: string, example: Jl. Ir. H. Soekarno, Surabaya }
 *               city: { type: string, example: Surabaya }
 *               lat: { type: number, example: -7.2912 }
 *               lng: { type: number, example: 112.7845 }
 *               type: { type: string, enum: [makanan_berat, camilan, minuman] }
 *               cuisine: { type: array, items: { type: string }, example: [soto, jawa_timur] }
 *               priceMin: { type: integer, example: 15000 }
 *               priceMax: { type: integer, example: 35000 }
 *               halal: { type: boolean, example: true }
 *     responses:
 *       201: { description: Berhasil ditambahkan }
 *       401: { description: Belum login }
 */
router.post('/', authenticate, controller.createPlace);

/**
 * @openapi
 * /places/{id}:
 *   patch:
 *     tags: [Places]
 *     summary: Perbarui data tempat kuliner (khusus ADMIN)
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: string }
 *     responses:
 *       200: { description: Berhasil diperbarui }
 *       403: { description: Hanya admin }
 */
router.patch(
  '/:id',
  authenticate,
  requireRole(Role.ADMIN),
  controller.updatePlace,
);

/**
 * @openapi
 * /places/{id}:
 *   delete:
 *     tags: [Places]
 *     summary: Hapus tempat kuliner (khusus ADMIN)
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema: { type: string }
 *     responses:
 *       200: { description: Berhasil dihapus }
 *       403: { description: Hanya admin }
 */
router.delete(
  '/:id',
  authenticate,
  requireRole(Role.ADMIN),
  controller.deletePlace,
);

// POST /places/:id/report
router.post('/:id/report', authenticate, async (req, res) => {
  const userId = (req as any).user.id;
  const { id: placeId } = req.params;
  const { reason } = req.body;

  if (!reason) return res.status(400).json({ error: 'Alasan laporan wajib diisi' });

  const place = await prisma.place.findUnique({ where: { id: placeId } });
  if (!place) return res.status(404).json({ error: 'Tempat tidak ditemukan' });

  const report = await prisma.report.create({
    data: { targetType: 'PLACE', targetId: placeId, reason, reporterId: userId },
  });
  res.status(201).json(report);
});

export default router;
