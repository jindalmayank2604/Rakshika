-- ============================================================================
-- WeSafe: Aggregate Functions and Grouping Queries
-- Demonstrates: COUNT(), SUM(), AVG(), MIN(), MAX(), GROUP BY, HAVING, ORDER BY
-- ============================================================================

USE wesafe_db;

-- 1. Total incidents in each category
SELECT ic.category_name, COUNT(ir.id) AS total_incidents
FROM incident_categories ic
LEFT JOIN incident_reports ir ON ic.id = ir.category_id
GROUP BY ic.id, ic.category_name
ORDER BY total_incidents DESC;

-- 2. Total incidents reported in each city
SELECT city, COUNT(*) AS total_incidents,
       SUM(CASE WHEN status = 'Resolved' THEN 1 ELSE 0 END) AS resolved_count,
       SUM(CASE WHEN status <> 'Resolved' THEN 1 ELSE 0 END) AS unresolved_count
FROM incident_reports
GROUP BY city
ORDER BY total_incidents DESC;

-- 3. Average safety score of each location (from safety_ratings)
SELECT sl.id, sl.location_name, sl.city,
       ROUND(AVG(sr.rating_score), 2) AS avg_user_rating,
       MIN(sr.rating_score) AS min_rating,
       MAX(sr.rating_score) AS max_rating,
       COUNT(sr.id) AS total_reviews
FROM safety_locations sl
LEFT JOIN safety_ratings sr ON sl.id = sr.location_id
GROUP BY sl.id, sl.location_name, sl.city
ORDER BY avg_user_rating DESC;

-- 4. Number of SOS alerts per user
SELECT u.id, u.name, u.email, COUNT(sa.id) AS sos_count
FROM users u
LEFT JOIN sos_alerts sa ON u.id = sa.user_id
GROUP BY u.id, u.name, u.email
HAVING COUNT(sa.id) > 0
ORDER BY sos_count DESC, u.name ASC;

-- 5. Number of resolved and unresolved incidents
SELECT
    CASE WHEN status = 'Resolved' THEN 'Resolved' ELSE 'Unresolved / Active' END AS resolution_bucket,
    COUNT(*) AS incident_count
FROM incident_reports
GROUP BY resolution_bucket;

-- 6. Most frequently reported unsafe locations
SELECT sl.location_name, sl.city, COUNT(ir.id) AS incident_count,
       ROUND(AVG(ir.ai_severity_score), 2) AS avg_ai_severity
FROM safety_locations sl
JOIN incident_reports ir ON sl.id = ir.location_id
GROUP BY sl.id, sl.location_name, sl.city
ORDER BY incident_count DESC, avg_ai_severity DESC
LIMIT 10;

-- 7. Monthly incident statistics
SELECT DATE_FORMAT(created_at, '%Y-%m') AS incident_month,
       COUNT(*) AS total_reports,
       SUM(CASE WHEN severity IN ('High', 'Critical') THEN 1 ELSE 0 END) AS high_severity_reports,
       SUM(CASE WHEN status = 'Resolved' THEN 1 ELSE 0 END) AS resolved_reports
FROM incident_reports
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY incident_month ASC;

-- 8. Number of reports submitted by each user
SELECT u.id, u.name, COUNT(ir.id) AS reports_submitted
FROM users u
LEFT JOIN incident_reports ir ON u.id = ir.user_id
GROUP BY u.id, u.name
ORDER BY reports_submitted DESC, u.id ASC;

-- 9. Areas (locations) having more than five reported incidents (HAVING)
SELECT sl.location_name, sl.city, COUNT(ir.id) AS incident_count
FROM safety_locations sl
JOIN incident_reports ir ON sl.id = ir.location_id
GROUP BY sl.id, sl.location_name, sl.city
HAVING COUNT(ir.id) > 5
ORDER BY incident_count DESC;
