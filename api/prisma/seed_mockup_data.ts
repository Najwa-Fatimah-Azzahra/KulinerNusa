import { PrismaClient, PlaceStatus, PlaceSource, Role, ReportTargetType, ReportStatus } from '@prisma/client';
import bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

async function main() {
  console.log('Seeding mock data for Admin Dashboard matching PDF Mockup...');

  // 1. Ensure users exist (Administrator, Dika, Sari, Budi, Rian)
  const passwordHash = await bcrypt.hash('Password123!', 10);
  const admin = await prisma.user.upsert({
    where: { email: 'admin@kulinernusa.com' },
    update: { role: Role.ADMIN },
    create: {
      name: 'Administrator',
      email: 'admin@kulinernusa.com',
      passwordHash,
      role: Role.ADMIN,
    },
  });

  const userDika = await prisma.user.upsert({
    where: { email: 'dika@kulinernusa.com' },
    update: {},
    create: { name: 'Dika', email: 'dika@kulinernusa.com', passwordHash },
  });

  const userSari = await prisma.user.upsert({
    where: { email: 'sari@kulinernusa.com' },
    update: {},
    create: { name: 'Sari', email: 'sari@kulinernusa.com', passwordHash },
  });

  const userBudi = await prisma.user.upsert({
    where: { email: 'budi@kulinernusa.com' },
    update: {},
    create: { name: 'Budi', email: 'budi@kulinernusa.com', passwordHash },
  });

  const userRian = await prisma.user.upsert({
    where: { email: 'rian@kulinernusa.com' },
    update: {},
    create: { name: 'Rian', email: 'rian@kulinernusa.com', passwordHash },
  });

  // 2. Seed Rawon Setan, Lontong Balap Rajawali, Nasi Krawu Buk Marjani (Popular Places)
  const rawonSetan = await prisma.place.upsert({
    where: { id: 'place-rawon-setan' },
    update: { status: PlaceStatus.VERIFIED, taggedByAdmin: true },
    create: {
      id: 'place-rawon-setan',
      name: 'Rawon Setan',
      address: 'Jl. Embong Malang No. 78',
      city: 'Surabaya',
      lat: -7.2625,
      lng: 112.7412,
      type: 'makanan_berat',
      status: PlaceStatus.VERIFIED,
      source: PlaceSource.GOOGLE_PLACES,
      taggedByAdmin: true,
      priceMin: 25000,
      priceMax: 45000,
      ratingAvg: 4.7,
      ratingCount: 214,
    },
  });

  const lontongBalap = await prisma.place.upsert({
    where: { id: 'place-lontong-balap' },
    update: { status: PlaceStatus.VERIFIED, taggedByAdmin: true },
    create: {
      id: 'place-lontong-balap',
      name: 'Lontong Balap Rajawali',
      address: 'Jl. Rajawali No. 56',
      city: 'Surabaya',
      lat: -7.2341,
      lng: 112.7352,
      type: 'makanan_berat',
      status: PlaceStatus.VERIFIED,
      source: PlaceSource.GOOGLE_PLACES,
      taggedByAdmin: true,
      priceMin: 15000,
      priceMax: 25000,
      ratingAvg: 4.6,
      ratingCount: 187,
    },
  });

  const nasiKrawu = await prisma.place.upsert({
    where: { id: 'place-nasi-krawu' },
    update: { status: PlaceStatus.VERIFIED, taggedByAdmin: true },
    create: {
      id: 'place-nasi-krawu',
      name: 'Nasi Krawu Buk Marjani',
      address: 'Jl. Nyai Ageng Pinatih No. 22',
      city: 'Gresik',
      lat: -7.1584,
      lng: 112.6561,
      type: 'makanan_berat',
      status: PlaceStatus.VERIFIED,
      source: PlaceSource.GOOGLE_PLACES,
      taggedByAdmin: true,
      priceMin: 20000,
      priceMax: 35000,
      ratingAvg: 4.8,
      ratingCount: 152,
    },
  });

  // 3. Seed Es Puter Pak Min (First Untagged place matching PDF Page 2)
  const esPuter = await prisma.place.upsert({
    where: { id: 'place-es-puter-pak-min' },
    update: {
      status: PlaceStatus.VERIFIED,
      taggedByAdmin: false,
      type: 'minuman',
      dingin: true,
      hangat: false,
      kuah: false,
      berat: false,
      ringan: true,
      pedas: 0,
      manis: 3,
      gurih: 0,
      mealSarapan: false,
      mealSiang: true,
      mealMalam: false,
      mealCamilan: true,
      priceMin: 8000,
      priceMax: 18000,
    },
    create: {
      id: 'place-es-puter-pak-min',
      name: 'Es Puter Pak Min',
      address: 'Jl. Manyar Kertoarjo V No. 35',
      city: 'Surabaya',
      lat: -7.2845,
      lng: 112.7634,
      type: 'minuman',
      status: PlaceStatus.VERIFIED,
      source: PlaceSource.GOOGLE_PLACES,
      taggedByAdmin: false,
      dingin: true,
      hangat: false,
      kuah: false,
      berat: false,
      ringan: true,
      pedas: 0,
      manis: 3,
      gurih: 0,
      mealSarapan: false,
      mealSiang: true,
      mealMalam: false,
      mealCamilan: true,
      priceMin: 8000,
      priceMax: 18000,
      ratingAvg: 4.5,
      ratingCount: 95,
      photos: {
        create: [
          { url: 'https://images.unsplash.com/photo-1563805042-7684c019e1cb' },
          { url: 'https://images.unsplash.com/photo-1501443762994-82bd5dace89a' },
        ],
      },
    },
  });

  // 4. Seed 12 Menunggu Verifikasi (5 Pengguna/MANUAL, 7 Google Places)
  const pendingPlaceData = [
    { name: 'Bancaan Seafood Alun-Alun', address: 'Alun-alun Sidoarjo', city: 'Sidoarjo', source: PlaceSource.GOOGLE_PLACES, taggedByAdmin: false },
    { name: 'Warung Pecel Bu Sri', address: 'Jl. Wonokromo, Surabaya', city: 'Surabaya', source: PlaceSource.MANUAL, taggedByAdmin: true },
    { name: 'Sop Janda Suroboyo', address: 'Alun-alun Sidoarjo', city: 'Sidoarjo', source: PlaceSource.GOOGLE_PLACES, taggedByAdmin: false },
    { name: 'Sate Klopo Ondomohen', address: 'Jl. Walikota Mustajab No. 36', city: 'Surabaya', source: PlaceSource.GOOGLE_PLACES, taggedByAdmin: false },
    { name: 'Bebek Sinjay Ahmad Yani', address: 'Jl. Ahmad Yani No. 12', city: 'Surabaya', source: PlaceSource.GOOGLE_PLACES, taggedByAdmin: true },
    { name: 'Tahu Campur Telungagung', address: 'Jl. Kalasan No. 18', city: 'Surabaya', source: PlaceSource.MANUAL, taggedByAdmin: false },
    { name: 'Lontong Kupang Bu Siti', address: 'Jl. Raya Porong, Sidoarjo', city: 'Sidoarjo', source: PlaceSource.MANUAL, taggedByAdmin: true },
    { name: 'Nasi Bebek Sayang Anak', address: 'Jl. Veteran No. 45', city: 'Gresik', source: PlaceSource.MANUAL, taggedByAdmin: false },
    { name: 'Depot Bu Rudy Dharmahusada', address: 'Jl. Dharmahusada No. 140', city: 'Surabaya', source: PlaceSource.GOOGLE_PLACES, taggedByAdmin: true },
    { name: 'Mie Mapan Rungkut', address: 'Jl. Rungkut Madya No. 88', city: 'Surabaya', source: PlaceSource.GOOGLE_PLACES, taggedByAdmin: false },
    { name: 'Soto Ayam Cak To Undaan', address: 'Jl. Undaan Wetan No. 10', city: 'Surabaya', source: PlaceSource.GOOGLE_PLACES, taggedByAdmin: true },
    { name: 'Es Coklat Tambah Umur', address: 'Jl. Simokerto No. 42', city: 'Surabaya', source: PlaceSource.MANUAL, taggedByAdmin: false },
  ];

  // Delete older pending mock places
  await prisma.place.deleteMany({
    where: { id: { startsWith: 'mock-pending-' } },
  });

  for (let i = 0; i < pendingPlaceData.length; i++) {
    const item = pendingPlaceData[i];
    await prisma.place.create({
      data: {
        id: `mock-pending-${i + 1}`,
        name: item.name,
        address: item.address,
        city: item.city,
        lat: -7.25 + i * 0.01,
        lng: 112.75 + i * 0.01,
        type: 'makanan_berat',
        status: PlaceStatus.PENDING,
        source: item.source,
        taggedByAdmin: item.taggedByAdmin,
        priceMin: 10000,
        priceMax: 30000,
      },
    });
  }

  // 5. Ensure exactly 31 places with status: VERIFIED and taggedByAdmin: false
  // First, set all other places to taggedByAdmin: true
  await prisma.place.updateMany({
    where: {
      NOT: { id: 'place-es-puter-pak-min' },
      status: PlaceStatus.VERIFIED,
    },
    data: { taggedByAdmin: true },
  });

  // Pick 30 existing verified places to be taggedByAdmin: false
  const verifiedPlaces = await prisma.place.findMany({
    where: {
      status: PlaceStatus.VERIFIED,
      NOT: { id: 'place-es-puter-pak-min' },
    },
    take: 30,
  });

  for (const vp of verifiedPlaces) {
    await prisma.place.update({
      where: { id: vp.id },
      data: { taggedByAdmin: false },
    });
  }

  // 6. Seed Reports (4 OPEN, 9 RESOLVED matching PDF Page 4)
  await prisma.$executeRawUnsafe('ALTER TABLE reports DROP CONSTRAINT IF EXISTS reports_place_fk');
  await prisma.$executeRawUnsafe('ALTER TABLE reports DROP CONSTRAINT IF EXISTS reports_review_fk');

  await prisma.report.deleteMany({});
  await prisma.review.deleteMany({
    where: { id: { startsWith: 'mock-rev-' } },
  });

  // Create reviews for reports
  const rev1 = await prisma.review.create({
    data: {
      id: 'mock-rev-1',
      userId: userDika.id,
      placeId: rawonSetan.id,
      rating: 2,
      comment: 'Isi ulasan berisi kata kasar dan tidak membahas makanan.',
    },
  });

  const rev2 = await prisma.review.create({
    data: {
      id: 'mock-rev-2',
      userId: userSari.id,
      placeId: esPuter.id,
      rating: 1,
      comment: 'Promosi tempat lain, kunjungi akun saya.',
    },
  });

  const rev3 = await prisma.review.create({
    data: {
      id: 'mock-rev-3',
      userId: userBudi.id,
      placeId: lontongBalap.id,
      rating: 2,
      comment: 'Tempat tutup permanen tapi masih dibilang buka.',
    },
  });

  const rev4 = await prisma.review.create({
    data: {
      id: 'mock-rev-4',
      userId: userRian.id,
      placeId: nasiKrawu.id,
      rating: 1,
      comment: 'Akun bot promosi pinjaman online berulang.',
    },
  });

  // 4 OPEN reports
  await prisma.report.create({
    data: {
      reporterId: userDika.id,
      targetId: rev1.id,
      targetType: ReportTargetType.REVIEW,
      reason: 'Konten tidak pantas (2 laporan)',
      status: ReportStatus.OPEN,
    },
  });

  await prisma.report.create({
    data: {
      reporterId: userSari.id,
      targetId: rev2.id,
      targetType: ReportTargetType.REVIEW,
      reason: 'Spam (1 laporan)',
      status: ReportStatus.OPEN,
    },
  });

  await prisma.report.create({
    data: {
      reporterId: userBudi.id,
      targetId: rev3.id,
      targetType: ReportTargetType.REVIEW,
      reason: 'Informasi salah (1 laporan)',
      status: ReportStatus.OPEN,
    },
  });

  await prisma.report.create({
    data: {
      reporterId: userRian.id,
      targetId: rev4.id,
      targetType: ReportTargetType.REVIEW,
      reason: 'Spam / Iklan (3 laporan)',
      status: ReportStatus.OPEN,
    },
  });

  // 9 RESOLVED reports
  for (let i = 1; i <= 9; i++) {
    await prisma.report.create({
      data: {
        reporterId: userBudi.id,
        targetId: rawonSetan.id,
        targetType: ReportTargetType.PLACE,
        reason: `Laporan selesai #${i} - Ulasan sudah dimoderasi`,
        status: ReportStatus.RESOLVED,
      },
    });
  }

  console.log('✅ Mock data seeded successfully!');
  console.log('  Pending places:', await prisma.place.count({ where: { status: PlaceStatus.PENDING } }));
  console.log('  Untagged places:', await prisma.place.count({ where: { status: PlaceStatus.VERIFIED, taggedByAdmin: false } }));
  console.log('  Open reports:', await prisma.report.count({ where: { status: ReportStatus.OPEN } }));
  console.log('  Resolved reports:', await prisma.report.count({ where: { status: ReportStatus.RESOLVED } }));
}

main()
  .catch((e) => {
    console.error('Seed error:', e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());
