-- ============================================================================
-- WeSafe: SQL Joins Demonstration
-- Demonstrates: INNER JOIN, LEFT JOIN, RIGHT JOIN, FULL OUTER JOIN (MySQL Emulation)
-- ============================================================================

USE wesafe_db;

-- 1. INNER JOIN: Retrieve users and their submitted incident reports (only users who submitted reports)
SELECT u.id AS user_id, u.name AS reporter_name, ir.id AS incident_id, ir.title, ir.city, ir.severity, ir.status
FROM users u
INNER JOIN incident_reports ir ON u.id = ir.user_id
ORDER BY ir.created_at DESC;

-- 2. LEFT JOIN: Display ALL users, including users who have never reported an incident (NULL incident columns)
SELECT u.id AS user_id, u.name AS user_name, u.email,
       COUNT(ir.id) AS total_reports,
       MAX(ir.created_at) AS latest_report_date
FROM users u
LEFT JOIN incident_reports ir ON u.id = ir.user_id
GROUP BY u.id, u.name, u.email
ORDER BY total_reports ASC, u.id ASC;

-- 3. RIGHT JOIN: Display ALL incident categories, including categories with no associated reports
-- (e.g., 'Medical Emergency' has 0 reports in seed_data.sql)
SELECT ic.id AS category_id, ic.category_name, ic.default_severity,
       ir.id AS incident_id, ir.title AS sample_incident
FROM incident_reports ir
RIGHT JOIN incident_categories ic ON ir.category_id = ic.id
ORDER BY ic.id ASC;

-- 4. FULL OUTER JOIN Equivalent in MySQL 8.0+ / 8.4:
-- MySQL does not support FULL OUTER JOIN natively.
-- We combine LEFT JOIN + UNION ALL + RIGHT JOIN (filtering WHERE left.id IS NULL to avoid duplicates).
-- Example: All users paired with all SOS alerts (demonstrating unmatched users and any unmatched records)
SELECT u.id AS user_id, u.name AS user_name, sa.id AS alert_id, sa.alert_status, sa.triggered_at
FROM users u
LEFT JOIN sos_alerts sa ON u.id = sa.user_id
UNION ALL
SELECT u.id AS user_id, u.name AS user_name, sa.id AS alert_id, sa.alert_status, sa.triggered_at
FROM users u
RIGHT JOIN sos_alerts sa ON u.id = sa.user_id
WHERE u.id IS NULL
ORDER BY user_id ASC, alert_id ASC;
