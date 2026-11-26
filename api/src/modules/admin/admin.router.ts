import { Router, Request, Response, NextFunction } from 'express';
import { prisma } from '../../config/database';
import { authenticate, requireRole } from '../../middleware/authenticate';
import { previewImport, previewOsmImport, commitImport, getMockPreview, ImportPreviewItem } from './placesImport.service';

const router = Router();

// Semua endpoint admin wajib login dan memiliki role ADMIN
router.use(authenticate, requireRole('ADMIN'));

// ── GET /admin/users ──────────────────────────────────────────────────────────
router.get('/users', async (req: Request, res: Response, next: NextFunction) => {
  try {
    const q = req.query.q ? String(req.query.q).trim() : '';
    const users = await prisma.user.findMany({
      where: q
        ? {
            OR: [
              { name: { contains: q, mode: 'insensitive' } },
              { email: { contains: q, mode: 'insensitive' } },
            ],
          }
        : undefined,
      select: {
        id: true,
        name: true,
        email: true,
        role: true,
        photoUrl: true,
        createdAt: true,
      },
      orderBy: { createdAt: 'desc' },
      take: 100,
    });
    res.json({ success: true, data: users });
  } catch (err) {
    next(err);
  }
});

// ── PATCH /admin/users/:id/role ───────────────────────────────────────────────
router.patch('/users/:id/role', async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { role } = req.body;
    if (!['USER', 'ADMIN'].includes(role)) {
      res.status(400).json({ success: false, error: { message: 'Role harus USER atau ADMIN' } });
      return;
    }

    const targetUser = await prisma.user.findUnique({ where: { id: req.params.id } });
    if (!targetUser) {
      res.status(404).json({ success: false, error: { message: 'Pengguna tidak ditemukan' } });
      return;
    }

    const currentAdminId = (req as any).user.id;
    if (targetUser.id === currentAdminId && role === 'USER') {
      res.status(400).json({ success: false, error: { message: 'Tidak dapat mencabut role admin milik sendiri' } });
      return;
    }

    const updated = await prisma.user.update({
      where: { id: req.params.id },
      data: { role },
      select: { id: true, name: true, email: true, role: true },
    });

    res.json({
      success: true,
      data: updated,
      message: `Role ${updated.name} berhasil diubah menjadi ${role}`,
    });
  } catch (err) {
    next(err);
  }
});

// ── GET /admin/stats ──────────────────────────────────────────────────────────
router.get('/stats', async (_req: Request, res: Response, next: NextFunction) => {
  try {
    const [
      totalUsers,
      totalPlaces,
      verifiedPlaces,
      pendingPlaces,
      rejectedPlaces,
      totalReviews,
      openReports,
    ] = await Promise.all([
      prisma.user.count(),
      prisma.place.count(),
      prisma.place.count({ where: { status: 'VERIFIED' } }),
      prisma.place.count({ where: { status: 'PENDING' } }),
      prisma.place.count({ where: { status: 'REJECTED' } }),
      prisma.review.count(),
      prisma.report.count({ where: { status: 'OPEN' } }),
    ]);

    res.json({
      success: true,
      data: {
        totalUsers,
        totalPlaces,
        verifiedPlaces,
        pendingPlaces,
        rejectedPlaces,
        totalReviews,
        openReports,
      },
    });
  } catch (err) {
    next(err);
  }
});

// ── GET /admin/places/pending ─────────────────────────────────────────────────
router.get('/places/pending', async (_req: Request, res: Response, next: NextFunction) => {
  try {
    const places = await prisma.place.findMany({
      where: { status: 'PENDING' },
      include: { photos: { select: { url: true } } },
      orderBy: { createdAt: 'desc' },
      take: 100,
    });
    res.json({ success: true, data: places });
  } catch (err) {
    next(err);
  }
});

// ── PATCH /admin/places/:id/verify ────────────────────────────────────────────
router.patch('/places/:id/verify', async (req: Request, res: Response, next: NextFunction) => {
  try {
    const place = await prisma.place.update({
      where: { id: req.params.id },
      data: { status: 'VERIFIED' },
    });
    res.json({ success: true, data: place, message: 'Tempat berhasil diverifikasi' });
  } catch (err) {
    next(err);
  }
});

// ── PATCH /admin/places/:id/reject ────────────────────────────────────────────
router.patch('/places/:id/reject', async (req: Request, res: Response, next: NextFunction) => {
  try {
    const place = await prisma.place.update({
      where: { id: req.params.id },
      data: { status: 'REJECTED' },
    });
    res.json({ success: true, data: place, message: 'Tempat ditolak' });
  } catch (err) {
    next(err);
  }
});

// ── GET /admin/places/untagged ────────────────────────────────────────────────
router.get('/admin/places/untagged', async (_req: Request, res: Response, next: NextFunction) => {
  try {
    const places = await prisma.place.findMany({
      where: { taggedByAdmin: false },
      include: { photos: { select: { url: true } } },
      orderBy: [
        { id: 'asc' },
        { createdAt: 'desc' },
      ],
      take: 50,
    });
    res.json({ success: true, data: places });
  } catch (err) {
    next(err);
  }
});

// also support direct /places/untagged when mounted at /admin
router.get('/places/untagged', async (_req: Request, res: Response, next: NextFunction) => {
  try {
    const places = await prisma.place.findMany({
      where: { taggedByAdmin: false },
      include: { photos: { select: { url: true } } },
      orderBy: [
        { id: 'asc' },
        { createdAt: 'desc' },
      ],
      take: 50,
    });
    res.json({ success: true, data: places });
  } catch (err) {
    next(err);
  }
});

// ── PATCH /admin/places/:id/tags ──────────────────────────────────────────────
router.patch('/places/:id/tags', async (req: Request, res: Response, next: NextFunction) => {
  try {
    const {
      pedas,
      manis,
      gurih,
      kuah,
      hangat,
      dingin,
      berat,
      ringan,
      type,
      mealSarapan,
      mealSiang,
      mealMalam,
      mealCamilan,
      bestTime,
      priceMin,
      priceMax,
      signatureMenu,
      cuisine,
      photos,
    } = req.body;

    const updated = await prisma.place.update({
      where: { id: req.params.id },
      data: {
        ...(pedas !== undefined ? { pedas: Number(pedas) } : {}),
        ...(manis !== undefined ? { manis: Number(manis) } : {}),
        ...(gurih !== undefined ? { gurih: Number(gurih) } : {}),
        ...(kuah !== undefined ? { kuah: Boolean(kuah) } : {}),
        ...(hangat !== undefined ? { hangat: Boolean(hangat) } : {}),
        ...(dingin !== undefined ? { dingin: Boolean(dingin) } : {}),
        ...(berat !== undefined ? { berat: Boolean(berat) } : {}),
        ...(ringan !== undefined ? { ringan: Boolean(ringan) } : {}),
        ...(type !== undefined ? { type: type as any } : {}),
        ...(mealSarapan !== undefined ? { mealSarapan: Boolean(mealSarapan) } : {}),
        ...(mealSiang !== undefined ? { mealSiang: Boolean(mealSiang) } : {}),
        ...(mealMalam !== undefined ? { mealMalam: Boolean(mealMalam) } : {}),
        ...(mealCamilan !== undefined ? { mealCamilan: Boolean(mealCamilan) } : {}),
        ...(bestTime !== undefined ? { bestTime } : {}),
        ...(priceMin !== undefined ? { priceMin: Number(priceMin) } : {}),
        ...(priceMax !== undefined ? { priceMax: Number(priceMax) } : {}),
        ...(Array.isArray(signatureMenu) ? { signatureMenu } : {}),
        ...(Array.isArray(cuisine) ? { cuisine } : {}),
        taggedByAdmin: true,
      },
    });

    if (Array.isArray(photos)) {
      await prisma.placePhoto.deleteMany({ where: { placeId: req.params.id } });
      if (photos.length > 0) {
        await prisma.placePhoto.createMany({
          data: photos.filter((u: any) => typeof u === 'string' && u.length > 0).map((url: string) => ({
            placeId: req.params.id,
            url,
            uploadedById: (req as any).user?.id,
          })),
        });
      }
    }

    res.json({ success: true, data: updated, message: 'Tag tempat diperbarui' });
  } catch (err) {
    next(err);
  }
});

// ── GET /admin/reports ────────────────────────────────────────────────────────
router.get('/reports', async (req: Request, res: Response, next: NextFunction) => {
  try {
    const status = (req.query.status as any) ?? 'OPEN';
    const reports = await prisma.report.findMany({
      where: status ? { status } : undefined,
      include: {
        reporter: { select: { id: true, name: true, email: true } },
        place: { select: { id: true, name: true, city: true } },
        review: {
          select: {
            id: true,
            comment: true,
            rating: true,
            status: true,
            user: { select: { id: true, name: true } },
          },
        },
      },
      orderBy: { createdAt: 'desc' },
      take: 100,
    });
    res.json({ success: true, data: reports });
  } catch (err) {
    next(err);
  }
});

// ── PATCH /admin/reports/:id/resolve ──────────────────────────────────────────
router.patch('/reports/:id/resolve', async (req: Request, res: Response, next: NextFunction) => {
  try {
    const report = await prisma.report.update({
      where: { id: req.params.id },
      data: { status: 'RESOLVED' },
    });
    res.json({ success: true, data: report, message: 'Laporan diselesaikan' });
  } catch (err) {
    next(err);
  }
});

// ── PATCH /admin/reviews/:id/hide ─────────────────────────────────────────────
router.patch('/reviews/:id/hide', async (req: Request, res: Response, next: NextFunction) => {
  try {
    const review = await prisma.review.update({
      where: { id: req.params.id },
      data: { status: 'HIDDEN' },
    });

    // Perbarui rating tempat setelah review disembunyikan
    const agg = await prisma.review.aggregate({
      where: { placeId: review.placeId, status: 'VISIBLE' },
      _avg: { rating: true },
      _count: { rating: true },
    });
    await prisma.place.update({
      where: { id: review.placeId },
      data: { ratingAvg: agg._avg.rating ?? 0, ratingCount: agg._count.rating },
    });

    res.json({ success: true, data: review, message: 'Ulasan disembunyikan' });
  } catch (err) {
    next(err);
  }
});

// ── GET /admin/config ─────────────────────────────────────────────────────────
const DEFAULT_WEIGHTS = {
  taste: 0.35,
  weather: 0.20,
  time: 0.15,
  distance: 0.15,
  budget: 0.15,
};

router.get('/config', async (_req: Request, res: Response, next: NextFunction) => {
  try {
    const configs = await prisma.appConfig.findMany();
    const configMap: Record<string, any> = {};
    for (const c of configs) {
      configMap[c.key] = c.value;
    }

    res.json({
      success: true,
      data: {
        weights: configMap['recommendation_weights'] ?? DEFAULT_WEIGHTS,
        weatherRules: configMap['weather_rules'] ?? null,
      },
    });
  } catch (err) {
    next(err);
  }
});

// ── PUT /admin/config ─────────────────────────────────────────────────────────
router.put('/config', async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { weights, weatherRules } = req.body;

    if (weights) {
      const sum =
        (Number(weights.taste) || 0) +
        (Number(weights.weather) || 0) +
        (Number(weights.time) || 0) +
        (Number(weights.distance) || 0) +
        (Number(weights.budget) || 0);

      // Validasi jumlah bobot harus ~1.0
      if (Math.abs(sum - 1.0) > 0.02) {
        res.status(400).json({
          success: false,
          error: { message: `Total bobot harus 1.0 (saat ini ${sum.toFixed(2)})` },
        });
        return;
      }

      await prisma.appConfig.upsert({
        where: { key: 'recommendation_weights' },
        create: { key: 'recommendation_weights', value: weights },
        update: { value: weights },
      });
    }

    if (weatherRules) {
      await prisma.appConfig.upsert({
        where: { key: 'weather_rules' },
        create: { key: 'weather_rules', value: weatherRules },
        update: { value: weatherRules },
      });
    }

    res.json({ success: true, message: 'Konfigurasi berhasil disimpan' });
  } catch (err) {
    next(err);
  }
});

// ── POST /admin/import/places-api (preview & commit) ───────────────────────────
// Body: { city, keywords, mode: "preview" | "commit", selectedItems? }
router.post('/import/places-api', async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { city, keywords, mode, selectedItems } = req.body as {
      city?: string;
      keywords?: string[];
      mode?: 'preview' | 'commit';
      selectedItems?: ImportPreviewItem[];
    };

    if (!city || typeof city !== 'string') {
      res.status(400).json({ success: false, error: { message: 'city wajib diisi' } });
      return;
    }
    if (!Array.isArray(keywords) || keywords.length === 0) {
      res.status(400).json({ success: false, error: { message: 'keywords wajib diisi (array)' } });
      return;
    }

    // ── Mode PREVIEW ────────────────────────────────────────────────────────
    if (!mode || mode === 'preview') {
      const apiKey = process.env.GOOGLE_PLACES_API_KEY ?? '';
      const isDemo = (req.body as any).demo === true;
      const source = (req.body as any).source as string | undefined;

      if (source === 'osm') {
        const items = await previewOsmImport(city, keywords);
        res.json({
          success: true,
          data: {
            total: items.length,
            new: items.filter((i) => !i.isDuplicate).length,
            duplicates: items.filter((i) => i.isDuplicate).length,
            items,
            isDemo: false,
            source: 'osm',
          },
          message: `[OpenStreetMap] ${items.length} tempat asli ditemukan di ${city}`,
        });
        return;
      }

      if (!apiKey && !isDemo) {
        res.status(503).json({
          success: false,
          error: { message: 'GOOGLE_PLACES_API_KEY belum dikonfigurasi di file .env backend server' },
        });
        return;
      }

      const items = isDemo || !apiKey
        ? await getMockPreview(city, keywords)
        : await previewImport(apiKey, city, keywords);

      res.json({
        success: true,
        data: {
          total: items.length,
          new: items.filter((i) => !i.isDuplicate).length,
          duplicates: items.filter((i) => i.isDuplicate).length,
          items,
          isDemo: isDemo || !apiKey,
          source: isDemo ? 'demo' : 'google',
        },
        message: isDemo || !apiKey
          ? `[Mode Simulasi] ${items.length} tempat ditemukan untuk demo`
          : `Preview: ${items.length} tempat ditemukan, ${items.filter((i) => i.isDuplicate).length} duplikat`,
      });
      return;
    }

    // ── Mode COMMIT ─────────────────────────────────────────────────────────
    if (mode === 'commit') {
      if (!Array.isArray(selectedItems) || selectedItems.length === 0) {
        res.status(400).json({
          success: false,
          error: { message: 'selectedItems wajib diisi untuk mode commit' },
        });
        return;
      }

      // Batas keamanan: maks 50 item per commit
      if (selectedItems.length > 50) {
        res.status(400).json({
          success: false,
          error: { message: 'Maksimal 50 tempat per sesi import' },
        });
        return;
      }

      const adminId = (req as any).user.id;
      const result = await commitImport(adminId, city, keywords, selectedItems);

      res.json({
        success: true,
        data: result,
        message: `Import selesai: ${result.imported} tempat diimpor, ${result.skipped} duplikat dilewati`,
      });
      return;
    }

    res.status(400).json({ success: false, error: { message: 'mode harus preview atau commit' } });
  } catch (err) {
    next(err);
  }
});

// ── GET /admin/import/queue ───────────────────────────────────────────────────
// Antrean: tempat dari Google Places yang belum diverifikasi/ditag admin
router.get('/import/queue', async (_req: Request, res: Response, next: NextFunction) => {
  try {
    const places = await prisma.place.findMany({
      where: { source: 'GOOGLE_PLACES', status: 'PENDING' },
      orderBy: { createdAt: 'desc' },
      take: 100,
      select: {
        id: true,
        name: true,
        address: true,
        city: true,
        lat: true,
        lng: true,
        googlePlaceId: true,
        type: true,
        status: true,
        taggedByAdmin: true,
        lastSyncedAt: true,
        createdAt: true,
        priceMin: true,
        priceMax: true,
      },
    });
    res.json({
      success: true,
      data: places,
      message: `${places.length} tempat menunggu di antrean`,
    });
  } catch (err) {
    next(err);
  }
});

export default router;
