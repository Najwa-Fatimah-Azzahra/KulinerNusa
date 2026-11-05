import { Request, Response, NextFunction } from 'express';
import { AppError } from './errorHandler';

/**
 * Placeholder middleware autentikasi JWT.
 * Implementasi penuh ada di Fitur 02 (02_auth_jwt.md).
 */
export function authenticate(req: Request, _res: Response, next: NextFunction): void {
  // TODO (Fitur 02): verifikasi JWT dari header Authorization: Bearer <token>
  // Jika valid, set req.user = { id, email, role }
  void req;
  next();
}

/**
 * Middleware role-based access control.
 * Harus dipakai setelah authenticate.
 */
export function requireRole(...roles: string[]) {
  return (req: Request, _res: Response, next: NextFunction): void => {
    // TODO (Fitur 02): cek req.user.role ada di roles
    // Jika tidak, throw new AppError(403, 'FORBIDDEN', 'Akses ditolak')
    void req;
    void roles;
    void AppError;
    next();
  };
}

// Augment Express Request untuk properti user (diisi Fitur 02)
declare global {
  namespace Express {
    interface Request {
      user?: {
        id: string;
        email: string;
        role: 'USER' | 'ADMIN';
      };
    }
  }
}

