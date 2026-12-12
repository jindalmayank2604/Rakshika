import { Router } from 'express';
import {
  getCommunityPosts,
  createCommunityPost,
  addPostComment,
  upvotePost
} from '../controllers/communityController.js';
import { authenticateToken } from '../middleware/authMiddleware.js';

const router = Router();

router.get('/posts', getCommunityPosts);
router.post('/posts', authenticateToken, createCommunityPost);
router.post('/posts/:id/comments', authenticateToken, addPostComment);
router.post('/posts/:id/upvote', authenticateToken, upvotePost);

export default router;
