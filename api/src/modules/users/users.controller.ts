import { NextFunction, Request, Response } from 'express';
import { ZodError } from 'zod';
import * as service from './users.service';
import { patchProfileSchema, preferencesSchema } from './users.schemas';
import { HttpError } from '../auth/auth.service';

const ok  = (res: Response, status: number, data: unknown, message: string) =>
  res.status(status).json({ success: true, data, message });

const fail = (res: Response, status: number, code: string, message: string, details?: unknown) =>
  res.status(status).json({ success: false, error: { code, message, details } });

function handleError(err: unknown, res: Response, next: NextFunction) {
  if (err instanceof ZodError)
    return fail(res, 400, 'VALIDATION_ERROR', 'Data tidak valid', err.flatten().fieldErrors);
  if (err instanceof HttpError)
    return fail(res, err.status, err.code, err.message);
  return next(err);
}

export async function getMe(req: Request, res: Response, next: NextFunction) {
  try {
    return ok(res, 200, await service.getMe(req.user!.id), 'OK');
  } catch (err) { return handleError(err, res, next); }
}

export async function patchProfile(req: Request, res: Response, next: NextFunction) {
  try {
    const input = patchProfileSchema.parse(req.body);
    return ok(res, 200, await service.patchProfile(req.user!.id, input), 'Profil diperbarui');
  } catch (err) { return handleError(err, res, next); }
}

export async function savePreferences(req: Request, res: Response, next: NextFunction) {
  try {
    const input = preferencesSchema.parse(req.body);
    return ok(res, 200, await service.savePreferences(req.user!.id, input), 'Preferensi disimpan');
  } catch (err) { return handleError(err, res, next); }
}

export async function resetTasteProfile(req: Request, res: Response, next: NextFunction) {
  try {
    return ok(res, 200, await service.resetTasteProfile(req.user!.id), 'Profil selera direset');
  } catch (err) { return handleError(err, res, next); }
}

export async function getTasteProfile(req: Request, res: Response, next: NextFunction) {
  try {
    return ok(res, 200, await service.getTasteProfile(req.user!.id), 'Profil selera diambil');
  } catch (err) { return handleError(err, res, next); }
}

export async function deleteAccount(req: Request, res: Response, next: NextFunction) {
  try {
    await service.deleteAccount(req.user!.id);
    return ok(res, 200, null, 'Akun berhasil dihapus');
  } catch (err) { return handleError(err, res, next); }
}

