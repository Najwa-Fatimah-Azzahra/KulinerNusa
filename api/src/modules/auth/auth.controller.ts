import { NextFunction, Request, Response } from 'express';
import { ZodError } from 'zod';
import * as service from './auth.service';
import { loginSchema, refreshSchema, registerSchema } from './auth.schemas';

const ok = (res: Response, status: number, data: unknown, message: string) =>
  res.status(status).json({ success: true, data, message });

const fail = (res: Response, status: number, code: string, message: string, details?: unknown) =>
  res.status(status).json({ success: false, error: { code, message, details } });

/** Menangani error yang kita kenal; sisanya diteruskan ke errorHandler pusat. */
function handleError(err: unknown, res: Response, next: NextFunction) {
  if (err instanceof ZodError) {
    return fail(res, 400, 'VALIDATION_ERROR', 'Data yang dikirim tidak valid', err.flatten().fieldErrors);
  }
  if (err instanceof service.HttpError) {
    return fail(res, err.status, err.code, err.message);
  }
  return next(err);
}

export async function register(req: Request, res: Response, next: NextFunction) {
  try {
    const input = registerSchema.parse(req.body);
    return ok(res, 201, await service.register(input), 'Registrasi berhasil');
  } catch (err) {
    return handleError(err, res, next);
  }
}

export async function login(req: Request, res: Response, next: NextFunction) {
  try {
    const input = loginSchema.parse(req.body);
    return ok(res, 200, await service.login(input), 'Login berhasil');
  } catch (err) {
    return handleError(err, res, next);
  }
}

export async function refresh(req: Request, res: Response, next: NextFunction) {
  try {
    const { refreshToken } = refreshSchema.parse(req.body);
    return ok(res, 200, await service.refresh(refreshToken), 'Token diperbarui');
  } catch (err) {
    return handleError(err, res, next);
  }
}

export async function logout(req: Request, res: Response, next: NextFunction) {
  try {
    const { refreshToken } = refreshSchema.parse(req.body);
    await service.logout(refreshToken);
    return ok(res, 200, null, 'Logout berhasil');
  } catch (err) {
    return handleError(err, res, next);
  }
}

export async function me(req: Request, res: Response, next: NextFunction) {
  try {
    return ok(res, 200, await service.getMe(req.user!.id), 'OK');
  } catch (err) {
    return handleError(err, res, next);
  }
}
