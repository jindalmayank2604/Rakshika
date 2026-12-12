import { Router } from 'express';
import { triggerSosAlert, getMySosAlerts, updateSosStatus } from '../controllers/sosController.js';
import { authenticateToken } from '../middleware/authMiddleware.js';

const router = Router();
router.use(authenticateToken);

router.post('/', triggerSosAlert);
router.get('/', getMySosAlerts);
router.put('/:id/status', updateSosStatus);

export default router;
