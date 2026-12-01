import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate';
import * as controller from './events.controller';

const router = Router();

router.post('/', authenticate, controller.recordEvent);
router.get('/history', authenticate, controller.getHistory);

export default router;
