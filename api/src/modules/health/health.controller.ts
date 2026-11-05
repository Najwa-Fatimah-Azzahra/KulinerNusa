import { Request, Response } from 'express';
import { successResponse } from '../../utils/response';

/**
 * GET /api/v1/health
 * Mengecek apakah server berjalan.
 */
export function healthCheck(_req: Request, res: Response): void {
  res.status(200).json(
    successResponse(
      {
        status: 'ok',
        timestamp: new Date().toISOString(),
        version: process.env.npm_package_version ?? '1.0.0',
        environment: process.env.NODE_ENV ?? 'development',
      },
      'Service is healthy',
    ),
  );
}

