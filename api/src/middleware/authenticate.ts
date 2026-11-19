import { NextFunction, Request, Response } from 'express';
import jwt from 'jsonwebtoken';
import { Role } from '@prisma/client';
import { env } from '../config/env';

declare global {
  // eslint-disable-next-line @typescript-eslint/no-namespace
  namespace Express {
    interface Request {
      user?: { id: string; role: Role };
    }
  }
}

const deny = (res: Response, status: number, code: string, message: string) =>
  res.status(status).json({ success: false, error: { code, message } });

export function authenticate(req: Request, res: Response, next: NextFunction) {
  const header = req.headers.authorization;
  if (!header || !header.startsWith('Bearer ')) {
    return deny(res, 401, 'UNAUTHORIZED', 'Token tidak ditemukan');
  }
  try {
    const payload = jwt.verify(header.slice(7), env.JWT_SECRET) as jwt.JwtPayload;
    req.user = { id: String(payload.sub), role: payload.role as Role };
    return next();
  } catch {
    return deny(res, 401, 'TOKEN_INVALID', 'Token tidak valid atau kedaluwarsa');
  }
}

export function optionalAuthenticate(req: Request, _res: Response, next: NextFunction) {
  const header = req.headers.authorization;
  if (!header || !header.startsWith('Bearer ')) {
    return next();
  }
  try {
    const payload = jwt.verify(header.slice(7), env.JWT_SECRET) as jwt.JwtPayload;
    req.user = { id: String(payload.sub), role: payload.role as Role };
  } catch {
    // Abaikan jika token invalid saat opsional
  }
  return next();
}

export const requireRole =
  (...roles: Role[]) =>
  (req: Request, res: Response, next: NextFunction) => {
    if (!req.user) return deny(res, 401, 'UNAUTHORIZED', 'Silakan login terlebih dahulu');
    if (!roles.includes(req.user.role)) {
      return deny(res, 403, 'FORBIDDEN', 'Anda tidak memiliki akses ke sumber daya ini');
    }
    return next();
  };
