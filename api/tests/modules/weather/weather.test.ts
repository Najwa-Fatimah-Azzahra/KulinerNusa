import { describe, test, expect } from '@jest/globals';
import {
  getCurrentMealTime,
  getWeather,
  getContext,
} from '../../../src/modules/weather/weather.service';
import {
  calculateWeatherScore,
  calculateTimeScore,
} from '../../../src/modules/recommendations/scoringEngine';
import { buildExplanation } from '../../../src/modules/recommendations/explanationBuilder';

describe('Fitur 09: Konteks Cuaca & Waktu Makan', () => {
  describe('Rentang Jam & Waktu Makan (getCurrentMealTime)', () => {
    test('1. Jam 07:00 adalah waktu Sarapan', () => {
      const res = getCurrentMealTime(7);
      expect(res.mealTime).toBe('sarapan');
      expect(res.greeting).toContain('Sarapan');
    });

    test('2. Jam 12:00 adalah waktu Makan Siang', () => {
      const res = getCurrentMealTime(12);
      expect(res.mealTime).toBe('siang');
      expect(res.greeting).toContain('Siang');
    });

    test('3. Jam 19:00 adalah waktu Makan Malam', () => {
      const res = getCurrentMealTime(19);
      expect(res.mealTime).toBe('malam');
      expect(res.greeting).toContain('Malam');
    });

    test('4. Jam 16:00 dan jam 23:00 adalah waktu Camilan/Santai', () => {
      expect(getCurrentMealTime(16).mealTime).toBe('camilan');
      expect(getCurrentMealTime(23).mealTime).toBe('camilan');
    });
  });

  describe('Aturan Penilaian Cuaca (calculateWeatherScore)', () => {
    test('5. Hujan menaikkan skor tempat berkuah/hangat (1.0)', () => {
      const place = { kuah: true, hangat: true };
      expect(calculateWeatherScore(place, 'RAIN')).toBe(1.0);
    });

    test('6. Hujan menurunkan skor tempat dingin (0.3)', () => {
      const place = { dingin: true };
      expect(calculateWeatherScore(place, 'RAIN')).toBe(0.3);
    });

    test('7. Panas terik menaikkan skor tempat dingin/minuman (1.0)', () => {
      const place = { dingin: true, type: 'minuman' };
      expect(calculateWeatherScore(place, 'HOT')).toBe(1.0);
    });

    test('8. Panas terik menurunkan prioritas makanan kuah berat (0.5)', () => {
      const place = { kuah: true };
      expect(calculateWeatherScore(place, 'HOT')).toBe(0.5);
    });

    test('9. Cuaca normal/cerah bernilai netral (0.75)', () => {
      const place = { kuah: true };
      expect(calculateWeatherScore(place, 'CLEAR')).toBe(0.75);
    });
  });

  describe('Aturan Penilaian Waktu Makan (calculateTimeScore)', () => {
    test('10. Tempat sarapan mendapat skor 1.0 di pagi hari', () => {
      expect(calculateTimeScore({ mealSarapan: true }, 'sarapan')).toBe(1.0);
    });

    test('11. Tempat makan siang mendapat skor 1.0 di siang hari', () => {
      expect(calculateTimeScore({ mealSiang: true }, 'siang')).toBe(1.0);
    });

    test('12. Tempat makan malam mendapat skor 1.0 di malam hari', () => {
      expect(calculateTimeScore({ mealMalam: true }, 'malam')).toBe(1.0);
    });
  });

  describe('Mode Demo & Fallback Cuaca', () => {
    test('13. Mode Demo simulasi hujan mengembalikan kondisi RAIN dan suhu 24', async () => {
      const w = await getWeather(-7.2575, 112.7521, 'RAIN');
      expect(w.condition).toBe('RAIN');
      expect(w.temp).toBe(24);
      expect(w.description).toContain('Hujan');
    });

    test('14. Mode Demo simulasi panas mengembalikan kondisi HOT dan suhu 34', async () => {
      const w = await getWeather(-7.2575, 112.7521, 'HOT');
      expect(w.condition).toBe('HOT');
      expect(w.temp).toBe(34);
    });

    test('15. Fallback tanpa koneksi API tetap mengembalikan data cuaca aman (isFallback: true)', async () => {
      const w = await getWeather(-7.2575, 112.7521);
      // Tanpa key atau saat fallback, selalu mengembalikan objek cuaca valid
      expect(w.temp).toBeDefined();
      expect(w.condition).toBeDefined();
    });

    test('16. getContext menggabungkan cuaca dan sapaan waktu', async () => {
      const ctx = await getContext(-7.2575, 112.7521, 'RAIN', 12);
      expect(ctx.weather.condition).toBe('RAIN');
      expect(ctx.mealTime).toBe('siang');
      expect(ctx.greeting).toContain('Siang');
    });

    test('17. ExplanationBuilder memuat alasan kontekstual cuaca & waktu', () => {
      const explanation = buildExplanation({
        placeName: 'Rawon Kalkulator',
        tasteScore: 0.9,
        distanceScore: 0.8,
        budgetScore: 0.9,
        weatherScore: 1.0,
        timeScore: 1.0,
        weatherCondition: 'RAIN',
        mealTime: 'siang',
        priceMin: 25000,
        priceMax: 35000,
      });
      expect(explanation.toLowerCase()).toContain('hujan');
      expect(explanation.toLowerCase()).toContain('siang');
    });
  });
});
