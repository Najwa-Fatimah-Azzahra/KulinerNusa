import { Router, Request, Response } from 'express';
import { optionalAuthenticate } from '../../middleware/authenticate';
import { getRecommendations } from './recommendations.service';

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

    const userId = (req as any).user?.id;

    const data = await getRecommendations({
      userId,
      lat,
      lng,
      budget,
      radiusKm,
      limit,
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

export default router;
