import { Router, Request, Response } from 'express';
import { authenticate } from '../../middleware/authenticate';
import { prisma } from '../../config/database';
import { learnFromPlaceAction } from '../users/tasteLearning';

const router = Router();

// GET /favorites
router.get('/', authenticate, async (req: Request, res: Response) => {
  const userId = (req as any).user.id;
  const favorites = await prisma.favorite.findMany({
    where: { userId },
    include: { place: true },
    orderBy: { createdAt: 'desc' },
  });
  res.json(favorites.map((f: { place: unknown }) => f.place));
});

// PUT /favorites/:placeId — tambah favorit
router.put('/:placeId', authenticate, async (req: Request, res: Response) => {
  const userId = (req as any).user.id;
  const { placeId } = req.params;

  const place = await prisma.place.findUnique({ where: { id: placeId } });
  if (!place) return res.status(404).json({ error: 'Tempat tidak ditemukan' });

  await prisma.favorite.upsert({
    where: { userId_placeId: { userId, placeId } },
    create: { userId, placeId },
    update: {},
  });

  await prisma.userEvent.create({ data: { userId, placeId, action: 'FAVORITE' } });
  void learnFromPlaceAction(userId, placeId, { action: 'FAVORITE' });
  res.json({ favorited: true });
});

// DELETE /favorites/:placeId — hapus favorit
router.delete('/:placeId', authenticate, async (req: Request, res: Response) => {
  const userId = (req as any).user.id;
  const { placeId } = req.params;
  await prisma.favorite.deleteMany({ where: { userId, placeId } });
  void learnFromPlaceAction(userId, placeId, { action: 'UNFAVORITE' });
  res.json({ favorited: false });
});

export default router;
