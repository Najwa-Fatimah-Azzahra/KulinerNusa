import { Request, Response, NextFunction } from 'express';
import * as reviewsService from './reviews.service';

export async function getPlaceReviews(req: Request, res: Response, next: NextFunction) {
  try {
    const reviews = await reviewsService.getPlaceReviews(req.params.id);
    res.json({ success: true, data: reviews });
  } catch (err) {
    next(err);
  }
}

export async function createReview(req: Request, res: Response, next: NextFunction) {
  try {
    const userId = (req as any).user.id;
    const placeId = req.params.id;
    const rating = parseInt(req.body.rating, 10);
    const comment: string | undefined = req.body.comment;

    if (!rating || rating < 1 || rating > 5) {
      res.status(400).json({ success: false, error: { message: 'Rating harus 1–5' } });
      return;
    }

    const files = (req.files as Express.Multer.File[]) ?? [];
    const photoUrls = files.map((f) => `/uploads/reviews/${f.filename}`);

    const result = await reviewsService.createReview({ placeId, userId, rating, comment, photoUrls });
    if ('errorStatus' in result) {
      res.status(result.errorStatus as number).json({ success: false, error: { message: result.message } });
      return;
    }

    res.status(201).json({ success: true, data: result.data });
  } catch (err) {
    next(err);
  }
}

export async function updateReview(req: Request, res: Response, next: NextFunction) {
  try {
    const userId = (req as any).user.id;
    const rating = req.body.rating ? parseInt(req.body.rating, 10) : undefined;
    const files = (req.files as Express.Multer.File[]) ?? [];
    const newPhotoUrls = files.map((f) => `/uploads/reviews/${f.filename}`);

    const result = await reviewsService.updateReview({
      reviewId: req.params.id,
      userId,
      rating,
      comment: req.body.comment,
      newPhotoUrls,
    });
    if ('errorStatus' in result) {
      res.status(result.errorStatus as number).json({ success: false, error: { message: result.message } });
      return;
    }

    res.json({ success: true, data: result.data });
  } catch (err) {
    next(err);
  }
}

export async function deleteReview(req: Request, res: Response, next: NextFunction) {
  try {
    const userId = (req as any).user.id;
    const result = await reviewsService.deleteReview(req.params.id, userId);
    if ('errorStatus' in result) {
      res.status(result.errorStatus as number).json({ success: false, error: { message: result.message } });
      return;
    }

    res.json({ success: true, message: 'Ulasan dihapus' });
  } catch (err) {
    next(err);
  }
}

export async function reportReview(req: Request, res: Response, next: NextFunction) {
  try {
    const userId = (req as any).user.id;
    const result = await reviewsService.reportReview(req.params.id, userId, req.body.reason);
    if ('errorStatus' in result) {
      res.status(result.errorStatus as number).json({ success: false, error: { message: result.message } });
      return;
    }

    res.status(201).json({ success: true, data: result.data });
  } catch (err) {
    next(err);
  }
}
