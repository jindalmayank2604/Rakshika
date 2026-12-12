import { Router } from 'express';
import {
  getSafetyLocations,
  submitSafetyRating,
  getSafetyRoutes,
  getSafetyTips,
  getIncidentCategories
} from '../controllers/safetyController.js';
import { authenticateToken } from '../middleware/authMiddleware.js';

const router = Router();

router.get('/locations', getSafetyLocations);
router.post('/ratings', authenticateToken, submitSafetyRating);
router.get('/routes', getSafetyRoutes);
router.get('/tips', getSafetyTips);
router.get('/categories', getIncidentCategories);

export default router;
