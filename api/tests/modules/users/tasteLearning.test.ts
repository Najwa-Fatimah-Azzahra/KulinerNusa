import { describe, test, expect } from '@jest/globals';
import {
  getActionDelta,
  calculateUpdatedWeight,
  applyLearningToTasteProfile,
} from '../../../src/modules/users/tasteLearning';

describe('Taste Profile Learning (Pure Functions)', () => {
  describe('getActionDelta', () => {
    test('FAVORITE bernilai +0.10', () => {
      expect(getActionDelta({ action: 'FAVORITE' })).toBe(0.10);
    });

    test('UNFAVORITE bernilai -0.10', () => {
      expect(getActionDelta({ action: 'UNFAVORITE' })).toBe(-0.10);
    });

    test('REVIEW rating >= 4 bernilai +0.15', () => {
      expect(getActionDelta({ action: 'REVIEW', rating: 4 })).toBe(0.15);
      expect(getActionDelta({ action: 'REVIEW', rating: 5 })).toBe(0.15);
    });

    test('REVIEW rating <= 2 bernilai -0.15', () => {
      expect(getActionDelta({ action: 'REVIEW', rating: 1 })).toBe(-0.15);
      expect(getActionDelta({ action: 'REVIEW', rating: 2 })).toBe(-0.15);
    });

    test('REVIEW rating 3 bernilai +0.05', () => {
      expect(getActionDelta({ action: 'REVIEW', rating: 3 })).toBe(0.05);
    });

    test('VIEW bernilai +0.02', () => {
      expect(getActionDelta({ action: 'VIEW' })).toBe(0.02);
    });

    test('ROUTE_OPENED bernilai +0.05', () => {
      expect(getActionDelta({ action: 'ROUTE_OPENED' })).toBe(0.05);
    });
  });

  describe('calculateUpdatedWeight (Naik, Turun, Batas, Decay)', () => {
    test('Naik: bobot meningkat saat delta positif', () => {
      const cur = 0.50;
      const next = calculateUpdatedWeight(cur, 0.10, 0.0); // tanpa decay
      expect(next).toBe(0.60);
    });

    test('Turun: bobot berkurang saat delta negatif', () => {
      const cur = 0.50;
      const next = calculateUpdatedWeight(cur, -0.15, 0.0);
      expect(next).toBe(0.35);
    });

    test('Batas atas: bobot tidak melebihi 1.0', () => {
      const cur = 0.95;
      const next = calculateUpdatedWeight(cur, 0.20, 0.0);
      expect(next).toBe(1.0);
    });

    test('Batas bawah: bobot tidak kurang dari 0.0', () => {
      const cur = 0.10;
      const next = calculateUpdatedWeight(cur, -0.30, 0.0);
      expect(next).toBe(0.0);
    });

    test('Decay: bobot mengalami peluruhan sebelum penambahan', () => {
      const cur = 0.80;
      // decayed = 0.80 * 0.99 = 0.792, + 0.10 = 0.892
      const next = calculateUpdatedWeight(cur, 0.10, 0.01);
      expect(next).toBe(0.892);
    });
  });

  describe('applyLearningToTasteProfile', () => {
    test('Tag yang ada pada tempat mengalami peningkatan bobot', () => {
      const profile = { pedas: 0.5, kuah: 0.4, manis: 0.6 };
      const placeVector = { pedas: 1.0, kuah: 1.0 }; // tempat berkuah dan pedas
      const updated = applyLearningToTasteProfile(profile, placeVector, 0.15, 0.01);

      expect(updated.pedas).toBeGreaterThan(0.5);
      expect(updated.kuah).toBeGreaterThan(0.4);
      // manis tidak ada pada tempat -> decay
      expect(updated.manis).toBeLessThan(0.6);
    });

    test('Tag baru yang belum ada di profil langsung tercatat dengan batas wajar', () => {
      const profile = { pedas: 0.5 };
      const placeVector = { soto: 1.0 };
      const updated = applyLearningToTasteProfile(profile, placeVector, 0.15, 0.01);

      expect(updated.soto).toBeDefined();
      expect(updated.soto).toBeGreaterThan(0.5);
      expect(updated.soto).toBeLessThanOrEqual(1.0);
    });
  });
});
