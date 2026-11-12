import bcrypt from 'bcryptjs';
import crypto from 'crypto';
import jwt, { SignOptions } from 'jsonwebtoken';
import { Role, User } from '@prisma/client';
// CATATAN: sesuaikan nama export jika di config/database.ts bukan "prisma"
import { prisma } from '../../config/database';
import { env } from '../../config/env';

export class HttpError extends Error {
  constructor(public status: number, public code: string, message: string) {
    super(message);
  }
}

const BCRYPT_ROUNDS = 10;

const hashToken = (token: string): string =>
  crypto.createHash('sha256').update(token).digest('hex');

/** Mengubah '15m', '30d', dst. menjadi milidetik. */
function durationToMs(value: string): number {
  const m = /^(\d+)\s*([smhd])$/.exec(value.trim());
  if (!m) return 30 * 24 * 60 * 60 * 1000;
  const unit = { s: 1000, m: 60_000, h: 3_600_000, d: 86_400_000 }[m[2] as 's' | 'm' | 'h' | 'd'];
  return Number(m[1]) * unit;
}

export const toPublicUser = (u: User) => ({
  id: u.id,
  name: u.name,
  email: u.email,
  role: u.role,
  photoUrl: u.photoUrl,
  spiceLevel: u.spiceLevel,
  halalOnly: u.halalOnly,
  budgetMin: u.budgetMin,
  budgetMax: u.budgetMax,
  notificationsEnabled: u.notificationsEnabled,
  createdAt: u.createdAt,
});

function signAccessToken(user: { id: string; role: Role }): string {
  return jwt.sign({ sub: user.id, role: user.role }, env.JWT_SECRET, {
    expiresIn: env.JWT_ACCESS_EXPIRES_IN,
  } as SignOptions);
}

async function issueTokens(user: { id: string; role: Role }) {
  const accessToken = signAccessToken(user);
  const refreshToken = crypto.randomBytes(48).toString('hex');
  await prisma.refreshToken.create({
    data: {
      userId: user.id,
      tokenHash: hashToken(refreshToken), // hanya hash yang disimpan di database
      expiresAt: new Date(Date.now() + durationToMs(env.JWT_REFRESH_EXPIRES_IN)),
    },
  });
  return { accessToken, refreshToken };
}

export async function register(input: { name: string; email: string; password: string }) {
  const existing = await prisma.user.findUnique({ where: { email: input.email } });
  if (existing) throw new HttpError(409, 'EMAIL_TAKEN', 'Email sudah terdaftar');

  const passwordHash = await bcrypt.hash(input.password, BCRYPT_ROUNDS);
  const user = await prisma.user.create({
    data: { name: input.name, email: input.email, passwordHash },
  });
  const tokens = await issueTokens(user);
  return { user: toPublicUser(user), ...tokens };
}

export async function login(input: { email: string; password: string }) {
  const user = await prisma.user.findUnique({ where: { email: input.email } });
  // Pesan sama untuk email salah dan password salah (tidak membocorkan akun mana yang ada)
  const ok = user ? await bcrypt.compare(input.password, user.passwordHash) : false;
  if (!user || !ok) throw new HttpError(401, 'INVALID_CREDENTIALS', 'Email atau password salah');

  const tokens = await issueTokens(user);
  return { user: toPublicUser(user), ...tokens };
}

/** Refresh token dirotasi: token lama dicabut, token baru diterbitkan. */
export async function refresh(refreshToken: string) {
  const tokenHash = hashToken(refreshToken);
  const stored = await prisma.refreshToken.findUnique({ where: { tokenHash } });

  if (!stored || stored.revokedAt || stored.expiresAt < new Date()) {
    throw new HttpError(401, 'REFRESH_TOKEN_INVALID', 'Refresh token tidak valid atau kedaluwarsa');
  }

  const user = await prisma.user.findUnique({ where: { id: stored.userId } });
  if (!user) throw new HttpError(401, 'REFRESH_TOKEN_INVALID', 'Pengguna tidak ditemukan');

  await prisma.refreshToken.update({ where: { id: stored.id }, data: { revokedAt: new Date() } });
  const tokens = await issueTokens(user);
  return { user: toPublicUser(user), ...tokens };
}

export async function logout(refreshToken: string) {
  await prisma.refreshToken.updateMany({
    where: { tokenHash: hashToken(refreshToken), revokedAt: null },
    data: { revokedAt: new Date() },
  });
}

export async function getMe(userId: string) {
  const user = await prisma.user.findUnique({ where: { id: userId } });
  if (!user) throw new HttpError(404, 'USER_NOT_FOUND', 'Pengguna tidak ditemukan');
  return toPublicUser(user);
}
