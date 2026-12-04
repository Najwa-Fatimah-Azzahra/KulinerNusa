import { Prisma, Role, PlaceStatus } from '@prisma/client';
import { prisma } from '../../config/database';
import { HttpError } from '../auth/auth.service';
import {
  QueryPlacesInput,
  CreatePlaceInput,
  UpdatePlaceInput,
} from './places.schemas';
import {
  calculateBoundingBox,
  haversineDistance,
  isOpenNow,
} from './places.utils';

export async function getPlaces(
  params: QueryPlacesInput,
  userRole: Role = Role.USER,
) {
  const where: Prisma.PlaceWhereInput = {};

  // Pengguna biasa hanya bisa melihat tempat yang sudah VERIFIED
  if (userRole !== Role.ADMIN) {
    where.status = PlaceStatus.VERIFIED;
  }

  // Filter Kota
  if (params.city) {
    where.city = { equals: params.city, mode: 'insensitive' };
  }

  // Filter Tipe
  if (params.type) {
    where.type = params.type;
  }

  // Filter Halal
  if (params.halal !== undefined) {
    where.halal = params.halal;
  }

  // Filter Rating
  if (params.ratingMin !== undefined) {
    where.ratingAvg = { gte: params.ratingMin };
  }

  // Filter Harga
  if (params.priceMin !== undefined || params.priceMax !== undefined) {
    where.AND = where.AND ?? [];
    if (params.priceMin !== undefined) {
      (where.AND as Prisma.PlaceWhereInput[]).push({
        priceMax: { gte: params.priceMin },
      });
    }
    if (params.priceMax !== undefined) {
      (where.AND as Prisma.PlaceWhereInput[]).push({
        priceMin: { lte: params.priceMax },
      });
    }
  }

  // Filter Jenis Masakan
  if (params.cuisine) {
    where.cuisine = { has: params.cuisine.toLowerCase().trim() };
  }

  // Pencarian Teks (q)
  if (params.q) {
    const qLower = params.q.toLowerCase().trim();
    where.OR = [
      { name: { contains: params.q, mode: 'insensitive' } },
      { address: { contains: params.q, mode: 'insensitive' } },
      { cuisine: { has: qLower } },
    ];
  }

  // Optimasi Bounding Box jika ada koordinat lat & lng
  // TAPI: jika filter kota sudah dipilih secara eksplisit, skip bbox
  // supaya "Surabaya" tidak ter-potong oleh posisi kamera peta user
  const hasGps = params.lat !== undefined && params.lng !== undefined;
  const hasCityFilter = params.city && params.city.trim().length > 0;
  if (hasGps && !hasCityFilter) {
    const bbox = calculateBoundingBox(params.lat!, params.lng!, params.radiusKm);
    where.lat = { gte: bbox.minLat, lte: bbox.maxLat };
    where.lng = { gte: bbox.minLng, lte: bbox.maxLng };
  }

  // Ambil data dari database
  let places = await prisma.place.findMany({
    where,
    include: {
      photos: { take: 3 },
    },
    orderBy:
      params.sort === 'price_asc'
        ? { priceMin: 'asc' }
        : params.sort === 'price_desc'
        ? { priceMax: 'desc' }
        : params.sort === 'newest'
        ? { createdAt: 'desc' }
        : { ratingAvg: 'desc' }, // default rating_desc
  });

  // Tambahkan perhitungan jarak Haversine (km) dan status buka sekarang
  let mapped = places.map((p) => {
    const distanceKm = hasGps
      ? haversineDistance(params.lat!, params.lng!, p.lat, p.lng)
      : null;
    const openStatus = isOpenNow(p.openTime, p.closeTime, p.closedDays);
    return {
      ...p,
      distanceKm,
      isOpen: openStatus,
    };
  });

  // Filter radius tepat jika GPS aktif TAPI kota tidak dipilih
  // (jika kota dipilih, bbox sudah tidak dipakai di atas)
  if (hasGps && !hasCityFilter) {
    mapped = mapped.filter(
      (p) => p.distanceKm !== null && p.distanceKm <= params.radiusKm,
    );
  }

  // Filter openNow jika diminta
  if (params.openNow) {
    mapped = mapped.filter((p) => p.isOpen);
  }

  // Sort jarak jika diminta
  if (hasGps && params.sort === 'distance_asc') {
    mapped.sort((a, b) => (a.distanceKm ?? 0) - (b.distanceKm ?? 0));
  }

  // Pagination manual setelah filter jarak/openNow
  const total = mapped.length;
  const page = params.page;
  const limit = params.limit;
  const start = (page - 1) * limit;
  const pagedData = mapped.slice(start, start + limit);

  return {
    data: pagedData,
    pagination: {
      total,
      page,
      limit,
      totalPages: Math.ceil(total / limit) || 1,
    },
  };
}

export async function getPlaceById(id: string) {
  const place = await prisma.place.findUnique({
    where: { id },
    include: {
      photos: true,
      reviews: {
        where: { status: 'VISIBLE' },
        take: 5,
        orderBy: { createdAt: 'desc' },
        include: {
          user: { select: { id: true, name: true, photoUrl: true } },
          photos: true,
        },
      },
    },
  });

  if (!place) {
    throw new HttpError(404, 'PLACE_NOT_FOUND', 'Tempat kuliner tidak ditemukan');
  }

  return {
    ...place,
    isOpen: isOpenNow(place.openTime, place.closeTime, place.closedDays),
  };
}

export async function createPlace(
  input: CreatePlaceInput,
  user: { id: string; role: Role },
) {
  // USER biasa -> status PENDING (perlu verifikasi admin)
  // ADMIN -> status VERIFIED
  const status =
    user.role === Role.ADMIN ? PlaceStatus.VERIFIED : PlaceStatus.PENDING;

  const { photos, ...placeData } = input;

  const place = await prisma.place.create({
    data: {
      ...placeData,
      status,
      createdById: user.id,
      verifiedById: user.role === Role.ADMIN ? user.id : null,
    },
  });

  if (photos.length > 0) {
    await prisma.placePhoto.createMany({
      data: photos
        .slice(0, 3)
        .filter((url) => url.length > 0)
        .map((url) => ({
          placeId: place.id,
          url,
          uploadedById: user.id,
        })),
    });
  }

  return place;
}

export async function getMySubmittedPlaces(userId: string) {
  return prisma.place.findMany({
    where: { createdById: userId },
    orderBy: { createdAt: 'desc' },
    include: {
      photos: { take: 1 },
    },
  });
}

export async function updatePlace(
  id: string,
  input: UpdatePlaceInput,
  role: Role,
) {
  if (role !== Role.ADMIN) {
    throw new HttpError(403, 'FORBIDDEN', 'Hanya admin yang boleh mengubah tempat');
  }

  const existing = await prisma.place.findUnique({ where: { id } });
  if (!existing) {
    throw new HttpError(404, 'PLACE_NOT_FOUND', 'Tempat kuliner tidak ditemukan');
  }

  const { photos: _photos, ...updateData } = input;

  return prisma.place.update({
    where: { id },
    data: updateData,
  });
}

export async function deletePlace(id: string, role: Role) {
  if (role !== Role.ADMIN) {
    throw new HttpError(403, 'FORBIDDEN', 'Hanya admin yang boleh menghapus tempat');
  }

  const existing = await prisma.place.findUnique({ where: { id } });
  if (!existing) {
    throw new HttpError(404, 'PLACE_NOT_FOUND', 'Tempat kuliner tidak ditemukan');
  }

  await prisma.place.delete({ where: { id } });
}

export async function reportPlace(placeId: string, reporterId: string, reason: string) {
  const place = await prisma.place.findUnique({ where: { id: placeId } });
  if (!place) return null;

  return prisma.report.create({
    data: { targetType: 'PLACE', targetId: placeId, reason, reporterId },
  });
}
