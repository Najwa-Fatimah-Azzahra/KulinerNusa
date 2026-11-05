import swaggerJsdoc from 'swagger-jsdoc';

const options: swaggerJsdoc.Options = {
  definition: {
    openapi: '3.0.0',
    info: {
      title: 'KulinerNusa API',
      version: '1.0.0',
      description:
        'REST API untuk aplikasi rekomendasi kuliner KulinerNusa. ' +
        'Semua endpoint menggunakan prefix `/api/v1`.',
    },
    servers: [
      {
        url: '/api/v1',
        description: 'API v1',
      },
    ],
    components: {
      securitySchemes: {
        bearerAuth: {
          type: 'http',
          scheme: 'bearer',
          bearerFormat: 'JWT',
          description: 'Masukkan access token dari endpoint /auth/login',
        },
      },
    },
  },
  // Pindai semua router untuk JSDoc @openapi
  apis: ['./src/modules/**/*.router.ts'],
};

export const swaggerSpec = swaggerJsdoc(options);

