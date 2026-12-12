-- ============================================================================
-- WeSafe: DQL (Data Query Language) Examples
-- Demonstrates: SELECT, WHERE, ORDER BY, DISTINCT, LIMIT
-- ============================================================================

USE wesafe_db;

-- 1. SELECT + WHERE + ORDER BY: Retrieve unresolved High/Critical incidents
SELECT id, title, city, severity, status, created_at
FROM incident_reports
WHERE status IN ('Unresolved', 'Pending', 'Under Review')
  AND severity IN ('High', 'Critical')
ORDER BY FIELD(severity, 'Critical', 'High'), created_at DESC;

-- 2. DISTINCT: Retrieve distinct cities where incidents have been reported
SELECT DISTINCT city
FROM incident_reports
ORDER BY city ASC;

-- 3. SELECT + WHERE + LIMIT: Retrieve top 5 most recent verified safety locations
SELECT id, location_name, city, location_type, base_safety_score, is_24_7
FROM safety_locations
WHERE verified = TRUE
ORDER BY base_safety_score DESC, id ASC
LIMIT 5;

-- 4. Retrieve incident history for a specific user (e.g., Priya Sharma, id = 2)
SELECT ir.id, ir.title, ic.category_name, ir.city, ir.severity, ir.status, ir.created_at
FROM incident_reports ir
JOIN incident_categories ic ON ir.category_id = ic.id
WHERE ir.user_id = 2
ORDER BY ir.created_at DESC;
