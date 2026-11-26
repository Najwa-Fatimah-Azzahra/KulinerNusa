import { prisma } from '../../config/database';
import { HttpError }  from '../auth/auth.service';
import { PatchProfileInput, PreferencesInput } from './users.schemas';

// ── Helpers ───────────────────────────────────────────────────────────

/** Konversi objek tagKey→weight menjadi array upsert Prisma. */
function toUpsertOps(userId: string, weights: Record<string, number>) {
  return Object.entries(weights).map(([tagKey, weight]) => ({
    where:  { userId_tagKey: { userId, tagKey } },
    update: { weight },
    create: { userId, tagKey, weight },
  }));
}

/**
 * Membangun bobot profil selera awal dari preferensi onboarding.
 * Fungsi murni (pure function) — mudah diuji tanpa database.
 *
 * Tag yang dihasilkan:
 *  - `pedas`      : 0 → 0.0 | 1 → 0.33 | 2 → 0.67 | 3 → 1.0
 *  - `halal`      : halalOnly → 1.0, else 0.3
 *  - setiap item cuisines → 0.8
 *  - `murah`/`sedang`/`mahal` berdasarkan rata-rata budget
 */
export function buildInitialWeights(prefs: PreferencesInput): Record<string, number> {
  const w: Record<string, number> = {};

  // Spice level
  const spiceWeights = [0.0, 0.33, 0.67, 1.0] as const;
  w['pedas'] = spiceWeights[prefs.spiceLevel];

  // Halal
  w['halal'] = prefs.halalOnly ? 1.0 : 0.3;

  // Cuisine favorites
  for (const c of prefs.cuisines) {
    w[c] = 0.8;
  }

  // Budget
  const midBudget = (prefs.budgetMin + prefs.budgetMax) / 2;
  if (midBudget < 20_000) {
    w['murah']  = 0.9;
    w['sedang'] = 0.3;
    w['mahal']  = 0.0;
  } else if (midBudget < 50_000) {
    w['murah']  = 0.3;
    w['sedang'] = 0.9;
    w['mahal']  = 0.3;
  } else {
    w['murah']  = 0.0;
    w['sedang'] = 0.4;
    w['mahal']  = 0.9;
  }

  return w;
}

// ── Service functions ─────────────────────────────────────────────────

/** GET /users/me */
export async function getMe(userId: string) {
  const user = await prisma.user.findUnique({
    where: { id: userId },
    include: {
      cuisinePrefs:  true,
      tasteProfile:  { orderBy: { weight: 'desc' } },
    },
  });
  if (!user) throw new HttpError(404, 'USER_NOT_FOUND', 'Pengguna tidak ditemukan');

  const { passwordHash, ...rest } = user;
  void passwordHash;
  return rest;
}

/** PATCH /users/me — update nama / preferensi notifikasi / foto */
export async function patchProfile(userId: string, input: PatchProfileInput) {
  const updated = await prisma.user.update({
    where: { id: userId },
    data:  input,
    include: { cuisinePrefs: true, tasteProfile: { orderBy: { weight: 'desc' } } },
  });
  const { passwordHash, ...rest } = updated;
  void passwordHash;
  return rest;
}

/**
 * PUT /users/me/preferences
 * Simpan preferensi + bentuk taste profile awal.
 */
export async function savePreferences(userId: string, input: PreferencesInput) {
  const weights = buildInitialWeights(input);

  await prisma.$transaction([
    // 1. Update kolom preferensi di tabel User
    prisma.user.update({
      where: { id: userId },
      data: {
        spiceLevel: input.spiceLevel,
        halalOnly:  input.halalOnly,
        budgetMin:  input.budgetMin,
        budgetMax:  input.budgetMax,
      },
    }),
    // 2. Hapus preferensi masakan lama, sisipkan yang baru
    prisma.userCuisinePref.deleteMany({ where: { userId } }),
    prisma.userCuisinePref.createMany({
      data: input.cuisines.map((cuisine) => ({ userId, cuisine })),
    }),
    // Upsert dijalankan di luar transaksi karena tidak bisa di-batch
  ]);

  // Hapus tag profil selera lama agar masakan favorit selalu sinkron dengan pilihan onboarding terbaru
  await prisma.tasteProfile.deleteMany({ where: { userId } });
  const ops = toUpsertOps(userId, weights);
  for (const op of ops) {
    await prisma.tasteProfile.upsert(op);
  }

  return getMe(userId);
}

/**
 * POST /users/me/taste-profile/reset
 * Hapus semua bobot → default fresh start.
 */
export async function resetTasteProfile(userId: string) {
  await prisma.tasteProfile.deleteMany({ where: { userId } });
  return { message: 'Profil selera berhasil direset' };
}

/**
 * GET /users/me/taste-profile
 * Mengambil ringkasan visualisasi selera untuk layar 'Seleraku'.
 */
export async function getTasteProfile(userId: string) {
  const user = await prisma.user.findUnique({
    where: { id: userId },
    include: {
      tasteProfile: { orderBy: { weight: 'desc' } },
      cuisinePrefs: true,
    },
  });
  if (!user) throw new HttpError(404, 'USER_NOT_FOUND', 'Pengguna tidak ditemukan');

  const profileMap: Record<string, number> = {};
  for (const t of user.tasteProfile) {
    profileMap[t.tagKey] = t.weight;
  }

  const pedas = profileMap['pedas'] ?? (user.spiceLevel ? user.spiceLevel / 3 : 0.33);
  const kuah = profileMap['kuah'] ?? 0.5;
  const manis = profileMap['manis'] ?? 0.5;
  const gurih = profileMap['gurih'] ?? 0.7;

  const systemTags = new Set(['pedas', 'kuah', 'manis', 'gurih', 'halal', 'murah', 'sedang', 'mahal', 'hangat', 'dingin', 'berat', 'ringan']);
  let topCuisines = user.tasteProfile
    .filter((t) => !systemTags.has(t.tagKey.toLowerCase()))
    .map((t) => ({ name: t.tagKey, weight: t.weight }))
    .slice(0, 10);

  // Fallback/sinkronisasi jika tasteProfile kosong namun cuisinePrefs ada dari onboarding
  if (topCuisines.length === 0 && user.cuisinePrefs.length > 0) {
    topCuisines = user.cuisinePrefs.map((c) => ({ name: c.cuisine, weight: 0.8 }));
  }

  return {
    attributes: {
      pedas: Math.round(pedas * 100) / 100,
      kuah: Math.round(kuah * 100) / 100,
      manis: Math.round(manis * 100) / 100,
      gurih: Math.round(gurih * 100) / 100,
    },
    topCuisines,
    allTags: user.tasteProfile,
  };
}

/**
 * DELETE /users/me
 * Hapus akun + semua relasi (Cascade di schema).
 */
export async function deleteAccount(userId: string) {
  await prisma.user.delete({ where: { id: userId } });
}

