import { Router, Request, Response } from 'express';
import { getWeather, getContext } from './weather.service';

const router = Router();

/**
 * GET /weather?lat=&lng=
 */
router.get('/', async (req: Request, res: Response) => {
  try {
    const lat = req.query.lat ? parseFloat(req.query.lat as string) : -7.2575;
    const lng = req.query.lng ? parseFloat(req.query.lng as string) : 112.7521;

    // Dukung simulasi demo lewat query atau header
    const demoCondition = (req.query.demoCondition as string) || (req.headers['x-demo-weather'] as string);
    const demoTemp = req.query.demoTemp ? parseFloat(req.query.demoTemp as string) : undefined;

    const data = await getWeather(lat, lng, demoCondition, demoTemp);
    res.json({
      success: true,
      data,
      message: 'Data cuaca berhasil diambil',
    });
  } catch (error: any) {
    res.status(500).json({
      success: false,
      error: { code: 'WEATHER_ERROR', message: error.message || 'Gagal mengambil data cuaca' },
    });
  }
});

/**
 * GET /context?lat=&lng=
 */
router.get('/context', async (req: Request, res: Response) => {
  try {
    const lat = req.query.lat ? parseFloat(req.query.lat as string) : -7.2575;
    const lng = req.query.lng ? parseFloat(req.query.lng as string) : 112.7521;

    const demoCondition = (req.query.demoCondition as string) || (req.headers['x-demo-weather'] as string);
    const demoHour = req.query.demoHour
      ? parseInt(req.query.demoHour as string, 10)
      : req.headers['x-demo-hour']
      ? parseInt(req.headers['x-demo-hour'] as string, 10)
      : undefined;

    const data = await getContext(lat, lng, demoCondition, demoHour);
    res.json({
      success: true,
      data,
      message: 'Konteks cuaca dan waktu makan berhasil diambil',
    });
  } catch (error: any) {
    res.status(500).json({
      success: false,
      error: { code: 'CONTEXT_ERROR', message: error.message || 'Gagal mengambil konteks' },
    });
  }
});

export default router;
