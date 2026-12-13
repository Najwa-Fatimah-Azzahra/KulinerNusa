import { describe, test, expect } from '@jest/globals';
import {
  cosineSimilarity,
  buildPlaceTasteVector,
  buildUserTasteVector,
} from '../../../src/modules/recommendations/tasteProfile';
import {
  passesHardFilter,
  calculateDistanceScore,
  calculateBudgetScore,
  calculateFinalScore,
} from '../../../src/modules/recommendations/scoringEngine';
import { buildExplanation } from '../../../src/modules/recommendations/explanationBuilder';

describe('Mesin Rekomendasi KulinerNusa (Fitur 07)', () => {
  // ── 1. Cosine Similarity & Vector Mapping ──────────────────────
  describe('Cosine Similarity & Vektor Rasa', () => {
    test('1. Identik: vektor sama menghasilkan similarity 1.0', () => {
      const v = { pedas: 1.0, gurih: 1.0, kuah: 1.0 };
      expect(cosineSimilarity(v, v)).toBeCloseTo(1.0, 4);
    });

    test('2. Ortogonal: tidak ada fitur beririsan menghasilkan 0.0', () => {
      const v1 = { manis: 1.0, dingin: 1.0 };
      const v2 = { pedas: 1.0, kuah: 1.0 };
      expect(cosineSimilarity(v1, v2)).toBe(0.0);
    });

    test('3. Parsial: irisan sebagian menghasilkan nilai antara 0 dan 1', () => {
      const v1 = { gurih: 1.0, pedas: 1.0 };
      const v2 = { gurih: 1.0, manis: 1.0 };
      // dot = 1, norm1 = sqrt(2), norm2 = sqrt(2) -> 1/2 = 0.5
      expect(cosineSimilarity(v1, v2)).toBeCloseTo(0.5, 4);
    });

    test('4. Vektor kosong fallback ke nilai default 0.5', () => {
      expect(cosineSimilarity({}, {})).toBe(0.5);
    });

    test('5. buildPlaceTasteVector memetakan atribut & cuisine secara tepat', () => {
      const vec = buildPlaceTasteVector({
        pedas: 3,
        manis: 0,
        gurih: 3,
        kuah: true,
        cuisine: ['rawon', 'jawa_timur'],
        type: 'makanan_berat',
      });
      expect(vec['pedas']).toBe(1.0);
      expect(vec['gurih']).toBe(1.0);
      expect(vec['kuah']).toBe(1.0);
      expect(vec['rawon']).toBe(1.0);
      expect(vec['makanan_berat']).toBe(0.8);
      expect(vec['manis']).toBe(0.0);
    });

    test('6. buildUserTasteVector memetakan tasteProfile pengguna', () => {
      const vec = buildUserTasteVector([
        { tagKey: 'rawon', weight: 0.9 },
        { tagKey: 'gurih', weight: 0.8 },
      ], 2);
      expect(vec['rawon']).toBe(0.9);
      expect(vec['gurih']).toBe(0.8);
      expect(vec['pedas']).toBeCloseTo(0.6667, 3);
    });
  });

  // ── 2. Hard Filters ────────────────────────────────────────────
  describe('Hard Filter', () => {
    const baseInput = {
      status: 'VERIFIED',
      isOpen: true,
      halal: true,
      priceMin: 20000,
      distanceKm: 2.0,
      userHalalOnly: false,
      userBudgetMax: 30000,
      userRadiusKm: 5.0,
    };

    test('7. Menolak tempat berstatus bukan VERIFIED', () => {
      expect(passesHardFilter({ ...baseInput, status: 'PENDING' })).toBe(false);
    });

    test('8. Menolak tempat yang sedang tutup', () => {
      expect(passesHardFilter({ ...baseInput, isOpen: false })).toBe(false);
    });

    test('9. Menolak tempat non-halal saat user menginginkan halal only', () => {
      expect(passesHardFilter({ ...baseInput, halal: false, userHalalOnly: true })).toBe(false);
    });

    test('10. Menolak tempat dengan harga > 130% budget maksimal', () => {
      // Budget max: 30.000, batas 130% = 39.000. PriceMin: 40.000 -> tolak
      expect(passesHardFilter({ ...baseInput, priceMin: 40000 })).toBe(false);
    });

    test('11. Menolak tempat di luar radius pencarian', () => {
      expect(passesHardFilter({ ...baseInput, distanceKm: 6.0, userRadiusKm: 5.0 })).toBe(false);
    });

    test('12. Menerima tempat yang memenuhi seluruh kriteria', () => {
      expect(passesHardFilter(baseInput)).toBe(true);
    });
  });

  // ── 3. Komponen Skor Jarak & Budget ────────────────────────────
  describe('Skor Jarak & Budget', () => {
    test('13. Skor jarak: 0 km bernilai 1.0', () => {
      expect(calculateDistanceScore(0, 5)).toBe(1.0);
    });

    test('14. Skor jarak: tepat di batas radius bernilai 0.0', () => {
      expect(calculateDistanceScore(5, 5)).toBe(0.0);
    });

    test('15. Skor jarak: setengah radius bernilai 0.5', () => {
      expect(calculateDistanceScore(2.5, 5)).toBe(0.5);
    });

    test('16. Skor budget: dalam rentang budget bernilai 1.0', () => {
      expect(calculateBudgetScore(20000, 30000, 15000, 35000)).toBe(1.0);
    });

    test('17. Skor budget: di bawah budget min tetap tinggi (>= 0.9)', () => {
      expect(calculateBudgetScore(10000, 12000, 20000, 50000)).toBeGreaterThanOrEqual(0.9);
    });

    test('18. Skor budget: di atas budget toleransi 130% bernilai 0.0', () => {
      // Budget max: 30000, 130% = 39000. Rata-rata 40000 -> 0.0
      expect(calculateBudgetScore(38000, 42000, 10000, 30000)).toBe(0.0);
    });
  });

  // ── 4. Skor Akhir & Generator Penjelasan ───────────────────────
  describe('Skor Akhir & Generator Penjelasan', () => {
    test('19. calculateFinalScore menggabungkan bobot 50% selera, 25% jarak, 25% budget', () => {
      const score = calculateFinalScore({
        taste: 0.8,
        distance: 0.6,
        budget: 1.0,
      });
      // 0.8 * 0.5 + 0.6 * 0.25 + 1.0 * 0.25 = 0.4 + 0.15 + 0.25 = 0.8
      expect(score).toBeCloseTo(0.8, 4);
    });

    test('20. buildExplanation menghasilkan teks penjelasan yang ramah', () => {
      const text = buildExplanation({
        placeName: 'Rawon Setan',
        tasteScore: 0.9,
        distanceScore: 0.8,
        budgetScore: 1.0,
        distanceKm: 1.2,
        priceMin: 25000,
        priceMax: 35000,
        cuisine: ['rawon'],
      });
      expect(text).toContain('rawon');
      expect(text).toContain('1.2 km');
    });

    test('21. WhatToEat & Random: mengembalikan kandidat valid dari database', async () => {
      const { getWhatToEat, getRandomRecommendation } = await import(
        '../../../src/modules/recommendations/recommendations.service'
      );
      const top3 = await getWhatToEat({
        budget: 50000,
        peopleCount: 1,
        lat: -7.2575,
        lng: 112.7521,
      });
      expect(Array.isArray(top3)).toBe(true);
      expect(top3.length).toBeLessThanOrEqual(3);

      const randomPick = await getRandomRecommendation({
        budget: 50000,
        lat: -7.2575,
        lng: 112.7521,
      });
      if (randomPick) {
        expect(randomPick.place).toBeDefined();
        expect(randomPick.score).toBeGreaterThan(0);
      }
    }, 15000);
  });
});
