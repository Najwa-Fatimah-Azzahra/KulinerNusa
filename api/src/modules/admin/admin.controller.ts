import { Request, Response, NextFunction } from 'express';
import * as adminService from './admin.service';
import { ImportPlacesBody } from './admin.schemas';
import {
  previewImport,
  previewOsmImport,
  commitImport,
  getMockPreview,
} from './placesImport.service';

export async function listUsers(req: Request, res: Response, next: NextFunction) {
  try {
    const q = req.query.q ? String(req.query.q).trim() : '';
    const users = await adminService.listUsers(q);
    res.json({ success: true, data: users });
  } catch (err) {
    next(err);
  }
}

export async function updateUserRole(req: Request, res: Response, next: NextFunction) {
  try {
    const { role } = req.body;
    if (!['USER', 'ADMIN'].includes(role)) {
      res.status(400).json({ success: false, error: { message: 'Role harus USER atau ADMIN' } });
      return;
    }

    const currentAdminId = (req as any).user.id;
    const result = await adminService.updateUserRole(req.params.id, currentAdminId, role);
    if ('errorStatus' in result) {
      res.status(result.errorStatus as number).json({ success: false, error: { message: result.message } });
      return;
    }

    res.json({
      success: true,
      data: result.data,
      message: `Role ${result.data.name} berhasil diubah menjadi ${role}`,
    });
  } catch (err) {
    next(err);
  }
}

export async function deleteUser(req: Request, res: Response, next: NextFunction) {
  try {
    const currentAdminId = (req as any).user.id;
    const result = await adminService.deleteUser(req.params.id, currentAdminId);
    if ('errorStatus' in result) {
      res.status(result.errorStatus as number).json({ success: false, error: { message: result.message } });
      return;
    }

    res.json({ success: true, data: result.data, message: 'Akun pengguna berhasil dihapus' });
  } catch (err) {
    next(err);
  }
}

export async function getStats(_req: Request, res: Response, next: NextFunction) {
  try {
    const stats = await adminService.getStats();
    res.json({ success: true, data: stats });
  } catch (err) {
    next(err);
  }
}

export async function getPendingPlaces(_req: Request, res: Response, next: NextFunction) {
  try {
    const places = await adminService.getPendingPlaces();
    res.json({ success: true, data: places });
  } catch (err) {
    next(err);
  }
}

export async function verifyPlace(req: Request, res: Response, next: NextFunction) {
  try {
    const place = await adminService.setPlaceStatus(req.params.id, 'VERIFIED');
    res.json({ success: true, data: place, message: 'Tempat berhasil diverifikasi' });
  } catch (err) {
    next(err);
  }
}

export async function rejectPlace(req: Request, res: Response, next: NextFunction) {
  try {
    const place = await adminService.setPlaceStatus(req.params.id, 'REJECTED');
    res.json({ success: true, data: place, message: 'Tempat ditolak' });
  } catch (err) {
    next(err);
  }
}

export async function getUntaggedPlaces(_req: Request, res: Response, next: NextFunction) {
  try {
    const places = await adminService.getUntaggedPlaces();
    res.json({ success: true, data: places });
  } catch (err) {
    next(err);
  }
}

export async function updatePlaceTags(req: Request, res: Response, next: NextFunction) {
  try {
    const updated = await adminService.updatePlaceTags(req.params.id, req.body, (req as any).user?.id);
    res.json({ success: true, data: updated, message: 'Tag tempat diperbarui' });
  } catch (err) {
    next(err);
  }
}

export async function updatePlacePhotos(req: Request, res: Response, next: NextFunction) {
  try {
    const photos = Array.isArray(req.body?.photos) ? req.body.photos : [];
    const updated = await adminService.updatePlacePhotos(req.params.id, photos, (req as any).user?.id);
    res.json({ success: true, data: updated, message: 'Foto tempat diperbarui' });
  } catch (err) {
    next(err);
  }
}

export async function listReports(req: Request, res: Response, next: NextFunction) {
  try {
    const status = (req.query.status as any) ?? 'OPEN';
    const reports = await adminService.listReports(status);
    res.json({ success: true, data: reports });
  } catch (err) {
    next(err);
  }
}

export async function resolveReport(req: Request, res: Response, next: NextFunction) {
  try {
    const report = await adminService.resolveReport(req.params.id);
    res.json({ success: true, data: report, message: 'Laporan diselesaikan' });
  } catch (err) {
    next(err);
  }
}

export async function hideReview(req: Request, res: Response, next: NextFunction) {
  try {
    const review = await adminService.hideReview(req.params.id);
    res.json({ success: true, data: review, message: 'Ulasan disembunyikan' });
  } catch (err) {
    next(err);
  }
}

export async function getConfig(_req: Request, res: Response, next: NextFunction) {
  try {
    const data = await adminService.getConfig();
    res.json({ success: true, data });
  } catch (err) {
    next(err);
  }
}

export async function updateConfig(req: Request, res: Response, next: NextFunction) {
  try {
    const { weights, weatherRules } = req.body;
    if (weights) {
      const sum =
        (Number(weights.taste) || 0) +
        (Number(weights.weather) || 0) +
        (Number(weights.time) || 0) +
        (Number(weights.distance) || 0) +
        (Number(weights.budget) || 0);

      if (Math.abs(sum - 1.0) > 0.02) {
        res.status(400).json({
          success: false,
          error: { message: `Total bobot harus 1.0 (saat ini ${sum.toFixed(2)})` },
        });
        return;
      }
    }

    await adminService.saveConfig(weights, weatherRules);
    res.json({ success: true, message: 'Konfigurasi berhasil disimpan' });
  } catch (err) {
    next(err);
  }
}

export async function importPlacesApi(req: Request, res: Response, next: NextFunction) {
  try {
    const { city, keywords, mode, selectedItems, demo, source } = req.body as ImportPlacesBody;

    if (!city || typeof city !== 'string') {
      res.status(400).json({ success: false, error: { message: 'city wajib diisi' } });
      return;
    }
    if (!Array.isArray(keywords) || keywords.length === 0) {
      res.status(400).json({ success: false, error: { message: 'keywords wajib diisi (array)' } });
      return;
    }

    if (!mode || mode === 'preview') {
      const apiKey = process.env.GOOGLE_PLACES_API_KEY ?? '';
      const isDemo = demo === true;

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

      const items =
        isDemo || !apiKey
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
        message:
          isDemo || !apiKey
            ? `[Mode Simulasi] ${items.length} tempat ditemukan untuk demo`
            : `Preview: ${items.length} tempat ditemukan, ${items.filter((i) => i.isDuplicate).length} duplikat`,
      });
      return;
    }

    if (mode === 'commit') {
      if (!Array.isArray(selectedItems) || selectedItems.length === 0) {
        res.status(400).json({
          success: false,
          error: { message: 'selectedItems wajib diisi untuk mode commit' },
        });
        return;
      }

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
}

export async function getImportQueue(_req: Request, res: Response, next: NextFunction) {
  try {
    const places = await adminService.getImportQueue();
    res.json({
      success: true,
      data: places,
      message: `${places.length} tempat menunggu di antrean`,
    });
  } catch (err) {
    next(err);
  }
}
