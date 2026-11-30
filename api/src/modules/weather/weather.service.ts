import axios from 'axios';
import { env } from '../../config/env';

export type WeatherCondition = 'RAIN' | 'HOT' | 'CLOUDY' | 'CLEAR';
export type MealTime = 'sarapan' | 'siang' | 'malam' | 'camilan';

export interface WeatherData {
  temp: number;
  condition: WeatherCondition;
  description: string;
  icon: string;
  isFallback: boolean;
  cachedAt?: number;
}

export interface ContextData {
  weather: WeatherData;
  mealTime: MealTime;
  greeting: string;
  hour: number;
}

// In-memory cache 10 menit
const weatherCache = new Map<string, { data: WeatherData; expiresAt: number }>();
const CACHE_TTL_MS = 10 * 60 * 1000;

/**
 * Tentukan waktu makan berdasarkan jam WIB (Asia/Jakarta)
 */
export function getCurrentMealTime(forcedHour?: number): { mealTime: MealTime; greeting: string; hour: number } {
  let hour: number;
  if (forcedHour !== undefined) {
    hour = forcedHour;
  } else {
    // Jam Asia/Jakarta (UTC+7)
    const now = new Date();
    const utcHours = now.getUTCHours();
    hour = (utcHours + 7) % 24;
  }

  if (hour >= 5 && hour < 11) {
    return { mealTime: 'sarapan', greeting: 'Selamat Pagi! Waktunya Sarapan 🍳', hour };
  } else if (hour >= 11 && hour < 16) {
    return { mealTime: 'siang', greeting: 'Selamat Siang! Waktunya Makan Siang 🍛', hour };
  } else if (hour >= 17 && hour < 22) {
    return { mealTime: 'malam', greeting: 'Selamat Malam! Waktunya Makan Malam 🌙', hour };
  } else {
    return { mealTime: 'camilan', greeting: 'Waktunya Camilan & Minuman Santai ☕', hour };
  }
}

/**
 * Ambil cuaca dari OpenWeather API dengan cache 10 menit dan fallback aman
 */
export async function getWeather(
  lat: number,
  lng: number,
  demoCondition?: string,
  demoTemp?: number,
): Promise<WeatherData> {
  // Mode Demo Simulasi
  if (demoCondition) {
    const cond = demoCondition.toUpperCase() as WeatherCondition;
    const temp = demoTemp ?? (cond === 'HOT' ? 34 : cond === 'RAIN' ? 24 : 28);
    const desc =
      cond === 'RAIN'
        ? 'Hujan Deras (Simulasi Demo)'
        : cond === 'HOT'
        ? 'Panas Terik (Simulasi Demo)'
        : cond === 'CLOUDY'
        ? 'Mendung (Simulasi Demo)'
        : 'Cerah (Simulasi Demo)';
    return {
      temp,
      condition: cond,
      description: desc,
      icon: cond === 'RAIN' ? '10d' : cond === 'HOT' ? '01d' : cond === 'CLOUDY' ? '03d' : '01d',
      isFallback: false,
    };
  }

  const cacheKey = `grid_${lat.toFixed(2)}_${lng.toFixed(2)}`;
  const cached = weatherCache.get(cacheKey);
  const now = Date.now();

  if (cached && cached.expiresAt > now) {
    return cached.data;
  }

  if (!env.OPENWEATHER_API_KEY) {
    return fetchOpenMeteoWeather(lat, lng, now, cacheKey);
  }

  try {
    const res = await axios.get('https://api.openweathermap.org/data/2.5/weather', {
      params: {
        lat,
        lon: lng,
        appid: env.OPENWEATHER_API_KEY,
        units: 'metric',
        lang: 'id',
      },
      timeout: 3000,
    });

    const weatherId = res.data.weather?.[0]?.id ?? 800;
    const temp = Math.round(res.data.main?.temp ?? 29);
    const desc = res.data.weather?.[0]?.description ?? 'Cerah';
    const icon = res.data.weather?.[0]?.icon ?? '01d';

    let condition: WeatherCondition = 'CLEAR';
    if (weatherId >= 200 && weatherId < 600) {
      condition = 'RAIN';
    } else if (temp >= 32) {
      condition = 'HOT';
    } else if (weatherId > 800) {
      condition = 'CLOUDY';
    }

    const weatherData: WeatherData = {
      temp,
      condition,
      description: desc.charAt(0).toUpperCase() + desc.slice(1),
      icon,
      isFallback: false,
      cachedAt: now,
    };

    weatherCache.set(cacheKey, { data: weatherData, expiresAt: now + CACHE_TTL_MS });
    return weatherData;
  } catch (_) {
    return getFallbackWeather();
  }
}

function getFallbackWeather(): WeatherData {
  return {
    temp: 29,
    condition: 'CLEAR',
    description: 'Cerah Berawan (Koneksi Lokal)',
    icon: '02d',
    isFallback: true,
  };
}

/**
 * Ambil cuaca real-time gratis via Open-Meteo (tanpa API Key)
 */
async function fetchOpenMeteoWeather(
  lat: number,
  lng: number,
  now: number,
  cacheKey: string,
): Promise<WeatherData> {
  try {
    const res = await axios.get('https://api.open-meteo.com/v1/forecast', {
      params: {
        latitude: lat,
        longitude: lng,
        current: 'temperature_2m,weather_code',
        timezone: 'Asia/Jakarta',
      },
      timeout: 3500,
    });

    const temp = Math.round(res.data?.current?.temperature_2m ?? 29);
    const code = Number(res.data?.current?.weather_code ?? 0);

    let condition: WeatherCondition = 'CLEAR';
    let description = 'Cerah';
    let icon = '01d';

    if (code >= 51) {
      condition = 'RAIN';
      description = code >= 95 ? 'Hujan Petir' : 'Hujan';
      icon = '10d';
    } else if (temp >= 32) {
      condition = 'HOT';
      description = 'Panas Terik';
      icon = '01d';
    } else if (code === 2 || code === 3 || code === 45 || code === 48) {
      condition = 'CLOUDY';
      description = code >= 45 ? 'Berkabut' : 'Berawan';
      icon = '03d';
    }

    const weatherData: WeatherData = {
      temp,
      condition,
      description,
      icon,
      isFallback: false,
      cachedAt: now,
    };

    weatherCache.set(cacheKey, { data: weatherData, expiresAt: now + CACHE_TTL_MS });
    return weatherData;
  } catch (_) {
    return getFallbackWeather();
  }
}

/**
 * Gabungkan Cuaca dan Waktu Makan menjadi Konteks Terpadu
 */
export async function getContext(
  lat: number = -7.2575,
  lng: number = 112.7521,
  demoCondition?: string,
  demoHour?: number,
): Promise<ContextData> {
  const weather = await getWeather(lat, lng, demoCondition);
  const mealContext = getCurrentMealTime(demoHour);

  return {
    weather,
    mealTime: mealContext.mealTime,
    greeting: mealContext.greeting,
    hour: mealContext.hour,
  };
}
