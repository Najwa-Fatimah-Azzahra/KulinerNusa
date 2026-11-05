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
app.use(helmet());
app.use(
  cors({
    origin: env.CORS_ORIGINS.split(',').map((o) => o.trim()),
    credentials: true,
  }),
);

// ── Body parser ─────────────────────────────────────────────────────
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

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
// app.use(`${BASE}/auth`, authRouter);
// app.use(`${BASE}/users`, usersRouter);
// app.use(`${BASE}/places`, placesRouter);
// app.use(`${BASE}/favorites`, favoritesRouter);
// app.use(`${BASE}/events`, eventsRouter);
// app.use(`${BASE}/reviews`, reviewsRouter);
// app.use(`${BASE}/recommendations`, recommendationsRouter);
// app.use(`${BASE}/weather`, weatherRouter);
// app.use(`${BASE}/context`, weatherRouter);   // konteks cuaca + waktu
// app.use(`${BASE}/admin`, adminRouter);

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

