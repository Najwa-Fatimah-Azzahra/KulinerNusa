import { Request, Response, NextFunction } from 'express';
import { ZodError } from 'zod';
import { errorResponse } from '../utils/response';
import { logger } from '../utils/logger';

/**
 * Error handler terpusat — harus didaftarkan sebagai middleware TERAKHIR di app.ts.
 * Tidak membocorkan stack trace ke klien di lingkungan produksi.
 */
export function errorHandler(
  err: unknown,
  req: Request,
  res: Response,
  // eslint-disable-next-line @typescript-eslint/no-unused-vars
  _next: NextFunction,
): void {
  // Validasi Zod
  if (err instanceof ZodError) {
    res.status(422).json(
      errorResponse('VALIDATION_ERROR', 'Input tidak valid', err.flatten().fieldErrors),
    );
    return;
  }

  // Error dengan status code eksplisit (AppError)
  if (err instanceof AppError) {
    res.status(err.statusCode).json(errorResponse(err.code, err.message));
    return;
  }

  // Error tidak terduga
  logger.error('Unhandled error', err);
  const message =
    process.env.NODE_ENV === 'production' ? 'Terjadi kesalahan pada server' : String(err);
  res.status(500).json(errorResponse('INTERNAL_SERVER_ERROR', message));
}

/**
 * Error kustom dengan HTTP status code dan kode error.
 * Contoh: throw new AppError(404, 'NOT_FOUND', 'Tempat tidak ditemukan');
 */
export class AppError extends Error {
  constructor(
    public readonly statusCode: number,
    public readonly code: string,
    message: string,
  ) {
    super(message);
    this.name = 'AppError';
  }
}

