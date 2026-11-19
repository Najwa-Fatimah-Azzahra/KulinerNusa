/**
 * Generator Penjelasan Rekomendasi (Explanation Builder)
 */

export interface ExplanationInput {
  placeName: string;
  tasteScore: number;
  distanceScore: number;
  budgetScore: number;
  distanceKm?: number;
  priceMin: number;
  priceMax: number;
  cuisine?: string[];
  weatherCondition?: string;
  mealTime?: string;
  weatherScore?: number;
  timeScore?: number;
}

export function buildExplanation(input: ExplanationInput): string {
  const reasons: string[] = [];

  // Konteks Cuaca & Waktu (Diprioritaskan jika sangat relevan)
  if (input.weatherCondition === 'RAIN' && (input.weatherScore ?? 0) >= 0.9) {
    if (input.mealTime === 'siang') {
      reasons.push('Hujan di jam makan siang, pas banget untuk hidangan berkuah hangat');
    } else {
      reasons.push('Cuaca hujan, sangat nikmat menikmati santapan hangat');
    }
  } else if (input.weatherCondition === 'HOT' && (input.weatherScore ?? 0) >= 0.9) {
    reasons.push('Cuaca panas terik, pas untuk menikmati kesegaran');
  } else if (input.mealTime === 'sarapan' && (input.timeScore ?? 0) >= 0.9) {
    reasons.push('Menu sarapan lezat untuk mengawali harimu');
  } else if (input.mealTime === 'malam' && (input.timeScore ?? 0) >= 0.9) {
    reasons.push('Pilihan makan malam yang mantap');
  }

  // 1. Selera
  if (input.tasteScore >= 0.75) {
    const cuisineTag = input.cuisine && input.cuisine.length > 0 ? input.cuisine[0] : null;
    if (cuisineTag) {
      reasons.push(`sangat cocok dengan selera ${cuisineTag} favoritmu`);
    } else {
      reasons.push('sangat cocok dengan profil selera makananmu');
    }
  } else if (input.tasteScore >= 0.6) {
    reasons.push('sesuai dengan preferensi kulinermu');
  }

  // 2. Jarak
  if (input.distanceScore >= 0.7 && input.distanceKm !== undefined) {
    reasons.push(`hanya berjarak ${input.distanceKm.toFixed(1)} km dari lokasimu`);
  } else if (input.distanceScore >= 0.5 && input.distanceKm !== undefined) {
    reasons.push(`berada dekat (${input.distanceKm.toFixed(1)} km)`);
  }

  // 3. Budget
  if (input.budgetScore >= 0.9) {
    reasons.push('harga pas di kantong sesuai budgetmu');
  } else if (input.budgetScore >= 0.6) {
    reasons.push('masih terjangkau dengan anggaranmu');
  }

  if (reasons.length === 0) {
    return `Pilihan kuliner populer di sekitar lokasimu.`;
  }

  if (reasons.length === 1) {
    return `${reasons[0].charAt(0).toUpperCase() + reasons[0].slice(1)}.`;
  }

  // Gabungkan 2 alasan pertama dengan kata penghubung
  const first = reasons[0].charAt(0).toUpperCase() + reasons[0].slice(1);
  const second = reasons[1].toLowerCase();
  return `${first}, serta ${second}.`;
}
