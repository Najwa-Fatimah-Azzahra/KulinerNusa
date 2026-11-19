import fs from 'fs';
import path from 'path';
import { PlaceStatus, PlaceType, PlaceSource } from '@prisma/client';
import { prisma } from '../../config/database';

/** Mem-parsing satu baris CSV yang mungkin mengandung tanda kutip dan koma di dalamnya */
export function parseCsvLine(line: string): string[] {
  const values: string[] = [];
  let current = '';
  let inQuotes = false;

  for (let i = 0; i < line.length; i++) {
    const char = line[i];
    if (char === '"') {
      if (inQuotes && line[i + 1] === '"') {
        current += '"';
        i++; // skip escaped quote
      } else {
        inQuotes = !inQuotes;
      }
    } else if (char === ',' && !inQuotes) {
      values.push(current.trim());
      current = '';
    } else {
      current += char;
    }
  }
  values.push(current.trim());
  return values;
}

const toBool = (val?: string): boolean => {
  if (!val) return false;
  const s = val.trim().toLowerCase();
  return s === 'ya' || s === 'true' || s === '1';
};

const toInt = (val?: string, def = 0): number => {
  if (!val) return def;
  const n = parseInt(val.replace(/[^\d-]/g, ''), 10);
  return isNaN(n) ? def : n;
};

const toFloat = (val?: string, def = 0): number => {
  if (!val) return def;
  const n = parseFloat(val.trim());
  return isNaN(n) ? def : n;
};

const toList = (val?: string): string[] => {
  if (!val) return [];
  return val
    .split(',')
    .map((s) => s.trim().toLowerCase().replace(/\s+/g, '_'))
    .filter(Boolean);
};

const toListOriginalCase = (val?: string): string[] => {
  if (!val) return [];
  return val
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean);
};

export async function importPlacesCsv(filePath?: string) {
  const targetPath =
    filePath ??
    path.resolve(process.cwd(), '../data/Data_Tempat_KulinerNusa_Terisi.csv');

  if (!fs.existsSync(targetPath)) {
    throw new Error(`File CSV tidak ditemukan di: ${targetPath}`);
  }

  const content = fs.readFileSync(targetPath, 'utf-8');
  const lines = content
    .split(/\r?\n/)
    .map((l) => l.trim())
    .filter(Boolean);

  if (lines.length <= 1) {
    return { total: 0, imported: 0, updated: 0, errors: [] };
  }

  // Header ada di baris 0
  let imported = 0;
  let updated = 0;
  const errors: string[] = [];

  for (let idx = 1; idx < lines.length; idx++) {
    const row = parseCsvLine(lines[idx]);
    if (row.length < 5) continue;

    try {
      const [
        nama,
        alamat,
        kota,
        latStr,
        lngStr,
        tipeStr,
        jenisMasakanStr,
        menuAndalanStr,
        hargaMinStr,
        hargaMaksStr,
        halalStr,
        berkuahStr,
        dinginStr,
        hangatStr,
        beratStr,
        ringanStr,
        pedasStr,
        manisStr,
        gurihStr,
        sarapanStr,
        siangStr,
        malamStr,
        camilanStr,
        jamBuka,
        jamTutup,
        hariTutup,
        _foto,
        _statusVerifikasi,
        catatan,
      ] = row;

      if (!nama || !kota) {
        errors.push(`Baris ${idx + 1}: Nama tempat atau kota kosong`);
        continue;
      }

      // Validasi tipe
      let type: PlaceType = PlaceType.makanan_berat;
      const lowerTipe = (tipeStr ?? '').toLowerCase().trim();
      if (lowerTipe === 'camilan') type = PlaceType.camilan;
      else if (lowerTipe === 'minuman') type = PlaceType.minuman;

      const placeData = {
        name: nama,
        address: alamat ?? kota,
        city: kota,
        lat: toFloat(latStr),
        lng: toFloat(lngStr),
        type,
        cuisine: toList(jenisMasakanStr),
        signatureMenu: toListOriginalCase(menuAndalanStr),
        priceMin: toInt(hargaMinStr, 10000),
        priceMax: toInt(hargaMaksStr, 50000),
        halal: toBool(halalStr),
        kuah: toBool(berkuahStr),
        dingin: toBool(dinginStr),
        hangat: toBool(hangatStr),
        berat: toBool(beratStr),
        ringan: toBool(ringanStr),
        pedas: Math.min(3, Math.max(0, toInt(pedasStr, 0))),
        manis: Math.min(3, Math.max(0, toInt(manisStr, 0))),
        gurih: Math.min(3, Math.max(0, toInt(gurihStr, 0))),
        mealSarapan: toBool(sarapanStr),
        mealSiang: toBool(siangStr),
        mealMalam: toBool(malamStr),
        mealCamilan: toBool(camilanStr),
        openTime: jamBuka?.trim() || null,
        closeTime: jamTutup?.trim() || null,
        closedDays: toList(hariTutup),
        description: catatan || null,
        status: PlaceStatus.VERIFIED, // CSV resmi kita mark VERIFIED agar langsung tampil di aplikasi
        source: PlaceSource.CSV_SEED,
      };

      // Idempotent upsert: periksa tempat dengan nama & kota yang sama
      const existing = await prisma.place.findFirst({
        where: { name: nama, city: kota },
      });

      if (existing) {
        await prisma.place.update({
          where: { id: existing.id },
          data: placeData,
        });
        updated++;
      } else {
        await prisma.place.create({
          data: placeData,
        });
        imported++;
      }
    } catch (e: any) {
      errors.push(`Baris ${idx + 1}: ${e.message}`);
    }
  }

  return {
    total: lines.length - 1,
    imported,
    updated,
    errors,
  };
}
