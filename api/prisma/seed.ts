/**
 * prisma/seed.ts — Data awal KulinerNusa
 * Jalankan penuh        : npm run db:seed
 * Jalankan khusus Place : npm run seed:places
 * Opsi pengembangan     : npm run seed:places -- --status=VERIFIED
 */
import bcrypt from 'bcryptjs';
import { PlaceStatus, PrismaClient, Role } from '@prisma/client';
import { env } from '../src/config/env';
import { printSeedPlacesSummary, seedPlacesFromCsv } from './seedPlaces';

const prisma = new PrismaClient();

function parseCliArgs(argv: string[]) {
  const placesOnly = argv.includes('--places-only');
  const statusArg = argv.find((a) => a.startsWith('--status='));
  let statusOverride: PlaceStatus | undefined;

  if (statusArg) {
    const raw = statusArg.split('=')[1]?.trim().toUpperCase();
    if (raw === 'VERIFIED' || raw === 'PENDING' || raw === 'REJECTED') {
      statusOverride = raw as PlaceStatus;
    } else {
      throw new Error(`Nilai --status tidak valid: "${raw}". Gunakan PENDING, VERIFIED, atau REJECTED.`);
    }
  }

  return { placesOnly, statusOverride };
}

async function seedAppDefaults() {
  await prisma.appConfig.upsert({
    where: { key: 'scoring_weights' },
    update: {},
    create: {
      key: 'scoring_weights',
      value: { selera: 0.35, cuaca: 0.2, waktu: 0.15, jarak: 0.15, budget: 0.15 },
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
  console.log('AppConfig default selesai.');

  const adminEmail = env.ADMIN_EMAIL;
  const adminPassword = env.ADMIN_PASSWORD;
  const existingAdmin = await prisma.user.findUnique({ where: { email: adminEmail } });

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
    console.log(`Admin akun dibuat: ${adminEmail}`);
  } else {
    console.log(`Admin akun sudah ada: ${adminEmail}`);
  }
}

async function main() {
  const { placesOnly, statusOverride } = parseCliArgs(process.argv.slice(2));
  console.log('Seed dimulai...');

  if (!placesOnly) {
    await seedAppDefaults();
  }

  const summary = await seedPlacesFromCsv(prisma, { statusOverride });
  printSeedPlacesSummary(summary);
}

main()
  .catch((e) => {
    console.error('Seed gagal:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
