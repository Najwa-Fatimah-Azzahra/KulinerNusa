import { Router, Request, Response } from 'express';
import { authenticate } from '../../middleware/authenticate';
import { prisma } from '../../config/database';
import { learnFromPlaceAction } from '../users/tasteLearning';

const router = Router();

// POST /events
router.post('/', authenticate, async (req: Request, res: Response) => {
  const userId = (req as any).user.id;
  const { placeId, action } = req.body;

  if (!placeId || !action) return res.status(400).json({ error: 'placeId dan action wajib diisi' });
  if (!['VIEW', 'ROUTE_OPENED', 'FAVORITE', 'REVIEW'].includes(action)) {
    return res.status(400).json({ error: 'action tidak valid' });
  }

  const place = await prisma.place.findUnique({ where: { id: placeId } });
  if (!place) return res.status(404).json({ error: 'Tempat tidak ditemukan' });

  const event = await prisma.userEvent.create({ data: { userId, placeId, action } });
  void learnFromPlaceAction(userId, placeId, { action: action as any });
  res.status(201).json(event);
});

// GET /events/history
router.get('/history', authenticate, async (req: Request, res: Response) => {
  const userId = (req as any).user.id;
  const events = await prisma.userEvent.findMany({
    where: { userId },
    include: { place: { select: { id: true, name: true, city: true, type: true } } },
    orderBy: { createdAt: 'desc' },
    take: 50,
  });
  res.json(events);
});

export default router;
