-- ============================================================================
-- WeSafe: Relational Algebra Operations in MySQL 8.0+
-- Demonstrates: Selection (σ), Projection (π), Union (∪), Set Difference (−),
-- Cartesian Product (×), Rename (ρ), Intersection (∩), Natural/Theta Join (⋈)
-- ============================================================================

USE wesafe_db;

-- 1. SELECTION (σ): σ_{status = 'Pending'}(incident_reports)
SELECT id, title, city, severity, status
FROM incident_reports
WHERE status = 'Pending';

-- 2. PROJECTION (π): π_{name, email}(users)
SELECT name, email
FROM users
LIMIT 15;

-- 3. SELECTION + PROJECTION: π_{title, city}(σ_{severity = 'Critical'}(incident_reports))
SELECT title, city
FROM incident_reports
WHERE severity = 'Critical';

-- 4. UNION (∪): π_{user_id}(incident_reports) ∪ π_{user_id}(sos_alerts)
SELECT user_id FROM incident_reports WHERE user_id IS NOT NULL
UNION
SELECT user_id FROM sos_alerts;

-- 5. SET DIFFERENCE (−): π_{id, name}(users) − π_{u.id, u.name}(users ⋈ incident_reports)
SELECT id, name
FROM users
EXCEPT
SELECT u.id, u.name
FROM users u
JOIN incident_reports ir ON u.id = ir.user_id;

-- 6. INTERSECTION (∩): π_{user_id}(incident_reports) ∩ π_{user_id}(sos_alerts)
SELECT user_id FROM incident_reports WHERE user_id IS NOT NULL
INTERSECT
SELECT user_id FROM sos_alerts;

-- 7. CARTESIAN PRODUCT (×): incident_categories × roles (small reference sets)
SELECT ic.category_name, r.role_name
FROM incident_categories ic
CROSS JOIN roles r
ORDER BY ic.id, r.id
LIMIT 15;

-- 8. RENAME (ρ): ρ_{Reporter(reporter_id, full_name, contact_email)}(π_{id, name, email}(users))
SELECT u.id AS reporter_id, u.name AS full_name, u.email AS contact_email
FROM users AS u
LIMIT 10;

-- 9. THETA JOIN (⋈): users ⋈_{users.id = incident_reports.user_id} incident_reports
SELECT u.name AS reporter, ir.title, ir.city, ir.severity
FROM users u
INNER JOIN incident_reports ir ON u.id = ir.user_id
LIMIT 15;
