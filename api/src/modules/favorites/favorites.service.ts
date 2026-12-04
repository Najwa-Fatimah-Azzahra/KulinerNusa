import { prisma } from '../../config/database';
import { learnFromPlaceAction } from '../users/tasteLearning';

export async function listFavorites(userId: string) {
  const favorites = await prisma.favorite.findMany({
    where: { userId },
    include: { place: { include: { photos: { take: 3 } } } },
    orderBy: { createdAt: 'desc' },
  });
  return favorites.map((f: { place: unknown }) => f.place);
}

export async function addFavorite(userId: string, placeId: string) {
  const place = await prisma.place.findUnique({ where: { id: placeId } });
  if (!place) return { notFound: true as const };

  await prisma.favorite.upsert({
    where: { userId_placeId: { userId, placeId } },
    create: { userId, placeId },
    update: {},
  });

  await prisma.userEvent.create({ data: { userId, placeId, action: 'FAVORITE' } });
  void learnFromPlaceAction(userId, placeId, { action: 'FAVORITE' });
  return { favorited: true as const };
}

export async function removeFavorite(userId: string, placeId: string) {
  await prisma.favorite.deleteMany({ where: { userId, placeId } });
  void learnFromPlaceAction(userId, placeId, { action: 'UNFAVORITE' });
  return { favorited: false as const };
}
