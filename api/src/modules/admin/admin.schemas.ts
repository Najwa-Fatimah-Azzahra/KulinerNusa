import { ImportPreviewItem } from './placesImport.service';

export const DEFAULT_WEIGHTS = {
  taste: 0.35,
  weather: 0.20,
  time: 0.15,
  distance: 0.15,
  budget: 0.15,
};

export interface UpdatePlaceTagsInput {
  pedas?: number | string;
  manis?: number | string;
  gurih?: number | string;
  kuah?: boolean;
  hangat?: boolean;
  dingin?: boolean;
  berat?: boolean;
  ringan?: boolean;
  type?: string;
  mealSarapan?: boolean;
  mealSiang?: boolean;
  mealMalam?: boolean;
  mealCamilan?: boolean;
  bestTime?: string[];
  priceMin?: number | string;
  priceMax?: number | string;
  signatureMenu?: string[];
  cuisine?: string[];
  photos?: string[];
}

export interface ImportPlacesBody {
  city?: string;
  keywords?: string[];
  mode?: 'preview' | 'commit';
  selectedItems?: ImportPreviewItem[];
  demo?: boolean;
  source?: string;
}
