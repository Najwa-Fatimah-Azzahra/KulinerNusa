import { NextFunction, Request, Response } from 'express';
import { ZodError } from 'zod';
import { Role } from '@prisma/client';
import * as service from './places.service';
import { importPlacesCsv } from './csvImporter';
import {
  queryPlacesSchema,
  createPlaceSchema,
  updatePlaceSchema,
} from './places.schemas';
import { HttpError } from '../auth/auth.service';

const ok = (res: Response, status: number, data: unknown, message: string) =>
  res.status(status).json({ success: true, data, message });

const fail = (
  res: Response,
  status: number,
  code: string,
  message: string,
  details?: unknown,
) =>
  res.status(status).json({ success: false, error: { code, message, details } });

function handleError(err: unknown, res: Response, next: NextFunction) {
  if (err instanceof ZodError) {
    return fail(
      res,
      400,
      'VALIDATION_ERROR',
      'Parameter atau data tidak valid',
      err.flatten().fieldErrors,
    );
  }
  if (err instanceof HttpError) {
    return fail(res, err.status, err.code, err.message);
  }
  return next(err);
}

export async function listPlaces(
  req: Request,
  res: Response,
  next: NextFunction,
) {
  try {
    const query = queryPlacesSchema.parse(req.query);
    const userRole = req.user?.role ?? Role.USER;
    const result = await service.getPlaces(query, userRole);
    return ok(res, 200, result, 'Daftar tempat kuliner');
  } catch (err) {
    return handleError(err, res, next);
  }
}

export async function listMyPlaces(
  req: Request,
  res: Response,
  next: NextFunction,
) {
  try {
    const places = await service.getMySubmittedPlaces(req.user!.id);
    return ok(res, 200, places, 'Daftar pengajuan tempat saya');
  } catch (err) {
    return handleError(err, res, next);
  }
}

export async function getPlace(req: Request, res: Response, next: NextFunction) {
  try {
    const { id } = req.params;
    const place = await service.getPlaceById(id);
    return ok(res, 200, place, 'Detail tempat kuliner');
  } catch (err) {
    return handleError(err, res, next);
  }
}

export async function createPlace(
  req: Request,
  res: Response,
  next: NextFunction,
) {
  try {
    const input = createPlaceSchema.parse(req.body);
    const user = req.user!;
    const place = await service.createPlace(input, user);
    return ok(res, 201, place, 'Tempat kuliner berhasil ditambahkan');
  } catch (err) {
    return handleError(err, res, next);
  }
}

export async function updatePlace(
  req: Request,
  res: Response,
  next: NextFunction,
) {
  try {
    const { id } = req.params;
    const input = updatePlaceSchema.parse(req.body);
    const place = await service.updatePlace(id, input, req.user!.role);
    return ok(res, 200, place, 'Tempat kuliner berhasil diperbarui');
  } catch (err) {
    return handleError(err, res, next);
  }
}

export async function deletePlace(
  req: Request,
  res: Response,
  next: NextFunction,
) {
  try {
    const { id } = req.params;
    await service.deletePlace(id, req.user!.role);
    return ok(res, 200, null, 'Tempat kuliner berhasil dihapus');
  } catch (err) {
    return handleError(err, res, next);
  }
}

export async function triggerCsvImport(
  _req: Request,
  res: Response,
  next: NextFunction,
) {
  try {
    const result = await importPlacesCsv();
    return ok(res, 200, result, 'Import CSV selesai');
  } catch (err) {
    return handleError(err, res, next);
  }
}

export async function reportPlace(req: Request, res: Response) {
  const userId = (req as any).user.id;
  const { id: placeId } = req.params;
  const { reason } = req.body;

  if (!reason) return res.status(400).json({ error: 'Alasan laporan wajib diisi' });

  const report = await service.reportPlace(placeId, userId, reason);
  if (!report) return res.status(404).json({ error: 'Tempat tidak ditemukan' });

  return res.status(201).json(report);
}
