-- ============================================================================
-- WeSafe: Stored Functions (MySQL 8.0+ / 8.4 LTS)
-- Note: Functions reading database tables are marked READS SQL DATA (not DETERMINISTIC);
-- pure computation functions are marked DETERMINISTIC.
-- ============================================================================

USE wesafe_db;

DROP FUNCTION IF EXISTS calculate_safety_score;
DROP FUNCTION IF EXISTS get_user_incident_count;
DROP FUNCTION IF EXISTS get_location_risk_level;

DELIMITER $$

-- 1. calculate_safety_score: Computes dynamic 0..100 safety score for a location_id
CREATE FUNCTION calculate_safety_score(p_location_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_base INT DEFAULT 80;
    DECLARE v_unresolved_penalty INT DEFAULT 0;
    DECLARE v_score INT DEFAULT 80;

    SELECT COALESCE(base_safety_score, 80) INTO v_base
    FROM safety_locations
    WHERE id = p_location_id;

    SELECT COALESCE(SUM(
        CASE severity
            WHEN 'Critical' THEN 12
            WHEN 'High' THEN 8
            WHEN 'Medium' THEN 4
            ELSE 2
        END
    ), 0) INTO v_unresolved_penalty
    FROM incident_reports
    WHERE location_id = p_location_id
      AND status <> 'Resolved';

    SET v_score = v_base - v_unresolved_penalty;
    IF v_score < 20 THEN
        SET v_score = 20;
    ELSEIF v_score > 100 THEN
        SET v_score = 100;
    END IF;

    RETURN v_score;
END$$

-- 2. get_user_incident_count: Returns total reports submitted by a user
CREATE FUNCTION get_user_incident_count(p_user_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_cnt INT DEFAULT 0;
    SELECT COUNT(*) INTO v_cnt
    FROM incident_reports
    WHERE user_id = p_user_id;
    RETURN v_cnt;
END$$

-- 3. get_location_risk_level: Pure deterministic classifier from numeric safety score
CREATE FUNCTION get_location_risk_level(p_safety_score INT)
RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
    IF p_safety_score >= 85 THEN
        RETURN 'Low Risk';
    ELSEIF p_safety_score >= 65 THEN
        RETURN 'Moderate Risk';
    ELSEIF p_safety_score >= 45 THEN
        RETURN 'High Risk';
    ELSE
        RETURN 'Critical Risk';
    END IF;
END$$

DELIMITER ;

-- Demonstration SELECT calls
SELECT
    id,
    location_name,
    city,
    calculate_safety_score(id) AS dynamic_safety_score,
    get_location_risk_level(calculate_safety_score(id)) AS risk_level
FROM safety_locations
ORDER BY dynamic_safety_score ASC
LIMIT 10;

SELECT id, name, get_user_incident_count(id) AS submitted_reports
FROM users
ORDER BY submitted_reports DESC
LIMIT 10;
