import { query, withTransaction } from '../config/db.js';

export const triggerSosAlert = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { latitude, longitude, address, trigger_method, message } = req.body;

    const lat = parseFloat(latitude ?? 30.5161);
    const lng = parseFloat(longitude ?? 76.6598);

    const sosResult = await withTransaction(async (txQuery) => {
      const insertAlert = await txQuery(
        `INSERT INTO sos_alerts (user_id, alert_status, trigger_method, message, is_demo)
         VALUES (?, 'Active', ?, ?, FALSE)`,
        [
          userId,
          trigger_method || 'HoldButton',
          message || 'Emergency SOS Triggered'
        ]
      );
      const alertId = insertAlert.insertId;

      await txQuery(
        `INSERT INTO alert_locations (alert_id, latitude, longitude, address, accuracy_meters)
         VALUES (?, ?, ?, ?, 10.00)`,
        [alertId, isNaN(lat) ? 30.5161 : lat, isNaN(lng) ? 76.6598 : lng, address || 'Live GPS Location']
      );

      // Fetch user's emergency contacts and log mock SMS notifications
      const contactsRes = await txQuery(
        'SELECT id, name, phone, relationship FROM emergency_contacts WHERE user_id = ?',
        [userId]
      );

      for (const c of contactsRes.rows) {
        await txQuery(
          `INSERT INTO notifications (user_id, alert_id, title, message, type, delivery_channel, delivery_status)
           VALUES (?, ?, ?, ?, 'sos_alert', 'mock_sms', 'Delivered (Mock)')`,
          [
            userId,
            alertId,
            `SOS Mock SMS -> ${c.name}`,
            `Mock emergency SMS dispatched to ${c.name} (${c.phone}) with GPS (${lat.toFixed(4)}, ${lng.toFixed(4)}).`
          ]
        );
      }

      const alertRow = await txQuery('SELECT * FROM sos_alerts_view WHERE alert_id = ?', [alertId]);
      return {
        alert: alertRow.rows[0],
        notifiedContacts: contactsRes.rows.map((c) => ({
          name: c.name,
          phone: c.phone,
          status: 'Delivered (Mock SMS)'
        }))
      };
    });

    return res.status(201).json({
      success: true,
      message: 'SOS alert recorded in MySQL with mock emergency notifications.',
      data: sosResult
    });
  } catch (error) {
    next(error);
  }
};

export const getMySosAlerts = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const result = await query(
      'SELECT * FROM sos_alerts_view WHERE user_id = ? ORDER BY triggered_at DESC LIMIT 25',
      [userId]
    );
    return res.status(200).json({
      success: true,
      data: result.rows
    });
  } catch (error) {
    next(error);
  }
};

export const updateSosStatus = async (req, res, next) => {
  try {
    const alertId = parseInt(req.params.id, 10);
    const { alert_status } = req.body;
    const userId = req.user.id;
    const isAdmin = req.user.role === 'admin';

    const allowed = ['Active', 'Acknowledged', 'Resolved', 'Cancelled'];
    if (!allowed.includes(alert_status)) {
      return res.status(400).json({ success: false, message: 'Invalid alert_status.' });
    }

    const sql = isAdmin
      ? `UPDATE sos_alerts SET alert_status = ?, resolved_at = IF(? IN ('Resolved','Cancelled'), CURRENT_TIMESTAMP, NULL) WHERE id = ?`
      : `UPDATE sos_alerts SET alert_status = ?, resolved_at = IF(? IN ('Resolved','Cancelled'), CURRENT_TIMESTAMP, NULL) WHERE id = ? AND user_id = ?`;

    const params = isAdmin ? [alert_status, alert_status, alertId] : [alert_status, alert_status, alertId, userId];
    const result = await query(sql, params);

    if (result.affectedRows === 0) {
      return res.status(404).json({ success: false, message: 'SOS alert not found or unauthorized.' });
    }

    return res.status(200).json({
      success: true,
      message: `SOS alert #${alertId} marked as ${alert_status}.`
    });
  } catch (error) {
    next(error);
  }
};
