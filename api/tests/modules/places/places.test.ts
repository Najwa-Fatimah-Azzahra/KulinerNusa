import { describe, test, expect } from '@jest/globals';
import {
  haversineDistance,
  calculateBoundingBox,
  isOpenNow,
} from '../../../src/modules/places/places.utils';
import { parseCsvLine } from '../../../src/modules/places/csvImporter';

describe('Places Utilities', () => {
  describe('haversineDistance', () => {
    test('jarak titik yang sama adalah 0', () => {
      expect(haversineDistance(-7.2575, 112.7521, -7.2575, 112.7521)).toBe(0);
    });

    test('menghitung jarak Surabaya Pusat ke Bambu Runcing (~2.6 km)', () => {
      // Tugu Pahlawan (-7.2458, 112.7378) ke Bambu Runcing (-7.2686, 112.7441)
      const d = haversineDistance(-7.2458, 112.7378, -7.2686, 112.7441);
      expect(d).toBeGreaterThan(2.0);
      expect(d).toBeLessThan(3.5);
    });
  });

  describe('calculateBoundingBox', () => {
    test('menghasilkan batas koordinat min < max', () => {
      const bbox = calculateBoundingBox(-7.2575, 112.7521, 5);
      expect(bbox.minLat).toBeLessThan(bbox.maxLat);
      expect(bbox.minLng).toBeLessThan(bbox.maxLng);
      expect(bbox.minLat).toBeLessThan(-7.2575);
      expect(bbox.maxLat).toBeGreaterThan(-7.2575);
    });
  });

  describe('isOpenNow', () => {
    test('kembalikan true jika jam buka di hari yang sama dan waktu sesuai', () => {
      // Misal jam sekarang 12:00 WIB di hari Selasa
      const now = new Date('2026-11-17T05:00:00Z'); // 05:00 UTC = 12:00 WIB (Selasa)
      expect(isOpenNow('08:00', '21:00', [], now)).toBe(true);
    });

    test('kembalikan false jika di luar jam buka', () => {
      const now = new Date('2026-11-17T16:00:00Z'); // 16:00 UTC = 23:00 WIB (Selasa)
      expect(isOpenNow('08:00', '21:00', [], now)).toBe(false);
    });

    test('kembalikan false jika hari ini adalah hari libur/tutup', () => {
      const now = new Date('2026-11-17T05:00:00Z'); // Selasa
      expect(isOpenNow('08:00', '21:00', ['selasa'], now)).toBe(false);
    });

    test('menangani jam lewat tengah malam (contoh: 18:00 - 02:00)', () => {
      const evening = new Date('2026-11-17T13:00:00Z'); // 20:00 WIB -> Buka
      const earlyMorning = new Date('2026-11-17T18:30:00Z'); // 01:30 WIB -> Buka
      const noon = new Date('2026-11-17T05:00:00Z'); // 12:00 WIB -> Tutup

      expect(isOpenNow('18:00', '02:00', [], evening)).toBe(true);
      expect(isOpenNow('18:00', '02:00', [], earlyMorning)).toBe(true);
      expect(isOpenNow('18:00', '02:00', [], noon)).toBe(false);
    });
  });

  describe('parseCsvLine', () => {
    test('mem-parsing baris CSV dengan kutip dan koma di dalam teks', () => {
      const line = 'Rawon Setan,"Jl. Embong Malang No. 78, Genteng",Surabaya';
      const parts = parseCsvLine(line);
      expect(parts).toEqual([
        'Rawon Setan',
        'Jl. Embong Malang No. 78, Genteng',
        'Surabaya',
      ]);
    });
  });
});
