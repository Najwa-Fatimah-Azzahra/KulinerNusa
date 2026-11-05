import { Request, Response, NextFunction } from 'express';
import { ZodSchema } from 'zod';

/**
 * Middleware validasi body request menggunakan schema Zod.
 * Gunakan: router.post('/endpoint', validate(mySchema), controller)
 */
export function validate(schema: ZodSchema) {
  return (req: Request, _res: Response, next: NextFunction) => {
    // parse() melempar ZodError yang akan ditangkap errorHandler
    req.body = schema.parse(req.body);
    next();
  };
}

/**
 * Middleware validasi query string menggunakan schema Zod.
 */
export function validateQuery(schema: ZodSchema) {
  return (req: Request, _res: Response, next: NextFunction) => {
    req.query = schema.parse(req.query) as typeof req.query;
    next();
  };
}

