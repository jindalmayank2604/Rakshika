-- ============================================================================
-- WeSafe: Views (CREATE VIEW, SELECT, Updatable View UPDATE, DROP VIEW)
-- ============================================================================

USE wesafe_db;

-- 1. active_users_view (Updatable simple view over users)
CREATE OR REPLACE VIEW active_users_view AS
SELECT id, name, email, phone, role, created_at
FROM users
WHERE is_active = TRUE;

-- 2. recent_incidents_view
CREATE OR REPLACE VIEW recent_incidents_view AS
SELECT ir.id, ir.title, ic.category_name AS category, ir.city, ir.address,
       ir.severity, ir.status, ir.verification_status, ir.latitude, ir.longitude,
       COALESCE(u.name, 'Community Member') AS reporter_name, ir.created_at
FROM incident_reports ir
JOIN incident_categories ic ON ir.category_id = ic.id
LEFT JOIN users u ON ir.user_id = u.id
ORDER BY ir.created_at DESC;

-- 3. sos_alerts_view
CREATE OR REPLACE VIEW sos_alerts_view AS
SELECT sa.id AS alert_id, sa.user_id, u.name AS user_name, u.phone AS user_phone,
       sa.alert_status, sa.trigger_method, sa.message, sa.triggered_at, sa.resolved_at,
       al.latitude, al.longitude, al.address
FROM sos_alerts sa
JOIN users u ON sa.user_id = u.id
LEFT JOIN alert_locations al ON sa.id = al.alert_id;

-- 4. unsafe_locations_view
CREATE OR REPLACE VIEW unsafe_locations_view AS
SELECT sl.id AS location_id, sl.location_name, sl.city, sl.area_zone, sl.location_type,
       sl.latitude, sl.longitude, sl.base_safety_score,
       COUNT(ir.id) AS total_incidents,
       SUM(CASE WHEN ir.status <> 'Resolved' THEN 1 ELSE 0 END) AS unresolved_incidents,
       ROUND(COALESCE(AVG(sr.rating_score), 3.0), 2) AS avg_user_rating
FROM safety_locations sl
LEFT JOIN incident_reports ir ON sl.id = ir.location_id
LEFT JOIN safety_ratings sr ON sl.id = sr.location_id
GROUP BY sl.id, sl.location_name, sl.city, sl.area_zone, sl.location_type,
         sl.latitude, sl.longitude, sl.base_safety_score
HAVING COUNT(ir.id) > 0
ORDER BY unresolved_incidents DESC, total_incidents DESC;

-- 5. user_activity_view
CREATE OR REPLACE VIEW user_activity_view AS
SELECT u.id AS user_id, u.name, u.email, u.role, up.home_city,
       (SELECT COUNT(*) FROM incident_reports ir WHERE ir.user_id = u.id) AS reports_count,
       (SELECT COUNT(*) FROM sos_alerts sa WHERE sa.user_id = u.id) AS sos_count,
       (SELECT COUNT(*) FROM emergency_contacts ec WHERE ec.user_id = u.id) AS contacts_count,
       (SELECT COUNT(*) FROM community_posts cp WHERE cp.user_id = u.id) AS posts_count
FROM users u
LEFT JOIN user_profiles up ON u.id = up.user_id;

-- 6. monthly_incident_statistics_view
CREATE OR REPLACE VIEW monthly_incident_statistics_view AS
SELECT DATE_FORMAT(created_at, '%Y-%m') AS month_key,
       COUNT(*) AS total_incidents,
       SUM(CASE WHEN status = 'Resolved' THEN 1 ELSE 0 END) AS resolved_count,
       SUM(CASE WHEN status <> 'Resolved' THEN 1 ELSE 0 END) AS unresolved_count,
       SUM(CASE WHEN severity IN ('High', 'Critical') THEN 1 ELSE 0 END) AS high_critical_count
FROM incident_reports
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY month_key ASC;

-- 7. unresolved_incidents_view
CREATE OR REPLACE VIEW unresolved_incidents_view AS
SELECT ir.id, ir.title, ic.category_name AS category, ir.city, ir.severity,
       ir.status, ir.address, ir.created_at
FROM incident_reports ir
JOIN incident_categories ic ON ir.category_id = ic.id
WHERE ir.status IN ('Pending', 'Submitted', 'Under Review', 'Unresolved', 'Verified')
ORDER BY FIELD(ir.severity, 'Critical', 'High', 'Medium', 'Low'), ir.created_at DESC;

-- Demonstration: SELECT from views
SELECT * FROM active_users_view LIMIT 5;
SELECT * FROM unsafe_locations_view LIMIT 5;
SELECT * FROM monthly_incident_statistics_view;

-- Demonstration: UPDATE through an updatable view (active_users_view has 1:1 row mapping, no GROUP BY/JOIN/DISTINCT)
UPDATE active_users_view
SET name = 'Priya Sharma'
WHERE id = 2;

-- Demonstration: CREATE & DROP temporary view
CREATE OR REPLACE VIEW temp_demo_view AS
SELECT id, title, city FROM incident_reports LIMIT 5;
SELECT * FROM temp_demo_view;
DROP VIEW IF EXISTS temp_demo_view;
