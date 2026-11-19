import { Router, Request, Response } from 'express';
import { optionalAuthenticate } from '../../middleware/authenticate';
import {
  getRecommendations,
  getWhatToEat,
  getRandomRecommendation,
} from './recommendations.service';

const router = Router();

/**
 * GET /recommendations?lat=&lng=&budget=&radiusKm=&limit=
 */
router.get('/', optionalAuthenticate, async (req: Request, res: Response) => {
  try {
    const lat = req.query.lat ? parseFloat(req.query.lat as string) : undefined;
    const lng = req.query.lng ? parseFloat(req.query.lng as string) : undefined;
    const budget = req.query.budget ? parseInt(req.query.budget as string, 10) : undefined;
    const radiusKm = req.query.radiusKm ? parseFloat(req.query.radiusKm as string) : undefined;
    const limit = req.query.limit ? parseInt(req.query.limit as string, 10) : undefined;

    const demoCondition = (req.query.demoCondition as string) || (req.headers['x-demo-weather'] as string);
    const demoHour = req.query.demoHour
      ? parseInt(req.query.demoHour as string, 10)
      : req.headers['x-demo-hour']
      ? parseInt(req.headers['x-demo-hour'] as string, 10)
      : undefined;

    const userId = (req as any).user?.id;

    const data = await getRecommendations({
      userId,
      lat,
      lng,
      budget,
      radiusKm,
      limit,
      demoCondition,
      demoHour,
    });

    res.json({
      success: true,
      data,
      message: 'Rekomendasi kuliner berhasil dihitung',
    });
  } catch (error: any) {
    res.status(500).json({
      success: false,
      error: {
        code: 'RECOMMENDATION_ERROR',
        message: error.message || 'Gagal menghitung rekomendasi',
      },
    });
  }
});

/**
 * POST /recommendations/what-to-eat
 * Body: { budget: number, peopleCount?: number, lat?: number, lng?: number, radiusKm?: number, preference?: string }
 */
router.post('/what-to-eat', optionalAuthenticate, async (req: Request, res: Response) => {
  try {
    const { budget, peopleCount, lat, lng, radiusKm, preference } = req.body;
    if (!budget || typeof budget !== 'number') {
      return res.status(400).json({
        success: false,
        error: { code: 'VALIDATION_ERROR', message: 'Budget wajib diisi berupa angka' },
      });
    }

    const userId = (req as any).user?.id;
    const data = await getWhatToEat({
      userId,
      budget,
      peopleCount,
      lat,
      lng,
      radiusKm,
      preference,
    });

    res.json({
      success: true,
      data,
      message: '3 pilihan Makan Apa Hari Ini berhasil ditemukan',
    });
  } catch (error: any) {
    res.status(500).json({
      success: false,
      error: { code: 'WHAT_TO_EAT_ERROR', message: error.message || 'Gagal menghitung rekomendasi' },
    });
  }
});

/**
 * POST /recommendations/random
 * Body: { budget?: number, peopleCount?: number, lat?: number, lng?: number, radiusKm?: number }
 */
router.post('/random', optionalAuthenticate, async (req: Request, res: Response) => {
  try {
    const { budget, peopleCount, lat, lng, radiusKm } = req.body;
    const userId = (req as any).user?.id;

    const data = await getRandomRecommendation({
      userId,
      budget,
      peopleCount,
      lat,
      lng,
      radiusKm,
    });

    res.json({
      success: true,
      data,
      message: data ? 'Pilihan acak berhasil ditemukan' : 'Tidak ada tempat yang sesuai kriteria',
    });
  } catch (error: any) {
    res.status(500).json({
      success: false,
      error: { code: 'RANDOM_ERROR', message: error.message || 'Gagal mencari rekomendasi acak' },
    });
  }
});

export default router;
