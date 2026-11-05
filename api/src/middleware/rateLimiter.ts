import rateLimit from 'express-rate-limit';

/** Rate limit umum: 100 request per 15 menit */
export const generalLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 100,
  standardHeaders: true,
  legacyHeaders: false,
  message: { success: false, error: { code: 'RATE_LIMIT', message: 'Terlalu banyak permintaan, coba lagi nanti.' } },
});

/** Rate limit ketat untuk endpoint autentikasi: 10 request per 15 menit */
export const authLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 10,
  standardHeaders: true,
  legacyHeaders: false,
  message: { success: false, error: { code: 'RATE_LIMIT', message: 'Terlalu banyak percobaan login, coba lagi nanti.' } },
});

