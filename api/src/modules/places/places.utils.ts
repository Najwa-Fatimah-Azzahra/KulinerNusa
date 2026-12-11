/**
 * places.utils.ts — Fungsi perhitungan jarak GPS & status buka/tutup (WIB)
 */

const EARTH_RADIUS_KM = 6371.0;

/** Menghitung jarak garis lurus antara dua titik koordinat (km) dengan Haversine */
export function haversineDistance(
  lat1: number,
  lon1: number,
  lat2: number,
  lon2: number,
): number {
  const toRad = (deg: number) => (deg * Math.PI) / 180.0;
  const dLat = toRad(lat2 - lat1);
  const dLon = toRad(lon2 - lon1);

  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(toRad(lat1)) *
      Math.cos(toRad(lat2)) *
      Math.sin(dLon / 2) *
      Math.sin(dLon / 2);

  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return Number((EARTH_RADIUS_KM * c).toFixed(2));
}

/** Menghitung batas kotak koordinat (bounding box) untuk optimasi query DB */
export function calculateBoundingBox(
  lat: number,
  lng: number,
  radiusKm: number,
) {
  const latDelta = radiusKm / 111.0;
  const lngDelta = radiusKm / (111.0 * Math.cos((lat * Math.PI) / 180.0));

  return {
    minLat: lat - latDelta,
    maxLat: lat + latDelta,
    minLng: lng - lngDelta,
    maxLng: lng + lngDelta,
  };
}

const DAYS_ID = [
  'minggu',
  'senin',
  'selasa',
  'rabu',
  'kamis',
  'jumat',
  'sabtu',
];

/**
 * Mengecek apakah tempat makan sedang buka saat ini.
 * Memperhitungkan:
 *  - Zona waktu Asia/Jakarta (WIB)
 *  - Hari tutup (contoh: ['senin'])
 *  - Jam lewat tengah malam (contoh: buka 18:00 tutup 02:00)
 */
export function isOpenNow(
  openTime?: string | null,
  closeTime?: string | null,
  closedDays: string[] = [],
  currentTime?: Date,
  overrideHour?: number,
): boolean {
  if (!openTime || !closeTime) return false; // jika jam operasional tidak tercatat, jangan anggap buka 24 jam

  // Gunakan waktu saat ini dalam zona Asia/Jakarta
  const now = currentTime ?? new Date();
  const wibString = now.toLocaleString('en-US', { timeZone: 'Asia/Jakarta' });
  const wibDate = new Date(wibString);

  const currentDayName = DAYS_ID[wibDate.getDay()];
  const normalizedClosedDays = closedDays.map((d) => d.trim().toLowerCase());

  if (normalizedClosedDays.includes(currentDayName)) {
    return false; // sedang libur / hari tutup
  }

  // Format menit dari tengah malam (0 - 1439)
  const toMinutes = (timeStr: string): number => {
    const parts = timeStr.trim().split(':');
    const h = parseInt(parts[0], 10);
    const m = parseInt(parts[1] ?? '0', 10);
    return h * 60 + m;
  };

  const currentMinutes =
    overrideHour !== undefined
      ? overrideHour * 60
      : wibDate.getHours() * 60 + wibDate.getMinutes();
  const openMin = toMinutes(openTime);
  const rawCloseMin = toMinutes(closeTime);
  const closeMin = rawCloseMin === 0 && openMin > 0 ? 1440 : rawCloseMin;

  if (openMin <= closeMin) {
    // Jam buka normal di hari yang sama (misal 08:00 - 21:00)
    return currentMinutes >= openMin && currentMinutes <= closeMin;
  } else {
    // Melewati tengah malam (misal 17:00 - 02:00)
    return currentMinutes >= openMin || currentMinutes <= closeMin;
  }
}
