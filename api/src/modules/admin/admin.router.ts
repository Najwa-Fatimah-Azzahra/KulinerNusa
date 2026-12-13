import { Router } from 'express';
import { authenticate, requireRole } from '../../middleware/authenticate';
import * as controller from './admin.controller';

const router = Router();

// Semua endpoint admin wajib login dan memiliki role ADMIN
router.use(authenticate, requireRole('ADMIN'));

router.get('/users', controller.listUsers);
router.patch('/users/:id/role', controller.updateUserRole);
router.delete('/users/:id', controller.deleteUser);

router.get('/stats', controller.getStats);

router.get('/places/pending', controller.getPendingPlaces);
router.patch('/places/:id/verify', controller.verifyPlace);
router.patch('/places/:id/reject', controller.rejectPlace);
router.get('/admin/places/untagged', controller.getUntaggedPlaces);
router.get('/places/untagged', controller.getUntaggedPlaces);
router.patch('/places/:id/tags', controller.updatePlaceTags);
router.patch('/places/:id/photos', controller.updatePlacePhotos);

router.get('/reports', controller.listReports);
router.patch('/reports/:id/resolve', controller.resolveReport);
router.patch('/reviews/:id/hide', controller.hideReview);

router.get('/config', controller.getConfig);
router.put('/config', controller.updateConfig);

router.post('/import/places-api', controller.importPlacesApi);
router.get('/import/queue', controller.getImportQueue);

export default router;
