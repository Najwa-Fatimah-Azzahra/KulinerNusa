import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate';
import * as controller from './favorites.controller';

const router = Router();

router.get('/', authenticate, controller.listFavorites);
router.put('/:placeId', authenticate, controller.addFavorite);
router.delete('/:placeId', authenticate, controller.removeFavorite);

export default router;
