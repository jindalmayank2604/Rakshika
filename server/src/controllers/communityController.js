import { query } from '../config/db.js';

export const getCommunityPosts = async (req, res, next) => {
  try {
    const { city } = req.query;
    let sql = `
      SELECT cp.*, u.name AS author_name, sl.location_name,
             (SELECT COUNT(*) FROM post_comments pc WHERE pc.post_id = cp.id) AS comments_count
      FROM community_posts cp
      JOIN users u ON cp.user_id = u.id
      LEFT JOIN safety_locations sl ON cp.location_id = sl.id
      WHERE 1=1
    `;
    const params = [];
    if (city && city !== 'All') {
      sql += ' AND cp.city = ?';
      params.push(city);
    }
    sql += ' ORDER BY cp.is_pinned DESC, cp.created_at DESC';

    const postsRes = await query(sql, params);
    const commentsRes = await query(
      `SELECT pc.*, u.name AS author_name
       FROM post_comments pc
       JOIN users u ON pc.user_id = u.id
       ORDER BY pc.created_at ASC`
    );

    const commentMap = {};
    for (const c of commentsRes.rows) {
      if (!commentMap[c.post_id]) commentMap[c.post_id] = [];
      commentMap[c.post_id].push(c);
    }

    const posts = postsRes.rows.map((p) => ({
      ...p,
      comments: commentMap[p.id] || []
    }));

    return res.status(200).json({ success: true, data: posts });
  } catch (error) {
    next(error);
  }
};

export const createCommunityPost = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { title, content, post_type, city, location_id } = req.body;

    if (!title || !content) {
      return res.status(400).json({ success: false, message: 'Title and content are required.' });
    }

    const insertRes = await query(
      `INSERT INTO community_posts (user_id, location_id, title, content, post_type, city, is_demo)
       VALUES (?, ?, ?, ?, ?, ?, FALSE)`,
      [userId, location_id || null, title.trim(), content.trim(), post_type || 'Safety Update', city || 'Chandigarh']
    );

    const postRes = await query(
      `SELECT cp.*, u.name AS author_name
       FROM community_posts cp
       JOIN users u ON cp.user_id = u.id
       WHERE cp.id = ?`,
      [insertRes.insertId]
    );

    return res.status(201).json({
      success: true,
      message: 'Community update published.',
      data: { ...postRes.rows[0], comments: [] }
    });
  } catch (error) {
    next(error);
  }
};

export const addPostComment = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const postId = parseInt(req.params.id, 10);
    const { comment_text } = req.body;

    if (!comment_text || !comment_text.trim()) {
      return res.status(400).json({ success: false, message: 'Comment text is required.' });
    }

    const insertRes = await query(
      'INSERT INTO post_comments (post_id, user_id, comment_text) VALUES (?, ?, ?)',
      [postId, userId, comment_text.trim()]
    );

    const commentRes = await query(
      `SELECT pc.*, u.name AS author_name
       FROM post_comments pc
       JOIN users u ON pc.user_id = u.id
       WHERE pc.id = ?`,
      [insertRes.insertId]
    );

    return res.status(201).json({ success: true, data: commentRes.rows[0] });
  } catch (error) {
    next(error);
  }
};

export const upvotePost = async (req, res, next) => {
  try {
    const postId = parseInt(req.params.id, 10);
    await query('UPDATE community_posts SET upvotes_count = upvotes_count + 1 WHERE id = ?', [postId]);
    const resPost = await query('SELECT id, upvotes_count FROM community_posts WHERE id = ?', [postId]);
    return res.status(200).json({ success: true, data: resPost.rows[0] });
  } catch (error) {
    next(error);
  }
};
