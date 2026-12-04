import { z } from 'zod';
import { PlaceType, PlaceStatus } from '@prisma/client';

export const queryPlacesSchema = z.object({
  city: z.string().trim().optional(),
  type: z.nativeEnum(PlaceType).optional(),
  cuisine: z.string().trim().optional(),
  halal: z
    .enum(['true', 'false', '1', '0'])
    .transform((v) => v === 'true' || v === '1')
    .optional(),
  priceMin: z.coerce.number().int().min(0).optional(),
  priceMax: z.coerce.number().int().min(0).optional(),
  openNow: z
    .enum(['true', 'false', '1', '0'])
    .transform((v) => v === 'true' || v === '1')
    .optional(),
  ratingMin: z.coerce.number().min(0).max(5).optional(),
  q: z.string().trim().optional(),
  lat: z.coerce.number().min(-90).max(90).optional(),
  lng: z.coerce.number().min(-180).max(180).optional(),
  radiusKm: z.coerce.number().positive().default(10),
  sort: z
    .enum(['rating_desc', 'price_asc', 'price_desc', 'distance_asc', 'newest'])
    .default('rating_desc'),
  page: z.coerce.number().int().min(1).default(1),
  limit: z.coerce.number().int().min(1).max(50).default(20),
});

export const createPlaceSchema = z.object({
  name: z.string().trim().min(2, 'Nama minimal 2 karakter').max(120),
  description: z.string().trim().optional(),
  address: z.string().trim().min(5, 'Alamat minimal 5 karakter'),
  city: z.string().trim().min(2, 'Kota wajib diisi'),
  lat: z.number().min(-90).max(90),
  lng: z.number().min(-180).max(180),
  type: z.nativeEnum(PlaceType),
  cuisine: z.array(z.string().trim()).min(1, 'Minimal 1 jenis masakan'),
  signatureMenu: z.array(z.string().trim()).default([]),
  priceMin: z.number().int().min(0).default(0),
  priceMax: z.number().int().min(0).default(50000),
  halal: z.boolean().default(true),
  kuah: z.boolean().default(false),
  dingin: z.boolean().default(false),
  hangat: z.boolean().default(false),
  berat: z.boolean().default(false),
  ringan: z.boolean().default(false),
  pedas: z.number().int().min(0).max(3).default(0),
  manis: z.number().int().min(0).max(3).default(0),
  gurih: z.number().int().min(0).max(3).default(0),
  mealSarapan: z.boolean().default(false),
  mealSiang: z.boolean().default(false),
  mealMalam: z.boolean().default(false),
  mealCamilan: z.boolean().default(false),
  openTime: z.string().regex(/^\d{2}:\d{2}$/, 'Format JJ:MM').optional(),
  closeTime: z.string().regex(/^\d{2}:\d{2}$/, 'Format JJ:MM').optional(),
  closedDays: z.array(z.string().trim()).default([]),
  photos: z.array(z.string().trim()).max(3).default([]),
});

export const updatePlaceSchema = createPlaceSchema.partial().extend({
  status: z.nativeEnum(PlaceStatus).optional(),
});

export type QueryPlacesInput = z.infer<typeof queryPlacesSchema>;
export type CreatePlaceInput = z.infer<typeof createPlaceSchema>;
export type UpdatePlaceInput = z.infer<typeof updatePlaceSchema>;
