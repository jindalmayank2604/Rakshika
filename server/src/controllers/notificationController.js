import { query } from '../config/db.js';

export const getNotifications = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const result = await query(
      `SELECT * FROM notifications
       WHERE user_id = ?
       ORDER BY created_at DESC
       LIMIT 50`,
      [userId]
    );
    return res.status(200).json({ success: true, data: result.rows });
  } catch (error) {
    next(error);
  }
};

export const markNotificationRead = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const notifId = parseInt(req.params.id, 10);

    await query(
      `UPDATE notifications
       SET is_read = TRUE, delivery_status = 'Read'
       WHERE id = ? AND user_id = ?`,
      [notifId, userId]
    );

    return res.status(200).json({ success: true, message: 'Notification marked as read.' });
  } catch (error) {
    next(error);
  }
};

export const markAllNotificationsRead = async (req, res, next) => {
  try {
    const userId = req.user.id;
    await query(
      `UPDATE notifications
       SET is_read = TRUE, delivery_status = 'Read'
       WHERE user_id = ? AND is_read = FALSE`,
      [userId]
    );
    return res.status(200).json({ success: true, message: 'All notifications marked as read.' });
  } catch (error) {
    next(error);
  }
};
