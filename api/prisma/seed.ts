/**
 * prisma/seed.ts — Data awal KulinerNusa
 * Jalankan: npm run db:seed
 *
 * Implementasi penuh ada di Fitur 04 (04_places_api_csv.md):
 * - Import CSV data/Data_Tempat_KulinerNusa_Terisi.csv
 *
 * Implementasi penuh seed akun admin ada di Fitur 02 (02_auth_jwt.md).
 */
import bcrypt from 'bcryptjs';
import { PrismaClient, Role } from '@prisma/client';
import { importPlacesCsv } from '../src/modules/places/csv_importer';
import { env } from '../src/config/env';

const prisma = new PrismaClient();

async function main() {
  console.log('🌱 Seed dimulai...');

  // ── 1. App Config default ─────────────────────────────────────────
  await prisma.appConfig.upsert({
    where: { key: 'scoring_weights' },
    update: {},
    create: {
      key: 'scoring_weights',
      value: {
        selera: 0.35,
        cuaca: 0.2,
        waktu: 0.15,
        jarak: 0.15,
        budget: 0.15,
      },
    },
  });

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

  // ── 2. Seed akun Admin dari .env ───────────────────────────────────
  const adminEmail = env.ADMIN_EMAIL;
  const adminPassword = env.ADMIN_PASSWORD;
  const existingAdmin = await prisma.user.findUnique({
    where: { email: adminEmail },
  });

  if (!existingAdmin) {
    const passwordHash = await bcrypt.hash(adminPassword, 10);
    await prisma.user.create({
      data: {
        name: 'Administrator',
        email: adminEmail,
        passwordHash,
        role: Role.ADMIN,
      },
    });
    console.log(`✅ Admin akun dibuat: ${adminEmail}`);
  } else {
    console.log(`ℹ️ Admin akun sudah ada: ${adminEmail}`);
  }

  // ── 3. Import data tempat kuliner dari CSV ─────────────────────────
  console.log('📥 Mengimpor tempat kuliner dari CSV...');
  const res = await importPlacesCsv();
  console.log(
    `✅ Import selesai: ${res.imported} baru dibuat, ${res.updated} diperbarui (Total baris: ${res.total})`,
  );
  if (res.errors.length > 0) {
    console.warn(`⚠️ Ada ${res.errors.length} peringatan saat import:`, res.errors);
  }
}

main()
  .catch((e) => {
    console.error('❌ Seed gagal:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });

