import { prisma } from '../../config/database';
import { learnFromPlaceAction } from '../users/tasteLearning';
import { ValidEventAction } from './events.schemas';

export async function recordEvent(userId: string, placeId: string, action: ValidEventAction) {
  const place = await prisma.place.findUnique({ where: { id: placeId } });
  if (!place) return { notFound: true as const };

  const event = await prisma.userEvent.create({ data: { userId, placeId, action } });
  void learnFromPlaceAction(userId, placeId, { action: action as any });
  return { event };
}

export async function getHistory(userId: string) {
  return prisma.userEvent.findMany({
    where: { userId },
    include: { place: { select: { id: true, name: true, city: true, type: true } } },
    orderBy: { createdAt: 'desc' },
    take: 50,
  });
}
