import { PrismaClient, ReviewStatus } from '@prisma/client';
import bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

const REVIEWER_PROFILES = [
  { name: 'Raka Pratama', email: 'raka.pratama@kulinernusa.com' },
  { name: 'Dina Kartika', email: 'dina.kartika@kulinernusa.com' },
  { name: 'Bima Nugroho', email: 'bima.nugroho@kulinernusa.com' },
  { name: 'Salsa Putri', email: 'salsa.putri@kulinernusa.com' },
  { name: 'Fajar Hidayat', email: 'fajar.hidayat@kulinernusa.com' },
  { name: 'Tari Maharani', email: 'tari.maharani@kulinernusa.com' },
  { name: 'Dimas Saputra', email: 'dimas.saputra@kulinernusa.com' },
  { name: 'Alya Azzahra', email: 'alya.azzahra@kulinernusa.com' },
  { name: 'Reza Mahendra', email: 'reza.mahendra@kulinernusa.com' },
  { name: 'Nadia Kusuma', email: 'nadia.kusuma@kulinernusa.com' },
  { name: 'Bagas Wijaya', email: 'bagas.wijaya@kulinernusa.com' },
  { name: 'Vina Permata', email: 'vina.permata@kulinernusa.com' },
  { name: 'Yoga Prakoso', email: 'yoga.prakoso@kulinernusa.com' },
  { name: 'Putri Melati', email: 'putri.melati@kulinernusa.com' },
  { name: 'Kevin Santoso', email: 'kevin.santoso@kulinernusa.com' },
];

interface ReviewTemplate {
  rating: number;
  buildComment: (placeName: string, city: string) => string;
}

const REVIEW_POOL: ReviewTemplate[] = [
  {
    rating: 5,
    buildComment: (name) =>
      `Pelayanannya ramah dan cepat banget! Pesan di ${name} nggak perlu nunggu lama, langsung disajikan hangat.`,
  },
  {
    rating: 5,
    buildComment: (name) =>
      `Porsinya mantap dan bikin kenyang. Buat makan siang di ${name} beneran worth it dengan lauk yang melimpah.`,
  },
  {
    rating: 5,
    buildComment: (name) =>
      `Bumbunya meresap dan rasanya konsisten dari dulu. ${name} selalu jadi andalan kalau lagi pengen makan enak.`,
  },
  {
    rating: 4,
    buildComment: (name) =>
      `Rasanya enak dan tempatnya bersih. Pas jam makan siang ${name} agak rame, tapi antreannya tetap tertib dan cepat.`,
  },
  {
    rating: 5,
    buildComment: (name, city) =>
      `Harganya ramah di kantong tapi kualitas rasanya juara. Salah satu spot favorit di ${city}, wajib coba ${name}!`,
  },
  {
    rating: 4,
    buildComment: (name) =>
      `Porsinya pas buat makan sore atau malam. Sambalnya nendang dan pelayanannya juga sopan.`,
  },
  {
    rating: 5,
    buildComment: (name) =>
      `Suasana di ${name} nyaman buat makan bareng keluarga atau teman. Mejanya bersih dan penyajiannya rapi.`,
  },
  {
    rating: 4,
    buildComment: (name) =>
      `Menu di ${name} variatif dan harganya masih masuk akal. Parkir motor juga lumayan gampang.`,
  },
  {
    rating: 3,
    buildComment: (name) =>
      `Rasa makanannya oke dan porsinya cukup mengenyangkan, cuma kalau datang pas akhir pekan harus agak sabar nunggu tempat duduk.`,
  },
  {
    rating: 5,
    buildComment: (name) =>
      `Sudah langganan ke ${name} berkali-kali. Stafnya selalu gercep dan ramah, porsinya juga nggak pernah pelit.`,
  },
  {
    rating: 4,
    buildComment: (name) =>
      `Kuah dan bumbunya gurih banget, cocok dimakan pas lagi capek atau cuaca adem. Pasti balik lagi ke ${name}.`,
  },
  {
    rating: 5,
    buildComment: (name) =>
      `Porsi jumbo dengan harga terjangkau! Cocok banget buat anak kos atau pekerja sekitar yang cari makan kenyang.`,
  },
  {
    rating: 4,
    buildComment: (name) =>
      `Pertama kali coba ${name} langsung suka. Penyajiannya higienis dan porsinya pas, nggak bikin eneg.`,
  },
  {
    rating: 5,
    buildComment: (name) =>
      `Pelayanan super cepat walaupun lagi ramai. Rasa khasnya di ${name} dapet banget, rekomendasi banget pokoknya.`,
  },
  {
    rating: 4,
    buildComment: (name) =>
      `Tempatnya enak buat santai sebentar sambil makan. Harga sesuai sama rasa dan porsi yang didapat.`,
  },
];

const PHOTO_BY_TYPE: Record<string, string[]> = {
  makanan_berat: [
    '/uploads/reviews/seed_makanan_berat.jpg',
    '/uploads/reviews/seed_default.jpg',
  ],
  camilan: [
    '/uploads/reviews/seed_camilan.jpg',
    '/uploads/reviews/seed_default.jpg',
  ],
  minuman: [
    '/uploads/reviews/seed_minuman.jpg',
    '/uploads/reviews/seed_default.jpg',
  ],
};

function pickPhotosForPlace(placeType: string, seedIndex: number): string[] {
  const pool = PHOTO_BY_TYPE[placeType] ?? [
    '/uploads/reviews/seed_default.jpg',
    '/uploads/reviews/seed_makanan_berat.jpg',
  ];
  // 1 atau 2 foto per ulasan yang dipilih
  if (seedIndex % 3 === 0) {
    return pool.slice(0, 2);
  }
  return [pool[seedIndex % pool.length]];
}

async function main() {
  const passwordHash = await bcrypt.hash('Password123!', 10);

  const reviewers = [];
  for (const profile of REVIEWER_PROFILES) {
    const user = await prisma.user.upsert({
      where: { email: profile.email },
      update: { name: profile.name },
      create: {
        name: profile.name,
        email: profile.email,
        passwordHash,
      },
      select: { id: true, name: true },
    });
    reviewers.push(user);
  }

  const places = await prisma.place.findMany({
    select: { id: true, name: true, city: true, type: true },
    orderBy: { createdAt: 'asc' },
  });

  console.log(`Menemukan ${places.length} tempat. Mengisi ulasan beragam & foto ulasan...`);

  let totalInserted = 0;
  let totalPhotosInserted = 0;

  for (let i = 0; i < places.length; i++) {
    const place = places[i];
    const targetCount = 8 + (i % 8); // 8 sampai 15 ulasan per tempat (minimal 3 terpenuhi)

    const existing = await prisma.review.findMany({
      where: { placeId: place.id },
      select: { userId: true },
    });
    const existingUserIds = new Set(existing.map((r) => r.userId));

    const toCreate: {
      placeId: string;
      userId: string;
      rating: number;
      comment: string;
      status: ReviewStatus;
      createdAt: Date;
    }[] = [];

    const now = Date.now();
    let needed = Math.max(0, targetCount - existing.length);

    for (let j = 0; j < reviewers.length && needed > 0; j++) {
      const reviewerIdx = (i + j) % reviewers.length;
      const reviewer = reviewers[reviewerIdx];
      if (existingUserIds.has(reviewer.id)) continue;

      const tpl = REVIEW_POOL[(i * 3 + j) % REVIEW_POOL.length];
      const daysAgo = 1 + ((i + j * 4) % 45);
      const hoursOffset = (j * 5) % 24;

      toCreate.push({
        placeId: place.id,
        userId: reviewer.id,
        rating: tpl.rating,
        comment: tpl.buildComment(place.name, place.city),
        status: ReviewStatus.VISIBLE,
        createdAt: new Date(now - daysAgo * 86400000 - hoursOffset * 3600000),
      });
      existingUserIds.add(reviewer.id);
      needed--;
    }

    if (toCreate.length > 0) {
      const res = await prisma.review.createMany({
        data: toCreate,
        skipDuplicates: true,
      });
      totalInserted += res.count;
    }

    const agg = await prisma.review.aggregate({
      where: { placeId: place.id, status: ReviewStatus.VISIBLE },
      _avg: { rating: true },
      _count: { _all: true },
    });

    await prisma.place.update({
      where: { id: place.id },
      data: {
        ratingAvg: Number((agg._avg.rating ?? 0).toFixed(2)),
        ratingCount: agg._count._all,
      },
    });

    // Pastikan minimal 3 ulasan terbaru pada setiap tempat punya foto makanan
    const placeReviews = await prisma.review.findMany({
      where: { placeId: place.id, status: ReviewStatus.VISIBLE },
      orderBy: { createdAt: 'desc' },
      select: { id: true, _count: { select: { photos: true } } },
    });

    const reviewsWithPhotos = placeReviews.filter((r) => r._count.photos > 0).length;
    let photoNeed = Math.max(0, 3 - reviewsWithPhotos);
    const photoRows: { reviewId: string; url: string }[] = [];

    for (let rIdx = 0; rIdx < placeReviews.length && photoNeed > 0; rIdx++) {
      const rev = placeReviews[rIdx];
      if (rev._count.photos > 0) continue;
      // Sebar di beberapa ulasan terbaru (index 0, 1, 3, ...) agar terlihat natural
      const urls = pickPhotosForPlace(place.type, i + rIdx);
      for (const url of urls) {
        photoRows.push({ reviewId: rev.id, url });
      }
      photoNeed--;
    }

    if (photoRows.length > 0) {
      const pRes = await prisma.reviewPhoto.createMany({
        data: photoRows,
      });
      totalPhotosInserted += pRes.count;
    }
  }

  console.log(
    `Selesai! ${totalInserted} ulasan baru & ${totalPhotosInserted} foto ulasan ditambahkan, rating seluruh ${places.length} tempat diperbarui.`,
  );
}

main()
  .catch((err) => {
    console.error('Gagal seeding ulasan:', err);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
