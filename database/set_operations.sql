-- ============================================================================
-- WeSafe: Set Operations (MySQL 8.0.31+ / 8.4 LTS)
-- Demonstrates: UNION, UNION ALL, INTERSECT, EXCEPT
-- Note: Oracle/other dialects call EXCEPT "MINUS"; MySQL 8.0.31+ uses EXCEPT.
-- ============================================================================

USE wesafe_db;

-- 1. UNION (removes duplicates): Users who submitted incident reports OR triggered SOS alerts
SELECT u.id, u.name, u.email
FROM users u
JOIN incident_reports ir ON u.id = ir.user_id
UNION
SELECT u.id, u.name, u.email
FROM users u
JOIN sos_alerts sa ON u.id = sa.user_id
ORDER BY id ASC;

-- 2. UNION ALL (retains duplicates, showing source activity): All user safety actions
SELECT user_id, 'Incident Report' AS activity_type, created_at AS activity_time
FROM incident_reports
WHERE user_id IS NOT NULL
UNION ALL
SELECT user_id, 'SOS Alert' AS activity_type, triggered_at AS activity_time
FROM sos_alerts
ORDER BY activity_time DESC
LIMIT 25;

-- 3. INTERSECT: Users who submitted BOTH incident reports AND SOS alerts
SELECT u.id, u.name, u.email
FROM users u
JOIN incident_reports ir ON u.id = ir.user_id
INTERSECT
SELECT u.id, u.name, u.email
FROM users u
JOIN sos_alerts sa ON u.id = sa.user_id
ORDER BY id ASC;

-- 4. EXCEPT (equivalent to MINUS in Oracle): Registered users who have NEVER submitted an incident report
SELECT id, name, email
FROM users
EXCEPT
SELECT u.id, u.name, u.email
FROM users u
JOIN incident_reports ir ON u.id = ir.user_id
ORDER BY id ASC;
