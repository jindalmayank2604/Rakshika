import { query } from '../config/db.js';

export const getSafetyLocations = async (req, res, next) => {
  try {
    const { city, type } = req.query;
    let sql = `
      SELECT
        sl.*,
        sl.location_name AS name,
        sl.location_type AS type,
        calculate_safety_score(sl.id) AS dynamic_safety_score,
        get_location_risk_level(calculate_safety_score(sl.id)) AS risk_level,
        ROUND(COALESCE((SELECT AVG(sr.rating_score) FROM safety_ratings sr WHERE sr.location_id = sl.id), 4.0), 2) AS avg_rating,
        (SELECT COUNT(*) FROM incident_reports ir WHERE ir.location_id = sl.id AND ir.status <> 'Resolved') AS active_incidents_count
      FROM safety_locations sl
      WHERE 1=1
    `;
    const params = [];

    if (city && city !== 'All') {
      sql += ' AND sl.city = ?';
      params.push(city);
    }
    if (type && type !== 'All') {
      sql += ' AND sl.location_type = ?';
      params.push(type);
    }

    sql += ' ORDER BY dynamic_safety_score DESC, sl.id ASC';

    const result = await query(sql, params);
    return res.status(200).json({ success: true, data: result.rows });
  } catch (error) {
    next(error);
  }
};

export const submitSafetyRating = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { location_id, rating_score, lighting_score, crowd_safety_score, review_comment } = req.body;

    if (!location_id || !rating_score) {
      return res.status(400).json({ success: false, message: 'location_id and rating_score are required.' });
    }

    await query(
      `INSERT INTO safety_ratings (location_id, user_id, rating_score, lighting_score, crowd_safety_score, review_comment)
       VALUES (?, ?, ?, ?, ?, ?)
       ON DUPLICATE KEY UPDATE
         rating_score = VALUES(rating_score),
         lighting_score = VALUES(lighting_score),
         crowd_safety_score = VALUES(crowd_safety_score),
         review_comment = VALUES(review_comment)`,
      [
        location_id,
        userId,
        rating_score,
        lighting_score || rating_score,
        crowd_safety_score || rating_score,
        review_comment || null
      ]
    );

    return res.status(201).json({ success: true, message: 'Safety rating saved to MySQL.' });
  } catch (error) {
    next(error);
  }
};

export const getSafetyRoutes = async (req, res, next) => {
  try {
    const { city } = req.query;
    let sql = 'SELECT * FROM safety_routes WHERE 1=1';
    const params = [];
    if (city && city !== 'All') {
      sql += ' AND city = ?';
      params.push(city);
    }
    sql += ' ORDER BY safety_score DESC, id ASC';

    const routesRes = await query(sql, params);
    const segmentsRes = await query('SELECT * FROM route_segments ORDER BY route_id ASC, segment_order ASC');

    const segMap = {};
    for (const seg of segmentsRes.rows) {
      if (!segMap[seg.route_id]) segMap[seg.route_id] = [];
      segMap[seg.route_id].push(seg);
    }

    const routes = routesRes.rows.map((r) => ({
      ...r,
      segments: segMap[r.id] || []
    }));

    return res.status(200).json({ success: true, data: routes });
  } catch (error) {
    next(error);
  }
};

export const getSafetyTips = async (req, res, next) => {
  try {
    const result = await query(
      'SELECT id, title, tip_content AS tip, category, priority_order FROM safety_tips WHERE is_active = TRUE ORDER BY priority_order ASC, id ASC'
    );
    return res.status(200).json({ success: true, data: result.rows });
  } catch (error) {
    next(error);
  }
};

export const getIncidentCategories = async (req, res, next) => {
  try {
    const result = await query('SELECT * FROM incident_categories ORDER BY id ASC');
    return res.status(200).json({ success: true, data: result.rows });
  } catch (error) {
    next(error);
  }
};
