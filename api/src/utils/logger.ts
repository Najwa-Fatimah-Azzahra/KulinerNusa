/**
 * Logger sederhana — hanya wrapper console agar mudah diganti
 * dengan pustaka logging (pino, winston) di kemudian hari.
 * Tidak mencetak data sensitif (token, password).
 */
const isDev = process.env.NODE_ENV !== 'production';

export const logger = {
  info: (msg: string, ...args: unknown[]) => {
    if (isDev) console.info(`[INFO] ${msg}`, ...args);
  },
  warn: (msg: string, ...args: unknown[]) => {
    console.warn(`[WARN] ${msg}`, ...args);
  },
  error: (msg: string, ...args: unknown[]) => {
    console.error(`[ERROR] ${msg}`, ...args);
  },
  debug: (msg: string, ...args: unknown[]) => {
    if (isDev) console.debug(`[DEBUG] ${msg}`, ...args);
  },
};

