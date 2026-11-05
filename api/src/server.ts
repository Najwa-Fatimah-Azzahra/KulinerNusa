import app from './app';
import { env } from './config/env';
import { logger } from './utils/logger';

const server = app.listen(env.PORT, () => {
  logger.info(`🚀 KulinerNusa API berjalan di http://localhost:${env.PORT}`);
  logger.info(`📖 Swagger UI: http://localhost:${env.PORT}/docs`);
  logger.info(`🏥 Health: http://localhost:${env.PORT}/api/v1/health`);
  logger.info(`   Env: ${env.NODE_ENV}`);
});

// Graceful shutdown
const shutdown = (signal: string) => {
  logger.info(`${signal} diterima — mematikan server...`);
  server.close(() => {
    logger.info('Server berhenti.');
    process.exit(0);
  });
};

process.on('SIGTERM', () => shutdown('SIGTERM'));
process.on('SIGINT', () => shutdown('SIGINT'));

export default server;

