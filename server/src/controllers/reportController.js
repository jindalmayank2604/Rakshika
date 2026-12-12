import { query, withTransaction } from '../config/db.js';
import { classifyIncidentText } from '../services/geminiService.js';

export const getAllReports = async (req, res, next) => {
  try {
    const { category, severity, status, search, verifiedOnly, city } = req.query;

    let sql = `
      SELECT
        r.id,
        r.user_id,
        r.category_id,
        r.location_id,
        r.title,
        ic.category_name AS category,
        r.description,
        (SELECT ia.file_url FROM incident_attachments ia WHERE ia.incident_id = r.id ORDER BY ia.id ASC LIMIT 1) AS image_url,
        r.latitude,
        r.longitude,
        r.address,
        r.city,
        r.severity,
        r.status,
        r.verification_status,
        r.ai_summary,
        r.ai_severity_score,
        r.created_at,
        r.updated_at,
        COALESCE(u.name, 'Community Member') AS user_name
      FROM incident_reports r
      JOIN incident_categories ic ON r.category_id = ic.id
      LEFT JOIN users u ON r.user_id = u.id
      WHERE 1=1
    `;
    const params = [];

    if (category && category !== 'All' && category !== 'all') {
      sql += ' AND ic.category_name = ?';
      params.push(category);
    }
    if (severity && severity !== 'All' && severity !== 'all') {
      sql += ' AND r.severity = ?';
      params.push(severity);
    }
    if (status && status !== 'All' && status !== 'all') {
      sql += ' AND r.status = ?';
      params.push(status);
    }
    if (city && city !== 'All' && city !== 'all') {
      sql += ' AND r.city = ?';
      params.push(city);
    }
    if (verifiedOnly === 'true') {
      sql += " AND (r.status = 'Verified' OR LOWER(r.verification_status) LIKE '%verified%')";
    }
    if (search) {
      sql += ' AND (LOWER(r.title) LIKE LOWER(?) OR LOWER(r.address) LIKE LOWER(?) OR LOWER(r.description) LIKE LOWER(?) OR LOWER(r.city) LIKE LOWER(?))';
      const pattern = `%${search}%`;
      params.push(pattern, pattern, pattern, pattern);
    }

    sql += ' ORDER BY r.created_at DESC';

    const result = await query(sql, params);

    return res.status(200).json({
      success: true,
      count: result.rows.length,
      data: result.rows
    });
  } catch (error) {
    next(error);
  }
};

export const getReportById = async (req, res, next) => {
  try {
    const reportId = parseInt(req.params.id, 10);
    if (isNaN(reportId)) {
      return res.status(400).json({ success: false, message: 'Invalid incident ID.' });
    }

    const result = await query(
      `SELECT
        r.*,
        ic.category_name AS category,
        (SELECT ia.file_url FROM incident_attachments ia WHERE ia.incident_id = r.id ORDER BY ia.id ASC LIMIT 1) AS image_url,
        COALESCE(u.name, 'Community Member') AS user_name
      FROM incident_reports r
      JOIN incident_categories ic ON r.category_id = ic.id
      LEFT JOIN users u ON r.user_id = u.id
      WHERE r.id = ?`,
      [reportId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Report not found.' });
    }

    return res.status(200).json({
      success: true,
      data: result.rows[0]
    });
  } catch (error) {
    next(error);
  }
};

export const createReport = async (req, res, next) => {
  try {
    if (!req.user || !req.user.id) {
      return res.status(401).json({
        success: false,
        message: 'Sign in to submit a community safety report.'
      });
    }

    const userId = req.user.id;
    const { title, category, description, image_url, latitude, longitude, address, city, severity, ai_summary } = req.body;

    if (!title || !category || !description || latitude === undefined || longitude === undefined) {
      return res.status(400).json({
        success: false,
        message: 'Please provide title, category, description, and location coordinates.'
      });
    }

    const parsedLat = parseFloat(latitude);
    const parsedLng = parseFloat(longitude);

    if (isNaN(parsedLat) || isNaN(parsedLng)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid latitude or longitude.'
      });
    }

    let summaryText = ai_summary || '';
    if (!summaryText) {
      try {
        const aiAnalysis = await classifyIncidentText(description, category);
        summaryText = aiAnalysis.summary || '';
      } catch {
        summaryText = 'Community hazard logged.';
      }
    }

    const createdReport = await withTransaction(async (txQuery) => {
      // Resolve category_id
      const catRes = await txQuery(
        'SELECT id FROM incident_categories WHERE category_name = ? LIMIT 1',
        [category]
      );
      const categoryId = catRes.rows.length > 0 ? catRes.rows[0].id : 9;

      // Resolve nearest safety_location within ~2km if any
      const locRes = await txQuery(
        `SELECT id FROM safety_locations
         WHERE ABS(latitude - ?) <= 0.02 AND ABS(longitude - ?) <= 0.02
         ORDER BY (ABS(latitude - ?) + ABS(longitude - ?)) ASC
         LIMIT 1`,
        [parsedLat, parsedLng, parsedLat, parsedLng]
      );
      const locationId = locRes.rows.length > 0 ? locRes.rows[0].id : null;

      // Check 1km proximity consensus (reports within 1km of same category in last 14 days)
      const proximityMatches = await txQuery(
        `SELECT id
         FROM incident_reports
         WHERE category_id = ?
           AND ABS(latitude - ?) <= 0.009
           AND ABS(longitude - ?) <= 0.009
           AND status = 'Unresolved'
           AND created_at >= DATE_SUB(NOW(), INTERVAL 14 DAY)`,
        [categoryId, parsedLat, parsedLng]
      );

      const initialStatus = 'Unresolved';
      const verificationStatus = 'Publicly Live';
      let effectiveSeverity = severity || 'Medium';

      if (proximityMatches.rows.length > 0) {
        effectiveSeverity = 'High';
        summaryText = `${summaryText} • [Priority Boosted: 2+ community reports within 1km]`;

        const matchingIds = proximityMatches.rows.map((r) => r.id);
        await txQuery(
          `UPDATE incident_reports
           SET severity = 'High',
               updated_at = CURRENT_TIMESTAMP
           WHERE id IN (?)`,
          [matchingIds]
        );
      }

      const insertRes = await txQuery(
        `INSERT INTO incident_reports
          (user_id, category_id, location_id, title, description, latitude, longitude, address, city, severity, status, verification_status, ai_summary, is_demo)
         VALUES
          (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, FALSE)`,
        [
          userId,
          categoryId,
          locationId,
          title.trim(),
          description.trim(),
          parsedLat,
          parsedLng,
          address ? address.trim() : 'Detected Location',
          city ? city.trim() : 'Chandigarh',
          effectiveSeverity,
          initialStatus,
          verificationStatus,
          summaryText
        ]
      );

      const incidentId = insertRes.insertId;

      if (image_url) {
        await txQuery(
          'INSERT INTO incident_attachments (incident_id, file_url, file_type) VALUES (?, ?, ?)',
          [incidentId, image_url, 'image']
        );
      }

      const fetched = await txQuery(
        `SELECT r.*, ic.category_name AS category,
                (SELECT ia.file_url FROM incident_attachments ia WHERE ia.incident_id = r.id ORDER BY ia.id ASC LIMIT 1) AS image_url
         FROM incident_reports r
         JOIN incident_categories ic ON r.category_id = ic.id
         WHERE r.id = ?`,
        [incidentId]
      );

      return {
        ...fetched.rows[0],
        user_name: req.user.name || 'Community Member'
      };
    });

    return res.status(201).json({
      success: true,
      message: 'Thank you for helping make your community safer. Your report has been directly registered and is live on the global map.',
      data: createdReport
    });
  } catch (error) {
    next(error);
  }
};

export const updateReport = async (req, res, next) => {
  try {
    const reportId = parseInt(req.params.id, 10);
    const userId = req.user.id;
    const userRole = req.user.role;

    const check = await query('SELECT * FROM incident_reports WHERE id = ?', [reportId]);
    if (check.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Report not found.' });
    }

    const report = check.rows[0];
    if (report.user_id !== userId && userRole !== 'admin') {
      return res.status(403).json({ success: false, message: 'Unauthorized to modify this report.' });
    }

    const { title, category, description, severity, address } = req.body;
    let categoryId = null;
    if (category) {
      const catRes = await query('SELECT id FROM incident_categories WHERE category_name = ? LIMIT 1', [category]);
      if (catRes.rows.length > 0) categoryId = catRes.rows[0].id;
    }

    await query(
      `UPDATE incident_reports
       SET title = COALESCE(?, title),
           category_id = COALESCE(?, category_id),
           description = COALESCE(?, description),
           severity = COALESCE(?, severity),
           address = COALESCE(?, address),
           updated_at = CURRENT_TIMESTAMP
       WHERE id = ?`,
      [title || null, categoryId, description || null, severity || null, address || null, reportId]
    );

    const updated = await query(
      `SELECT r.*, ic.category_name AS category
       FROM incident_reports r
       JOIN incident_categories ic ON r.category_id = ic.id
       WHERE r.id = ?`,
      [reportId]
    );

    return res.status(200).json({
      success: true,
      message: 'Report updated successfully.',
      data: updated.rows[0]
    });
  } catch (error) {
    next(error);
  }
};

export const deleteReport = async (req, res, next) => {
  try {
    const reportId = parseInt(req.params.id, 10);
    const userId = req.user.id;
    const userRole = req.user.role;

    const check = await query('SELECT * FROM incident_reports WHERE id = ?', [reportId]);
    if (check.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Report not found.' });
    }

    const report = check.rows[0];
    if (report.user_id !== userId && userRole !== 'admin') {
      return res.status(403).json({ success: false, message: 'Unauthorized to delete this report.' });
    }

    await query('DELETE FROM incident_reports WHERE id = ?', [reportId]);

    return res.status(200).json({
      success: true,
      message: 'Report deleted successfully.'
    });
  } catch (error) {
    next(error);
  }
};

export const checkDuplicates = async (req, res, next) => {
  try {
    const { category, latitude, longitude } = req.body;
    const lat = parseFloat(latitude);
    const lng = parseFloat(longitude);

    if (isNaN(lat) || isNaN(lng)) {
      return res.status(200).json({ success: true, hasPotentialDuplicate: false, duplicates: [] });
    }

    const result = await query(
      `SELECT r.*, ic.category_name AS category
       FROM incident_reports r
       JOIN incident_categories ic ON r.category_id = ic.id
       WHERE ic.category_name = ?
         AND ABS(r.latitude - ?) < 0.005
         AND ABS(r.longitude - ?) < 0.005
         AND r.created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
       LIMIT 5`,
      [category, lat, lng]
    );

    return res.status(200).json({
      success: true,
      hasPotentialDuplicate: result.rows.length > 0,
      duplicates: result.rows
    });
  } catch (error) {
    next(error);
  }
};
