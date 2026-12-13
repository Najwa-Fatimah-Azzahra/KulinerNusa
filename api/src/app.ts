import authRouter from './modules/auth/auth.router';
import usersRouter from './modules/users/users.router';
import placesRouter from './modules/places/places.router';
import favoritesRouter from './modules/favorites/favorites.router';
import eventsRouter from './modules/events/events.router';
import recommendationsRouter from './modules/recommendations/recommendations.router';
import weatherRouter from './modules/weather/weather.router';
import reviewsRouter from './modules/reviews/reviews.router';
import adminRouter from './modules/admin/admin.router';
import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import swaggerUi from 'swagger-ui-express';
import { env } from './config/env';
import { generalLimiter } from './middleware/rateLimiter';
import { errorHandler } from './middleware/errorHandler';
import { swaggerSpec } from './swagger';

// ── Routers (tambahkan di sini setiap fitur baru) ───────────────────
import healthRouter from './modules/health/health.router';
// import authRouter    from './modules/auth/auth.router';    // Fitur 02
// import usersRouter   from './modules/users/users.router';  // Fitur 03
// import placesRouter  from './modules/places/places.router'; // Fitur 04
// import favoritesRouter from './modules/favorites/favorites.router'; // Fitur 06
// import eventsRouter  from './modules/events/events.router'; // Fitur 06
// import reviewsRouter from './modules/reviews/reviews.router'; // Fitur 10
// import recommendationsRouter from './modules/recommendations/recommendations.router'; // Fitur 07
// import weatherRouter from './modules/weather/weather.router'; // Fitur 09
// import adminRouter   from './modules/admin/admin.router';   // Fitur 12

const app = express();

// ── Keamanan ────────────────────────────────────────────────────────
app.use(helmet({ crossOriginResourcePolicy: { policy: 'cross-origin' } }));
app.use(
  cors({
    origin: (origin, callback) => {
      // Permintaan tanpa origin (Postman, aplikasi mobile) selalu diizinkan
      if (!origin) return callback(null, true);

      const allowed = env.CORS_ORIGINS.split(',').map((o) => o.trim());
      const isLocalNetwork =
        /^http:\/\/(localhost|127\.0\.0\.1|10\.\d+\.\d+\.\d+|192\.168\.\d+\.\d+|172\.(1[6-9]|2\d|3[01])\.\d+\.\d+)(:\d+)?$/.test(
          origin,
        );
      const isDev = process.env.NODE_ENV !== 'production';

      // Development: localhost dan IP jaringan lokal/hotspot diizinkan
      if (allowed.includes(origin) || (isDev && isLocalNetwork)) {
        return callback(null, true);
      }
      return callback(new Error('Origin tidak diizinkan oleh CORS'));
    },
    credentials: true,
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
  }),
);

// ── Body parser ─────────────────────────────────────────────────────
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));

// ── Rate limiting umum ───────────────────────────────────────────────
app.use(generalLimiter);

// ── File statis (upload) ─────────────────────────────────────────────
// Upload endpoint dikonfigurasi di modul masing-masing (multer)
// File di-serve secara statis di sini:
app.use('/uploads', express.static('uploads'));

// ── Swagger UI ───────────────────────────────────────────────────────
app.use(
  '/docs',
  swaggerUi.serve,
  swaggerUi.setup(swaggerSpec, {
    customSiteTitle: 'KulinerNusa API Docs',
    swaggerOptions: { persistAuthorization: true },
  }),
);

// ── API Routes ───────────────────────────────────────────────────────
const BASE = '/api/v1';
app.use(`${BASE}/health`, healthRouter);
app.use(`${BASE}/auth`, authRouter);
app.use(`${BASE}/users`, usersRouter);
app.use(`${BASE}/places`, placesRouter);
app.use(`${BASE}/favorites`, favoritesRouter);
app.use(`${BASE}/events`, eventsRouter);
app.use(`${BASE}/recommendations`, recommendationsRouter);
app.use(`${BASE}/weather`, weatherRouter);
app.use(`${BASE}/context`, weatherRouter);
// Reviews: handles /places/:id/reviews and /reviews/:id routes
app.use(BASE, reviewsRouter);
app.use(`${BASE}/admin`, adminRouter);

// ── 404 ──────────────────────────────────────────────────────────────
app.use((_req, res) => {
  res.status(404).json({
    success: false,
    error: { code: 'NOT_FOUND', message: 'Endpoint tidak ditemukan' },
  });
});

// ── Error handler terpusat (HARUS paling akhir) ──────────────────────
app.use(errorHandler);

export default app;

