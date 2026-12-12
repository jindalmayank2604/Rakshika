import { query, withTransaction } from '../config/db.js';

export const getAdminStats = async (req, res, next) => {
  try {
    const [
      totalsRes,
      catRes,
      cityRes,
      monthlyRes,
      unsafeLocRes,
      recentSosRes,
      userActivityRes
    ] = await Promise.all([
      query(`
        SELECT
          (SELECT COUNT(*) FROM users) AS totalUsers,
          (SELECT COUNT(*) FROM incident_reports) AS totalReports,
          (SELECT COUNT(*) FROM incident_reports WHERE status IN ('Pending', 'Submitted', 'Under Review', 'Unresolved')) AS pendingReview,
          (SELECT COUNT(*) FROM incident_reports WHERE status = 'Verified') AS verifiedReports,
          (SELECT COUNT(*) FROM incident_reports WHERE status = 'Resolved') AS resolvedReports,
          (SELECT COUNT(*) FROM incident_reports WHERE severity IN ('High', 'Critical')) AS highSeverityCount,
          (SELECT COUNT(*) FROM sos_alerts) AS totalSosAlerts,
          (SELECT COUNT(*) FROM sos_alerts WHERE alert_status IN ('Active', 'Acknowledged')) AS activeSosAlerts,
          (SELECT COUNT(*) FROM emergency_contacts) AS totalEmergencyContacts,
          (SELECT COUNT(*) FROM community_posts) AS totalCommunityPosts,
          (SELECT ROUND(AVG(rating_score), 2) FROM safety_ratings) AS avgSafetyScore
      `),
      query(`
        SELECT ic.category_name AS name, COUNT(ir.id) AS count, ic.color_hex AS color
        FROM incident_categories ic
        LEFT JOIN incident_reports ir ON ic.id = ir.category_id
        GROUP BY ic.id, ic.category_name, ic.color_hex
        ORDER BY count DESC
      `),
      query(`
        SELECT city, COUNT(*) AS total,
               SUM(CASE WHEN status = 'Resolved' THEN 1 ELSE 0 END) AS resolved,
               SUM(CASE WHEN status <> 'Resolved' THEN 1 ELSE 0 END) AS unresolved
        FROM incident_reports
        GROUP BY city
        ORDER BY total DESC
      `),
      query('SELECT * FROM monthly_incident_statistics_view'),
      query('SELECT * FROM unsafe_locations_view LIMIT 8'),
      query('SELECT * FROM sos_alerts_view ORDER BY triggered_at DESC LIMIT 10'),
      query('SELECT * FROM user_activity_view ORDER BY reports_count DESC, sos_count DESC LIMIT 10')
    ]);

    const t = totalsRes.rows[0] || {};
    const totalReports = Number(t.totalReports || 0);
    const resolvedReports = Number(t.resolvedReports || 0);
    const resolutionRate = totalReports > 0 ? `${Math.round((resolvedReports / totalReports) * 100)}%` : '100%';

    return res.status(200).json({
      success: true,
      stats: {
        totalUsers: Number(t.totalUsers || 0),
        totalReports,
        pendingReview: Number(t.pendingReview || 0),
        verifiedReports: Number(t.verifiedReports || 0),
        resolvedReports,
        unresolvedReports: totalReports - resolvedReports,
        highSeverityCount: Number(t.highSeverityCount || 0),
        totalSosAlerts: Number(t.totalSosAlerts || 0),
        activeSosAlerts: Number(t.activeSosAlerts || 0),
        totalEmergencyContacts: Number(t.totalEmergencyContacts || 0),
        totalCommunityPosts: Number(t.totalCommunityPosts || 0),
        avgSafetyScore: Number(t.avgSafetyScore || 0),
        activeUsers: Number(t.totalUsers || 0),
        resolutionRate
      },
      categoryDistribution: catRes.rows.map((r) => ({
        name: r.name,
        count: Number(r.count),
        color: r.color || '#a26769'
      })),
      cityDistribution: cityRes.rows,
      monthlyTrends: monthlyRes.rows,
      unsafeLocations: unsafeLocRes.rows,
      recentSosAlerts: recentSosRes.rows,
      userActivity: userActivityRes.rows
    });
  } catch (error) {
    next(error);
  }
};

export const updateReportStatus = async (req, res, next) => {
  try {
    const reportId = parseInt(req.params.id, 10);
    const { status, verification_status, notes } = req.body;
    const adminId = req.user.id;

    if (isNaN(reportId)) {
      return res.status(400).json({ success: false, message: 'Invalid report ID.' });
    }

    const updatedReport = await withTransaction(async (txQuery) => {
      const prevReportRes = await txQuery('SELECT status FROM incident_reports WHERE id = ?', [reportId]);
      if (prevReportRes.rows.length === 0) {
        return null;
      }
      const previousStatus = prevReportRes.rows[0].status;

      await txQuery(
        `UPDATE incident_reports
         SET status = COALESCE(?, status),
             verification_status = COALESCE(?, verification_status),
             updated_at = CURRENT_TIMESTAMP
         WHERE id = ?`,
        [status || null, verification_status || null, reportId]
      );

      await txQuery(
        `INSERT INTO audit_logs (admin_id, incident_id, previous_status, new_status, action_type, action_note)
         VALUES (?, ?, ?, ?, 'STATUS_CHANGE', ?)`,
        [adminId, reportId, previousStatus, status || previousStatus, notes || null]
      );

      const resRows = await txQuery(
        `SELECT r.*, ic.category_name AS category
         FROM incident_reports r
         JOIN incident_categories ic ON r.category_id = ic.id
         WHERE r.id = ?`,
        [reportId]
      );
      return resRows.rows[0];
    });

    if (!updatedReport) {
      return res.status(404).json({ success: false, message: 'Report not found.' });
    }

    return res.status(200).json({
      success: true,
      message: `Report #${reportId} status successfully updated to "${status}".`,
      data: updatedReport
    });
  } catch (error) {
    next(error);
  }
};
