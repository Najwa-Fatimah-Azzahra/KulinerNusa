import { prisma } from '../../config/database';
import { DEFAULT_WEIGHTS, UpdatePlaceTagsInput } from './admin.schemas';

export async function listUsers(q: string) {
  return prisma.user.findMany({
    where: q
      ? {
          OR: [
            { name: { contains: q, mode: 'insensitive' } },
            { email: { contains: q, mode: 'insensitive' } },
          ],
        }
      : undefined,
    select: { id: true, name: true, email: true, role: true, photoUrl: true, createdAt: true },
    orderBy: { createdAt: 'desc' },
    take: 100,
  });
}

export async function updateUserRole(targetId: string, currentAdminId: string, role: 'USER' | 'ADMIN') {
  const targetUser = await prisma.user.findUnique({ where: { id: targetId } });
  if (!targetUser) return { errorStatus: 404 as const, message: 'Pengguna tidak ditemukan' };
  if (targetUser.id === currentAdminId && role === 'USER') {
    return { errorStatus: 400 as const, message: 'Tidak dapat mencabut role admin milik sendiri' };
  }

  const updated = await prisma.user.update({
    where: { id: targetId },
    data: { role },
    select: { id: true, name: true, email: true, role: true },
  });
  return { data: updated };
}

export async function deleteUser(targetId: string, currentAdminId: string) {
  const targetUser = await prisma.user.findUnique({ where: { id: targetId } });
  if (!targetUser) return { errorStatus: 404 as const, message: 'Pengguna tidak ditemukan' };
  if (targetUser.id === currentAdminId) {
    return { errorStatus: 400 as const, message: 'Tidak dapat menghapus akun sendiri' };
  }

  await prisma.user.delete({ where: { id: targetId } });
  return { data: { id: targetId } };
}

export async function getStats() {
  const [
    totalUsers,
    totalPlaces,
    verifiedPlaces,
    pendingPlaces,
    rejectedPlaces,
    totalReviews,
    openReports,
    taggedPlaces,
    untaggedPlaces,
  ] = await Promise.all([
    prisma.user.count(),
    prisma.place.count(),
    prisma.place.count({ where: { status: 'VERIFIED' } }),
    prisma.place.count({ where: { status: 'PENDING' } }),
    prisma.place.count({ where: { status: 'REJECTED' } }),
    prisma.review.count(),
    prisma.report.count({ where: { status: 'OPEN' } }),
    prisma.place.count({ where: { taggedByAdmin: true } }),
    prisma.place.count({ where: { taggedByAdmin: false } }),
  ]);

  return {
    totalUsers,
    totalPlaces,
    verifiedPlaces,
    pendingPlaces,
    rejectedPlaces,
    totalReviews,
    openReports,
    taggedPlaces,
    untaggedPlaces,
  };
}

export async function getPendingPlaces() {
  return prisma.place.findMany({
    where: { status: 'PENDING' },
    include: { photos: { select: { url: true } } },
    orderBy: { createdAt: 'desc' },
    take: 100,
  });
}

export async function setPlaceStatus(placeId: string, status: 'VERIFIED' | 'REJECTED') {
  return prisma.place.update({ where: { id: placeId }, data: { status } });
}

export async function getUntaggedPlaces() {
  return prisma.place.findMany({
    where: { taggedByAdmin: false },
    include: { photos: { select: { url: true } } },
    orderBy: [{ id: 'asc' }, { createdAt: 'desc' }],
    take: 50,
  });
}

export async function updatePlaceTags(placeId: string, input: UpdatePlaceTagsInput, adminId?: string) {
  const {
    pedas,
    manis,
    gurih,
    kuah,
    hangat,
    dingin,
    berat,
    ringan,
    type,
    mealSarapan,
    mealSiang,
    mealMalam,
    mealCamilan,
    bestTime,
    priceMin,
    priceMax,
    signatureMenu,
    cuisine,
    photos,
  } = input;

  const updated = await prisma.place.update({
    where: { id: placeId },
    data: {
      ...(pedas !== undefined ? { pedas: Number(pedas) } : {}),
      ...(manis !== undefined ? { manis: Number(manis) } : {}),
      ...(gurih !== undefined ? { gurih: Number(gurih) } : {}),
      ...(kuah !== undefined ? { kuah: Boolean(kuah) } : {}),
      ...(hangat !== undefined ? { hangat: Boolean(hangat) } : {}),
      ...(dingin !== undefined ? { dingin: Boolean(dingin) } : {}),
      ...(berat !== undefined ? { berat: Boolean(berat) } : {}),
      ...(ringan !== undefined ? { ringan: Boolean(ringan) } : {}),
      ...(type !== undefined ? { type: type as any } : {}),
      ...(mealSarapan !== undefined ? { mealSarapan: Boolean(mealSarapan) } : {}),
      ...(mealSiang !== undefined ? { mealSiang: Boolean(mealSiang) } : {}),
      ...(mealMalam !== undefined ? { mealMalam: Boolean(mealMalam) } : {}),
      ...(mealCamilan !== undefined ? { mealCamilan: Boolean(mealCamilan) } : {}),
      ...(bestTime !== undefined ? { bestTime } : {}),
      ...(priceMin !== undefined ? { priceMin: Number(priceMin) } : {}),
      ...(priceMax !== undefined ? { priceMax: Number(priceMax) } : {}),
      ...(Array.isArray(signatureMenu) ? { signatureMenu } : {}),
      ...(Array.isArray(cuisine) ? { cuisine } : {}),
      taggedByAdmin: true,
    },
  });

  if (Array.isArray(photos)) {
    await prisma.placePhoto.deleteMany({ where: { placeId } });
    if (photos.length > 0) {
      await prisma.placePhoto.createMany({
        data: photos
          .filter((u: any) => typeof u === 'string' && u.length > 0)
          .map((url: string) => ({ placeId, url, uploadedById: adminId })),
      });
    }
  }

  return updated;
}

export async function updatePlacePhotos(placeId: string, photos: string[], adminId?: string) {
  await prisma.placePhoto.deleteMany({ where: { placeId } });
  const valid = photos.filter((u) => typeof u === 'string' && u.trim().length > 0).slice(0, 5);
  if (valid.length > 0) {
    await prisma.placePhoto.createMany({
      data: valid.map((url) => ({ placeId, url, uploadedById: adminId })),
    });
  }
  return prisma.placePhoto.findMany({
    where: { placeId },
    orderBy: { createdAt: 'asc' },
  });
}

export async function listReports(status: any) {
  return prisma.report.findMany({
    where: status ? { status } : undefined,
    include: {
      reporter: { select: { id: true, name: true, email: true } },
      place: { select: { id: true, name: true, city: true } },
      review: {
        select: {
          id: true,
          comment: true,
          rating: true,
          status: true,
          user: { select: { id: true, name: true } },
        },
      },
    },
    orderBy: { createdAt: 'desc' },
    take: 100,
  });
}

export async function resolveReport(reportId: string) {
  return prisma.report.update({ where: { id: reportId }, data: { status: 'RESOLVED' } });
}

export async function hideReview(reviewId: string) {
  const review = await prisma.review.update({
    where: { id: reviewId },
    data: { status: 'HIDDEN' },
  });

  const agg = await prisma.review.aggregate({
    where: { placeId: review.placeId, status: 'VISIBLE' },
    _avg: { rating: true },
    _count: { rating: true },
  });
  await prisma.place.update({
    where: { id: review.placeId },
    data: { ratingAvg: agg._avg.rating ?? 0, ratingCount: agg._count.rating },
  });

  return review;
}

export async function getConfig() {
  const configs = await prisma.appConfig.findMany();
  const configMap: Record<string, any> = {};
  for (const c of configs) {
    configMap[c.key] = c.value;
  }
  return {
    weights: configMap['recommendation_weights'] ?? DEFAULT_WEIGHTS,
    weatherRules: configMap['weather_rules'] ?? null,
  };
}

export async function saveConfig(weights?: any, weatherRules?: any) {
  if (weights) {
    await prisma.appConfig.upsert({
      where: { key: 'recommendation_weights' },
      create: { key: 'recommendation_weights', value: weights },
      update: { value: weights },
    });
  }
  if (weatherRules) {
    await prisma.appConfig.upsert({
      where: { key: 'weather_rules' },
      create: { key: 'weather_rules', value: weatherRules },
      update: { value: weatherRules },
    });
  }
}

export async function getImportQueue() {
  return prisma.place.findMany({
    where: { source: 'GOOGLE_PLACES', status: 'PENDING' },
    orderBy: { createdAt: 'desc' },
    take: 100,
    select: {
      id: true,
      name: true,
      address: true,
      city: true,
      lat: true,
      lng: true,
      googlePlaceId: true,
      type: true,
      status: true,
      taggedByAdmin: true,
      lastSyncedAt: true,
      createdAt: true,
      priceMin: true,
      priceMax: true,
    },
  });
}
