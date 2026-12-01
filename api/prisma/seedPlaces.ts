import fs from 'fs';
import path from 'path';
import { PlaceSource, PlaceStatus, PlaceType, PrismaClient } from '@prisma/client';

const VALID_CITIES = new Set(['Surabaya', 'Sidoarjo', 'Gresik']);
const VALID_TYPES = new Set<string>(['makanan_berat', 'camilan', 'minuman']);

export interface SeedPlacesOptions {
  statusOverride?: PlaceStatus;
  csvPath?: string;
}

export interface SeedPlacesSummary {
  totalRead: number;
  added: number;
  skippedDuplicate: number;
  invalid: Array<{ line: number; reason: string }>;
  perCity: Record<string, number>;
  exampleNoteCount: number;
}

function parseCsvLine(line: string): string[] {
  const result: string[] = [];
  let current = '';
  let inQuotes = false;

  for (let i = 0; i < line.length; i++) {
    const ch = line[i];
    if (ch === '"') {
      if (inQuotes && line[i + 1] === '"') {
        current += '"';
        i++;
      } else {
        inQuotes = !inQuotes;
      }
    } else if (ch === ',' && !inQuotes) {
      result.push(current.trim());
      current = '';
    } else {
      current += ch;
    }
  }
  result.push(current.trim());
  return result;
}

function toBool(val: string): boolean {
  return val.trim().toLowerCase() === 'ya';
}

function toIntClamped(val: string, min: number, max: number, fallback = 0): number {
  const n = parseInt(val.trim(), 10);
  if (Number.isNaN(n)) return fallback;
  return Math.max(min, Math.min(max, n));
}

function toStringArray(val: string): string[] {
  if (!val.trim()) return [];
  return val
    .split(',')
    .map((s) => s.trim())
    .filter((s) => s.length > 0);
}

function haversineMeters(lat1: number, lng1: number, lat2: number, lng2: number): number {
  const R = 6371000;
  const dLat = ((lat2 - lat1) * Math.PI) / 180;
  const dLng = ((lng2 - lng1) * Math.PI) / 180;
  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos((lat1 * Math.PI) / 180) *
      Math.cos((lat2 * Math.PI) / 180) *
      Math.sin(dLng / 2) ** 2;
  return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

function parseStatus(raw: string, override?: PlaceStatus): PlaceStatus {
  if (override) return override;
  const s = raw.trim().toUpperCase();
  if (s === 'VERIFIED') return PlaceStatus.VERIFIED;
  if (s === 'REJECTED') return PlaceStatus.REJECTED;
  return PlaceStatus.PENDING;
}

function resolveCsvPath(customPath?: string): string {
  if (customPath && fs.existsSync(customPath)) return customPath;
  const candidates = [
    path.resolve(__dirname, '../../data/Data_Tempat_KulinerNusa.csv'),
    path.resolve(process.cwd(), '../data/Data_Tempat_KulinerNusa.csv'),
    path.resolve(process.cwd(), 'data/Data_Tempat_KulinerNusa.csv'),
  ];
  for (const p of candidates) {
    if (fs.existsSync(p)) return p;
  }
  throw new Error(`File CSV tidak ditemukan. Dicek di: ${candidates.join(', ')}`);
}

export async function seedPlacesFromCsv(
  prisma: PrismaClient,
  options: SeedPlacesOptions = {},
): Promise<SeedPlacesSummary> {
  const csvPath = resolveCsvPath(options.csvPath);
  const rawContent = fs.readFileSync(csvPath, 'utf-8').replace(/^\uFEFF/, '');
  const lines = rawContent.split(/\r?\n/).filter((l) => l.trim().length > 0);

  const summary: SeedPlacesSummary = {
    totalRead: Math.max(0, lines.length - 1),
    added: 0,
    skippedDuplicate: 0,
    invalid: [],
    perCity: { Surabaya: 0, Sidoarjo: 0, Gresik: 0 },
    exampleNoteCount: 0,
  };

  for (let i = 1; i < lines.length; i++) {
    const lineNo = i + 1;
    const cols = parseCsvLine(lines[i]);

    const name = (cols[0] ?? '').trim();
    const address = (cols[1] ?? '').trim();
    const city = (cols[2] ?? '').trim();
    const lat = parseFloat((cols[3] ?? '').trim());
    const lng = parseFloat((cols[4] ?? '').trim());
    const rawType = (cols[5] ?? '').trim();
    const cuisine = toStringArray(cols[6] ?? '');
    const signatureMenu = toStringArray(cols[7] ?? '');
    const priceMin = Number((cols[8] ?? '').trim());
    const priceMax = Number((cols[9] ?? '').trim());
    const openTime = (cols[23] ?? '').trim() || null;
    const closeTime = (cols[24] ?? '').trim() || null;
    const closedDays = toStringArray(cols[25] ?? '');
    const photoUrl = (cols[26] ?? '').trim();
    const status = parseStatus(cols[27] ?? '', options.statusOverride);
    const notes = (cols[28] ?? '').trim();

    if (notes.toLowerCase().includes('data contoh')) {
      summary.exampleNoteCount++;
    }

    const errors: string[] = [];
    if (!name) errors.push('nama kosong');
    if (!city) errors.push('kota kosong');
    else if (!VALID_CITIES.has(city)) errors.push(`kota tidak valid (${city})`);
    if (Number.isNaN(lat) || lat < -8.0 || lat > -6.5) errors.push(`latitude di luar rentang (${cols[3] ?? ''})`);
    if (Number.isNaN(lng) || lng < 112.0 || lng > 113.5) errors.push(`longitude di luar rentang (${cols[4] ?? ''})`);
    if (!Number.isFinite(priceMin) || !Number.isFinite(priceMax) || priceMin > priceMax) {
      errors.push(`harga tidak valid (${cols[8] ?? ''}-${cols[9] ?? ''})`);
    }
    if (!VALID_TYPES.has(rawType)) errors.push(`tipe tidak valid (${rawType})`);

    if (errors.length > 0) {
      summary.invalid.push({ line: lineNo, reason: errors.join('; ') });
      continue;
    }

    const existingSameNameCity = await prisma.place.findMany({
      where: {
        name: { equals: name, mode: 'insensitive' },
        city,
      },
      select: { id: true, lat: true, lng: true },
    });

    const isDup = existingSameNameCity.some((p) => haversineMeters(lat, lng, p.lat, p.lng) < 100);
    if (isDup) {
      summary.skippedDuplicate++;
      continue;
    }

    await prisma.place.create({
      data: {
        name,
        address,
        city,
        lat,
        lng,
        type: rawType as PlaceType,
        cuisine,
        signatureMenu,
        priceMin: Math.round(priceMin),
        priceMax: Math.round(priceMax),
        halal: toBool(cols[10] ?? ''),
        kuah: toBool(cols[11] ?? ''),
        dingin: toBool(cols[12] ?? ''),
        hangat: toBool(cols[13] ?? ''),
        berat: toBool(cols[14] ?? ''),
        ringan: toBool(cols[15] ?? ''),
        pedas: toIntClamped(cols[16] ?? '', 0, 3),
        manis: toIntClamped(cols[17] ?? '', 0, 3),
        gurih: toIntClamped(cols[18] ?? '', 0, 3),
        mealSarapan: toBool(cols[19] ?? ''),
        mealSiang: toBool(cols[20] ?? ''),
        mealMalam: toBool(cols[21] ?? ''),
        mealCamilan: toBool(cols[22] ?? ''),
        openTime,
        closeTime,
        closedDays,
        status,
        source: PlaceSource.CSV_SEED,
        taggedByAdmin: false,
        ...(photoUrl ? { photos: { create: [{ url: photoUrl }] } } : {}),
      },
    });

    summary.added++;
    summary.perCity[city] = (summary.perCity[city] ?? 0) + 1;
  }

  return summary;
}

export function printSeedPlacesSummary(summary: SeedPlacesSummary): void {
  console.log('\n=== Ringkasan Seed Places ===');
  console.log(`Total baris dibaca    : ${summary.totalRead}`);
  console.log(`Ditambahkan           : ${summary.added}`);
  console.log(`Dilewati (duplikat)   : ${summary.skippedDuplicate}`);
  console.log(`Tidak valid           : ${summary.invalid.length}`);
  console.log(
    `Per kota (ditambah)   : Surabaya=${summary.perCity.Surabaya ?? 0}, Sidoarjo=${summary.perCity.Sidoarjo ?? 0}, Gresik=${summary.perCity.Gresik ?? 0}`,
  );
  console.log(`Baris "Data contoh"   : ${summary.exampleNoteCount}`);
  if (summary.invalid.length > 0) {
    console.warn('Daftar baris tidak valid:');
    for (const item of summary.invalid) {
      console.warn(`  - Baris ${item.line}: ${item.reason}`);
    }
  }
}
