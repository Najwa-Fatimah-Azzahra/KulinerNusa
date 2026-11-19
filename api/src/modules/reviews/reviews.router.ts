import { Router, Request, Response, NextFunction } from 'express';
import multer from 'multer';
import path from 'path';
import fs from 'fs';
import crypto from 'crypto';
import { prisma } from '../../config/database';
import { authenticate, optionalAuthenticate } from '../../middleware/authenticate';
import { learnFromPlaceAction } from '../users/tasteLearning';

const router = Router();

// ── Multer setup ──────────────────────────────────────────────────────────────
const UPLOAD_DIR = path.join(process.cwd(), 'uploads', 'reviews');
if (!fs.existsSync(UPLOAD_DIR)) fs.mkdirSync(UPLOAD_DIR, { recursive: true });

const storage = multer.diskStorage({
  destination: (_req, _file, cb) => cb(null, UPLOAD_DIR),
  filename: (_req, file, cb) => {
    const ext = path.extname(file.originalname).toLowerCase();
    cb(null, `${crypto.randomUUID()}${ext}`);
  },
});

const upload = multer({
  storage,
  limits: { fileSize: 2 * 1024 * 1024 }, // 2 MB
  fileFilter: (req: any, file, cb) => {
    const allowed = ['image/jpeg', 'image/png', 'image/webp'];
    if (allowed.includes(file.mimetype)) {
      cb(null, true);
    } else {
      req.fileValidationError = 'Hanya jpeg/png/webp yang diizinkan';
      cb(null, false);
    }
  },
});

const uploadPhotos = (req: Request, res: Response, next: NextFunction) => {
  upload.array('photos', 3)(req, res, (err: any) => {
    if (err) {
      return res.status(400).json({
        success: false,
        error: { code: 'INVALID_FILE', message: err.message || 'File tidak valid' },
      });
    }
    if ((req as any).fileValidationError) {
      return res.status(400).json({
        success: false,
        error: { code: 'INVALID_FILE', message: (req as any).fileValidationError },
      });
    }
    next();
  });
};

// ── Helper: update ratingAvg & ratingCount ────────────────────────────────────
async function updatePlaceRating(placeId: string) {
  const agg = await prisma.review.aggregate({
    where: { placeId, status: 'VISIBLE' },
    _avg: { rating: true },
    _count: { rating: true },
  });
  await prisma.place.update({
    where: { id: placeId },
    data: {
      ratingAvg: agg._avg.rating ?? 0,
      ratingCount: agg._count.rating,
    },
  });
}

// ── GET /places/:id/reviews ───────────────────────────────────────────────────
router.get('/places/:id/reviews', optionalAuthenticate, async (req: Request, res: Response, next: NextFunction) => {
  try {
    const reviews = await prisma.review.findMany({
      where: { placeId: req.params.id, status: 'VISIBLE' },
      orderBy: { createdAt: 'desc' },
      include: {
        photos: { select: { id: true, url: true } },
        user: { select: { id: true, name: true } },
      },
    });
    res.json({ success: true, data: reviews });
  } catch (err) {
    next(err);
  }
});

// ── POST /places/:id/reviews ──────────────────────────────────────────────────
router.post(
  '/places/:id/reviews',
  authenticate,
  uploadPhotos,
  async (req: Request, res: Response, next: NextFunction) => {
    try {
      const userId = (req as any).user.id;
      const placeId = req.params.id;
      const rating = parseInt(req.body.rating, 10);
      const comment: string | undefined = req.body.comment;

      if (!rating || rating < 1 || rating > 5) {
        res.status(400).json({ success: false, error: { message: 'Rating harus 1–5' } });
        return;
      }

      // Check duplicate
      const existing = await prisma.review.findUnique({ where: { userId_placeId: { userId, placeId } } });
      if (existing) {
        res.status(409).json({ success: false, error: { message: 'Kamu sudah mengulas tempat ini' } });
        return;
      }

      const files = (req.files as Express.Multer.File[]) ?? [];
      const photoUrls = files.map((f) => `/uploads/reviews/${f.filename}`);

      const review = await prisma.$transaction(async (tx) => {
        const created = await tx.review.create({
          data: {
            placeId,
            userId,
            rating,
            comment,
            photos: { create: photoUrls.map((url) => ({ url })) },
          },
          include: { photos: true, user: { select: { id: true, name: true } } },
        });
        // update rating
        const agg = await tx.review.aggregate({
          where: { placeId, status: 'VISIBLE' },
          _avg: { rating: true },
          _count: { rating: true },
        });
        await tx.place.update({
          where: { id: placeId },
          data: { ratingAvg: agg._avg.rating ?? 0, ratingCount: agg._count.rating },
        });
        return created;
      });

      void learnFromPlaceAction(userId, placeId, { action: 'REVIEW', rating });

      res.status(201).json({ success: true, data: review });
    } catch (err) {
      next(err);
    }
  },
);

// ── PATCH /reviews/:id ────────────────────────────────────────────────────────
router.patch(
  '/reviews/:id',
  authenticate,
  uploadPhotos,
  async (req: Request, res: Response, next: NextFunction) => {
    try {
      const userId = (req as any).user.id;
      const review = await prisma.review.findUnique({ where: { id: req.params.id }, include: { photos: true } });

      if (!review) { res.status(404).json({ success: false, error: { message: 'Ulasan tidak ditemukan' } }); return; }
      if (review.userId !== userId) { res.status(403).json({ success: false, error: { message: 'Bukan ulasanmu' } }); return; }

      const rating = req.body.rating ? parseInt(req.body.rating, 10) : review.rating;
      const comment = req.body.comment ?? review.comment;

      if (rating < 1 || rating > 5) {
        res.status(400).json({ success: false, error: { message: 'Rating harus 1–5' } });
        return;
      }

      const files = (req.files as Express.Multer.File[]) ?? [];

      const updated = await prisma.$transaction(async (tx) => {
        // Delete old photos if new ones are provided
        if (files.length > 0) {
          // remove old files from disk
          for (const p of review.photos) {
            const diskPath = path.join(process.cwd(), p.url);
            if (fs.existsSync(diskPath)) fs.unlinkSync(diskPath);
          }
          await tx.reviewPhoto.deleteMany({ where: { reviewId: review.id } });
        }

        const photoUrls = files.map((f) => `/uploads/reviews/${f.filename}`);
        const edited = await tx.review.update({
          where: { id: review.id },
          data: {
            rating,
            comment,
            ...(files.length > 0 ? { photos: { create: photoUrls.map((url) => ({ url })) } } : {}),
          },
          include: { photos: true, user: { select: { id: true, name: true } } },
        });

        const agg = await tx.review.aggregate({
          where: { placeId: review.placeId, status: 'VISIBLE' },
          _avg: { rating: true },
          _count: { rating: true },
        });
        await tx.place.update({
          where: { id: review.placeId },
          data: { ratingAvg: agg._avg.rating ?? 0, ratingCount: agg._count.rating },
        });
        return edited;
      });

      res.json({ success: true, data: updated });
    } catch (err) {
      next(err);
    }
  },
);

// ── DELETE /reviews/:id ───────────────────────────────────────────────────────
router.delete('/reviews/:id', authenticate, async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = (req as any).user.id;
    const review = await prisma.review.findUnique({ where: { id: req.params.id }, include: { photos: true } });

    if (!review) { res.status(404).json({ success: false, error: { message: 'Ulasan tidak ditemukan' } }); return; }
    if (review.userId !== userId) { res.status(403).json({ success: false, error: { message: 'Bukan ulasanmu' } }); return; }

    await prisma.$transaction(async (tx) => {
      // delete photos from disk
      for (const p of review.photos) {
        const diskPath = path.join(process.cwd(), p.url);
        if (fs.existsSync(diskPath)) fs.unlinkSync(diskPath);
      }
      await tx.reviewPhoto.deleteMany({ where: { reviewId: review.id } });
      await tx.review.delete({ where: { id: review.id } });

      const agg = await tx.review.aggregate({
        where: { placeId: review.placeId, status: 'VISIBLE' },
        _avg: { rating: true },
        _count: { rating: true },
      });
      await tx.place.update({
        where: { id: review.placeId },
        data: { ratingAvg: agg._avg.rating ?? 0, ratingCount: agg._count.rating },
      });
    });

    res.json({ success: true, message: 'Ulasan dihapus' });
  } catch (err) {
    next(err);
  }
});

// ── POST /reviews/:id/report ──────────────────────────────────────────────────
router.post('/reviews/:id/report', authenticate, async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = (req as any).user.id;
    const review = await prisma.review.findUnique({ where: { id: req.params.id } });
    if (!review) { res.status(404).json({ success: false, error: { message: 'Ulasan tidak ditemukan' } }); return; }

    const report = await prisma.report.create({
      data: {
        targetType: 'REVIEW',
        targetId: review.id,
        reporterId: userId,
        reason: req.body.reason ?? 'Tidak pantas',
      },
    });

    res.status(201).json({ success: true, data: report });
  } catch (err) {
    next(err);
  }
});

export default router;
