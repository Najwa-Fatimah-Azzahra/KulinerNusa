import { Router, Request, Response, NextFunction } from 'express';
import multer from 'multer';
import path from 'path';
import fs from 'fs';
import crypto from 'crypto';
import { authenticate, optionalAuthenticate } from '../../middleware/authenticate';
import * as controller from './reviews.controller';

const router = Router();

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
  limits: { fileSize: 2 * 1024 * 1024 },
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

router.get('/places/:id/reviews', optionalAuthenticate, controller.getPlaceReviews);
router.post('/places/:id/reviews', authenticate, uploadPhotos, controller.createReview);
router.patch('/reviews/:id', authenticate, uploadPhotos, controller.updateReview);
router.delete('/reviews/:id', authenticate, controller.deleteReview);
router.post('/reviews/:id/report', authenticate, controller.reportReview);

export default router;
