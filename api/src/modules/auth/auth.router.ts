import { Router } from 'express';
import { Role } from '@prisma/client';
import { authenticate, requireRole } from '../../middleware/authenticate';
import * as controller from './auth.controller';

const router = Router();

/**
 * @openapi
 * /api/v1/auth/register:
 *   post:
 *     tags: [Auth]
 *     summary: Registrasi pengguna baru
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [name, email, password]
 *             properties:
 *               name: { type: string, example: Najwa }
 *               email: { type: string, example: najwa@contoh.com }
 *               password: { type: string, example: rahasia123 }
 *     responses:
 *       201: { description: Registrasi berhasil }
 *       400: { description: Validasi gagal }
 *       409: { description: Email sudah terdaftar }
 */
router.post('/register', controller.register);

/**
 * @openapi
 * /api/v1/auth/login:
 *   post:
 *     tags: [Auth]
 *     summary: Login dan mendapatkan access token + refresh token
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [email, password]
 *             properties:
 *               email: { type: string }
 *               password: { type: string }
 *     responses:
 *       200: { description: Login berhasil }
 *       401: { description: Email atau password salah }
 */
router.post('/login', controller.login);

/**
 * @openapi
 * /api/v1/auth/refresh:
 *   post:
 *     tags: [Auth]
 *     summary: Menukar refresh token dengan pasangan token baru
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [refreshToken]
 *             properties:
 *               refreshToken: { type: string }
 *     responses:
 *       200: { description: Token diperbarui }
 *       401: { description: Refresh token tidak valid }
 */
router.post('/refresh', controller.refresh);

/**
 * @openapi
 * /api/v1/auth/logout:
 *   post:
 *     tags: [Auth]
 *     summary: Mencabut refresh token
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [refreshToken]
 *             properties:
 *               refreshToken: { type: string }
 *     responses:
 *       200: { description: Logout berhasil }
 */
router.post('/logout', controller.logout);

/**
 * @openapi
 * /api/v1/auth/me:
 *   get:
 *     tags: [Auth]
 *     summary: Profil pengguna yang sedang login
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200: { description: Data pengguna }
 *       401: { description: Token tidak ada atau tidak valid }
 */
router.get('/me', authenticate, controller.me);

/**
 * @openapi
 * /api/v1/auth/admin-check:
 *   get:
 *     tags: [Auth]
 *     summary: Endpoint uji role (hanya ADMIN). Boleh dihapus setelah fitur admin selesai.
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200: { description: Anda admin }
 *       403: { description: Bukan admin }
 */
router.get('/admin-check', authenticate, requireRole(Role.ADMIN), (req, res) => {
  res.json({ success: true, data: { userId: req.user!.id, role: req.user!.role }, message: 'Anda adalah ADMIN' });
});

export default router;
