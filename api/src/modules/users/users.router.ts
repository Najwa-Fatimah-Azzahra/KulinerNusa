import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate';
import * as controller from './users.controller';

const router = Router();

// Semua endpoint users memerlukan login
router.use(authenticate);

/**
 * @openapi
 * /users/me:
 *   get:
 *     tags: [Users]
 *     summary: Profil lengkap pengguna (preferensi + taste profile)
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200: { description: Data profil pengguna }
 *       401: { description: Belum login }
 */
router.get('/me', controller.getMe);
router.get('/me/taste-profile', controller.getTasteProfile);

/**
 * @openapi
 * /users/me:
 *   patch:
 *     tags: [Users]
 *     summary: Perbarui nama / foto / notifikasi
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               name:                 { type: string, example: Najwa Azzahra }
 *               notificationsEnabled: { type: boolean }
 *               photoUrl:             { type: string, nullable: true }
 *     responses:
 *       200: { description: Profil diperbarui }
 *       400: { description: Validasi gagal }
 */
router.patch('/me', controller.patchProfile);

/**
 * @openapi
 * /users/me/preferences:
 *   put:
 *     tags: [Users]
 *     summary: Simpan preferensi onboarding dan bentuk taste profile awal
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [spiceLevel, halalOnly, budgetMin, budgetMax, cuisines]
 *             properties:
 *               spiceLevel: { type: integer, minimum: 0, maximum: 3, example: 2 }
 *               halalOnly:  { type: boolean, example: true }
 *               budgetMin:  { type: integer, example: 10000 }
 *               budgetMax:  { type: integer, example: 50000 }
 *               cuisines:
 *                 type: array
 *                 items: { type: string }
 *                 example: ["rawon", "soto", "jawa_timur"]
 *     responses:
 *       200: { description: Preferensi disimpan + taste profile terbentuk }
 *       400: { description: Validasi gagal (pedas 0-3, budgetMin <= budgetMax) }
 */
router.put('/me/preferences', controller.savePreferences);

/**
 * @openapi
 * /users/me/taste-profile/reset:
 *   post:
 *     tags: [Users]
 *     summary: Reset profil selera ke kondisi awal (semua bobot dihapus)
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200: { description: Profil selera direset }
 */
router.post('/me/taste-profile/reset', controller.resetTasteProfile);

/**
 * @openapi
 * /users/me:
 *   delete:
 *     tags: [Users]
 *     summary: Hapus akun pengguna beserta seluruh datanya
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200: { description: Akun berhasil dihapus }
 */
router.delete('/me', controller.deleteAccount);

export default router;

