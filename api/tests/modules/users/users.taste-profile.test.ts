import { describe, test, expect } from '@jest/globals';
import { buildInitialWeights } from '../../../src/modules/users/users.service';

describe('buildInitialWeights', () => {
  const basePrefs = {
    spiceLevel: 1,
    halalOnly: false,
    budgetMin: 10_000,
    budgetMax: 50_000,
    cuisines: ['rawon', 'soto'] as string[],
  };

  test('spiceLevel 0 → pedas 0.0', () => {
    const w = buildInitialWeights({ ...basePrefs, spiceLevel: 0 });
    expect(w['pedas']).toBeCloseTo(0.0);
  });

  test('spiceLevel 1 → pedas 0.33', () => {
    const w = buildInitialWeights({ ...basePrefs, spiceLevel: 1 });
    expect(w['pedas']).toBeCloseTo(0.33);
  });

  test('spiceLevel 2 → pedas 0.67', () => {
    const w = buildInitialWeights({ ...basePrefs, spiceLevel: 2 });
    expect(w['pedas']).toBeCloseTo(0.67);
  });

  test('spiceLevel 3 → pedas 1.0', () => {
    const w = buildInitialWeights({ ...basePrefs, spiceLevel: 3 });
    expect(w['pedas']).toBeCloseTo(1.0);
  });

  test('halalOnly true → halal 1.0', () => {
    const w = buildInitialWeights({ ...basePrefs, halalOnly: true });
    expect(w['halal']).toBe(1.0);
  });

  test('halalOnly false → halal 0.3', () => {
    const w = buildInitialWeights({ ...basePrefs, halalOnly: false });
    expect(w['halal']).toBe(0.3);
  });

  test('setiap cuisine mendapat bobot 0.8', () => {
    const w = buildInitialWeights({ ...basePrefs, cuisines: ['rawon', 'soto', 'bakso'] });
    expect(w['rawon']).toBe(0.8);
    expect(w['soto']).toBe(0.8);
    expect(w['bakso']).toBe(0.8);
  });

  test('budget murah (mid < 20k) → murah 0.9, sedang 0.3, mahal 0.0', () => {
    const w = buildInitialWeights({ ...basePrefs, budgetMin: 5_000, budgetMax: 15_000 });
    expect(w['murah']).toBe(0.9);
    expect(w['sedang']).toBe(0.3);
    expect(w['mahal']).toBe(0.0);
  });

  test('budget sedang (20k–50k) → sedang 0.9', () => {
    const w = buildInitialWeights({ ...basePrefs, budgetMin: 20_000, budgetMax: 50_000 });
    expect(w['sedang']).toBe(0.9);
  });

  test('budget mahal (mid >= 50k) → mahal 0.9', () => {
    const w = buildInitialWeights({ ...basePrefs, budgetMin: 50_000, budgetMax: 100_000 });
    expect(w['mahal']).toBe(0.9);
    expect(w['murah']).toBe(0.0);
  });

  test('semua kunci weight dalam rentang 0.0–1.0', () => {
    const w = buildInitialWeights({ ...basePrefs, spiceLevel: 3, halalOnly: true });
    for (const [key, val] of Object.entries(w)) {
      expect(val).toBeGreaterThanOrEqual(0.0);
      expect(val).toBeLessThanOrEqual(1.0);
    }
  });
});
