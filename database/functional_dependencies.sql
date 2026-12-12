-- ============================================================================
-- WeSafe: Functional Dependencies Verification Queries
-- Checks that our 3NF/BCNF tables satisfy their declared Functional Dependencies
-- ============================================================================

USE wesafe_db;

-- FD Check 1: users: email -> id, name, phone, role (0 violations expected)
SELECT email, COUNT(DISTINCT id) AS distinct_ids
FROM users
GROUP BY email
HAVING COUNT(DISTINCT id) > 1;

-- FD Check 2: incident_categories: category_name -> id, default_severity (0 violations expected)
SELECT category_name, COUNT(*) AS cnt
FROM incident_categories
GROUP BY category_name
HAVING COUNT(*) > 1;

-- FD Check 3: safety_ratings: (location_id, user_id) -> rating_score, lighting_score, crowd_safety_score
SELECT location_id, user_id, COUNT(*) AS cnt
FROM safety_ratings
GROUP BY location_id, user_id
HAVING COUNT(*) > 1;

-- FD Check 4: user_profiles: user_id -> home_city, blood_group, preferred_language
SELECT user_id, COUNT(*) AS cnt
FROM user_profiles
GROUP BY user_id
HAVING COUNT(*) > 1;
