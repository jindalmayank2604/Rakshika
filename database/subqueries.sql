-- ============================================================================
-- WeSafe: Nested Queries and Subqueries
-- Demonstrates: Single-row, Multi-row, Correlated, Non-correlated,
-- IN, EXISTS, NOT EXISTS, ANY, ALL
-- ============================================================================

USE wesafe_db;

-- 1. Single-row + Non-correlated subquery: Users who submitted more reports than the average user
SELECT u.id, u.name, COUNT(ir.id) AS report_count
FROM users u
JOIN incident_reports ir ON u.id = ir.user_id
GROUP BY u.id, u.name
HAVING COUNT(ir.id) > (
    SELECT AVG(user_cnt)
    FROM (
        SELECT COUNT(*) AS user_cnt
        FROM incident_reports
        WHERE user_id IS NOT NULL
        GROUP BY user_id
    ) AS user_counts
)
ORDER BY report_count DESC;

-- 2. Single-row subquery: Locations having an average safety rating below the overall average rating
SELECT sl.id, sl.location_name, sl.city, ROUND(AVG(sr.rating_score), 2) AS avg_rating
FROM safety_locations sl
JOIN safety_ratings sr ON sl.id = sr.location_id
GROUP BY sl.id, sl.location_name, sl.city
HAVING AVG(sr.rating_score) < (SELECT AVG(rating_score) FROM safety_ratings)
ORDER BY avg_rating ASC;

-- 3. Multi-row / Aggregate subquery: Most frequently reported incident category
SELECT ic.id, ic.category_name, COUNT(ir.id) AS total_reports
FROM incident_categories ic
JOIN incident_reports ir ON ic.id = ir.category_id
GROUP BY ic.id, ic.category_name
HAVING COUNT(ir.id) >= ALL (
    SELECT COUNT(*)
    FROM incident_reports
    GROUP BY category_id
);

-- 4. EXISTS (Correlated subquery): Users who have submitted at least one SOS alert
SELECT u.id, u.name, u.email
FROM users u
WHERE EXISTS (
    SELECT 1
    FROM sos_alerts sa
    WHERE sa.user_id = u.id
)
ORDER BY u.id ASC;

-- 5. NOT EXISTS (Correlated subquery): Registered users who have NEVER submitted an incident report
SELECT u.id, u.name, u.email, u.role
FROM users u
WHERE NOT EXISTS (
    SELECT 1
    FROM incident_reports ir
    WHERE ir.user_id = u.id
)
ORDER BY u.id ASC;

-- 6. IN + Subquery: Locations with more incident reports than 'Chitkara University Main Gate Safe Point' (id = 1)
SELECT sl.id, sl.location_name, sl.city, COUNT(ir.id) AS report_count
FROM safety_locations sl
JOIN incident_reports ir ON sl.id = ir.location_id
GROUP BY sl.id, sl.location_name, sl.city
HAVING COUNT(ir.id) > (
    SELECT COUNT(*)
    FROM incident_reports
    WHERE location_id = 1
)
ORDER BY report_count DESC;

-- 7. ALL / ANY: User(s) with the highest number of incident reports
SELECT u.id, u.name, COUNT(ir.id) AS total_reports
FROM users u
JOIN incident_reports ir ON u.id = ir.user_id
GROUP BY u.id, u.name
HAVING COUNT(ir.id) >= ALL (
    SELECT COUNT(*)
    FROM incident_reports
    WHERE user_id IS NOT NULL
    GROUP BY user_id
);

-- 8. IN (Multiple-row subquery): Incident reports in cities that have at least one Critical severity incident
SELECT id, title, city, severity, status
FROM incident_reports
WHERE city IN (
    SELECT DISTINCT city
    FROM incident_reports
    WHERE severity = 'Critical'
)
ORDER BY city, id;
