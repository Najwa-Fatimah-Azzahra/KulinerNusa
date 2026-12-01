import path from 'path';
import fs from 'fs';
import { Prisma } from '@prisma/client';
import { prisma } from '../../config/database';
import { learnFromPlaceAction } from '../users/tasteLearning';
import { CreateReviewInput, UpdateReviewInput } from './reviews.schemas';

async function recalculatePlaceRating(tx: Prisma.TransactionClient, placeId: string) {
  const agg = await tx.review.aggregate({
    where: { placeId, status: 'VISIBLE' },
    _avg: { rating: true },
    _count: { rating: true },
  });
  await tx.place.update({
    where: { id: placeId },
    data: {
      ratingAvg: agg._avg.rating ?? 0,
      ratingCount: agg._count.rating,
    },
  });
}

function removeReviewFilesFromDisk(photos: Array<{ url: string }>) {
  for (const p of photos) {
    const diskPath = path.join(process.cwd(), p.url);
    if (fs.existsSync(diskPath)) fs.unlinkSync(diskPath);
  }
}

export async function getPlaceReviews(placeId: string) {
  return prisma.review.findMany({
    where: { placeId, status: 'VISIBLE' },
    orderBy: { createdAt: 'desc' },
    include: {
      photos: { select: { id: true, url: true } },
      user: { select: { id: true, name: true } },
    },
  });
}

export async function createReview(input: CreateReviewInput) {
  const { placeId, userId, rating, comment, photoUrls } = input;
  const existing = await prisma.review.findUnique({ where: { userId_placeId: { userId, placeId } } });
  if (existing) {
    return { errorStatus: 409 as const, message: 'Kamu sudah mengulas tempat ini' };
  }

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
    await recalculatePlaceRating(tx, placeId);
    return created;
  });

  void learnFromPlaceAction(userId, placeId, { action: 'REVIEW', rating });
  return { data: review };
}

export async function updateReview(input: UpdateReviewInput) {
  const { reviewId, userId, rating: nextRating, comment: nextComment, newPhotoUrls } = input;
  const review = await prisma.review.findUnique({ where: { id: reviewId }, include: { photos: true } });

  if (!review) return { errorStatus: 404 as const, message: 'Ulasan tidak ditemukan' };
  if (review.userId !== userId) return { errorStatus: 403 as const, message: 'Bukan ulasanmu' };

  const rating = nextRating ?? review.rating;
  const comment = nextComment ?? review.comment;
  if (rating < 1 || rating > 5) {
    return { errorStatus: 400 as const, message: 'Rating harus 1–5' };
  }

  const updated = await prisma.$transaction(async (tx) => {
    if (newPhotoUrls.length > 0) {
      removeReviewFilesFromDisk(review.photos);
      await tx.reviewPhoto.deleteMany({ where: { reviewId: review.id } });
    }

    const edited = await tx.review.update({
      where: { id: review.id },
      data: {
        rating,
        comment,
        ...(newPhotoUrls.length > 0 ? { photos: { create: newPhotoUrls.map((url) => ({ url })) } } : {}),
      },
      include: { photos: true, user: { select: { id: true, name: true } } },
    });

    await recalculatePlaceRating(tx, review.placeId);
    return edited;
  });

  return { data: updated };
}

export async function deleteReview(reviewId: string, userId: string) {
  const review = await prisma.review.findUnique({ where: { id: reviewId }, include: { photos: true } });

  if (!review) return { errorStatus: 404 as const, message: 'Ulasan tidak ditemukan' };
  if (review.userId !== userId) return { errorStatus: 403 as const, message: 'Bukan ulasanmu' };

  await prisma.$transaction(async (tx) => {
    removeReviewFilesFromDisk(review.photos);
    await tx.reviewPhoto.deleteMany({ where: { reviewId: review.id } });
    await tx.review.delete({ where: { id: review.id } });
    await recalculatePlaceRating(tx, review.placeId);
  });

  return { deleted: true as const };
}

export async function reportReview(reviewId: string, userId: string, reason?: string) {
  const review = await prisma.review.findUnique({ where: { id: reviewId } });
  if (!review) return { errorStatus: 404 as const, message: 'Ulasan tidak ditemukan' };

  const report = await prisma.report.create({
    data: {
      targetType: 'REVIEW',
      targetId: review.id,
      reporterId: userId,
      reason: reason ?? 'Tidak pantas',
    },
  });

  return { data: report };
}
