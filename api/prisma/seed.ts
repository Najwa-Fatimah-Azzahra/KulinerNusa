/**
 * prisma/seed.ts — Data awal KulinerNusa
 * Jalankan: npm run db:seed
 *
 * Implementasi penuh ada di Fitur 04 (04_places_api_csv.md):
 * - Import CSV data/Data_Tempat_KulinerNusa_Terisi.csv
 *
 * Implementasi penuh seed akun admin ada di Fitur 02 (02_auth_jwt.md).
 */
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  console.log('🌱 Seed dimulai...');

  // ── App Config default ────────────────────────────────────────────
  // Bobot skor rekomendasi (Fitur 07 & 09)
  await prisma.appConfig.upsert({
    where: { key: 'scoring_weights' },
    update: {},
    create: {
      key: 'scoring_weights',
      value: {
        selera: 0.35,
        cuaca: 0.20,
        waktu: 0.15,
        jarak: 0.15,
        budget: 0.15,
      },
    },
  });

  // Aturan cuaca (Fitur 09)
  await prisma.appConfig.upsert({
    where: { key: 'weather_rules' },
    update: {},
    create: {
      key: 'weather_rules',
      value: {
        rain: { boost: ['kuah', 'hangat'], reduce: ['dingin'] },
        hot: { tempThreshold: 32, boost: ['dingin'], reduce: [] },
        normal: { boost: [], reduce: [] },
      },
    },
  });

  console.log('✅ AppConfig default selesai.');
  console.log('');
  console.log('TODO (Fitur 02): seed akun admin dari env.ADMIN_EMAIL & env.ADMIN_PASSWORD');
  console.log('TODO (Fitur 04): import data/Data_Tempat_KulinerNusa_Terisi.csv');
}

main()
  .catch((e) => {
    console.error('❌ Seed gagal:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });

