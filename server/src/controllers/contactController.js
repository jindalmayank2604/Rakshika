import { query, withTransaction } from '../config/db.js';

export const getContacts = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const result = await query(
      'SELECT * FROM emergency_contacts WHERE user_id = ? ORDER BY is_primary DESC, created_at DESC',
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

export const addContact = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { name, phone, relationship, is_primary } = req.body;

    if (!name || !phone || !relationship) {
      return res.status(400).json({ success: false, message: 'Name, phone, and relationship are required.' });
    }

    const contact = await withTransaction(async (txQuery) => {
      if (is_primary) {
        await txQuery('UPDATE emergency_contacts SET is_primary = FALSE WHERE user_id = ?', [userId]);
      }

      const insertRes = await txQuery(
        `INSERT INTO emergency_contacts (user_id, name, phone, relationship, is_primary, is_demo)
         VALUES (?, ?, ?, ?, ?, FALSE)`,
        [userId, name.trim(), phone.trim(), relationship.trim(), Boolean(is_primary)]
      );

      const rowsRes = await txQuery('SELECT * FROM emergency_contacts WHERE id = ?', [insertRes.insertId]);
      return rowsRes.rows[0];
    });

    return res.status(201).json({
      success: true,
      message: 'Emergency contact added successfully.',
      data: contact
    });
  } catch (error) {
    next(error);
  }
};

export const updateContact = async (req, res, next) => {
  try {
    const contactId = parseInt(req.params.id, 10);
    const userId = req.user.id;
    const { name, phone, relationship, is_primary } = req.body;

    const updated = await withTransaction(async (txQuery) => {
      if (is_primary) {
        await txQuery('UPDATE emergency_contacts SET is_primary = FALSE WHERE user_id = ?', [userId]);
      }

      const updateRes = await txQuery(
        `UPDATE emergency_contacts
         SET name = COALESCE(?, name),
             phone = COALESCE(?, phone),
             relationship = COALESCE(?, relationship),
             is_primary = COALESCE(?, is_primary)
         WHERE id = ? AND user_id = ?`,
        [
          name ? name.trim() : null,
          phone ? phone.trim() : null,
          relationship ? relationship.trim() : null,
          is_primary !== undefined ? Boolean(is_primary) : null,
          contactId,
          userId
        ]
      );

      if (updateRes.affectedRows === 0) {
        return null;
      }

      const rowsRes = await txQuery('SELECT * FROM emergency_contacts WHERE id = ?', [contactId]);
      return rowsRes.rows[0];
    });

    if (!updated) {
      return res.status(404).json({ success: false, message: 'Contact not found or unauthorized.' });
    }

    return res.status(200).json({
      success: true,
      message: 'Contact updated successfully.',
      data: updated
    });
  } catch (error) {
    next(error);
  }
};

export const deleteContact = async (req, res, next) => {
  try {
    const contactId = parseInt(req.params.id, 10);
    const userId = req.user.id;

    const result = await query('DELETE FROM emergency_contacts WHERE id = ? AND user_id = ?', [contactId, userId]);

    if (result.affectedRows === 0) {
      return res.status(404).json({ success: false, message: 'Contact not found or unauthorized.' });
    }

    return res.status(200).json({
      success: true,
      message: 'Contact removed successfully.'
    });
  } catch (error) {
    next(error);
  }
};
