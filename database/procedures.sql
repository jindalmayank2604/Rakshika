-- ============================================================================
-- WeSafe: Stored Procedures (IN, OUT, INOUT parameters & Control Flow)
-- ============================================================================

USE wesafe_db;

DROP PROCEDURE IF EXISTS register_user;
DROP PROCEDURE IF EXISTS add_emergency_contact;
DROP PROCEDURE IF EXISTS create_incident_report;
DROP PROCEDURE IF EXISTS create_sos_alert;
DROP PROCEDURE IF EXISTS get_user_incident_history;
DROP PROCEDURE IF EXISTS get_unsafe_locations;
DROP PROCEDURE IF EXISTS get_monthly_incident_statistics;
DROP PROCEDURE IF EXISTS demonstrate_control_flow;

DELIMITER $$

-- 1. register_user (IN + OUT parameters)
CREATE PROCEDURE register_user(
    IN p_name VARCHAR(100),
    IN p_email VARCHAR(150),
    IN p_phone VARCHAR(20),
    IN p_password_hash VARCHAR(255),
    IN p_home_city VARCHAR(80),
    OUT p_user_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
        INSERT INTO users (name, email, phone, password_hash, role, is_demo)
        VALUES (TRIM(p_name), LOWER(TRIM(p_email)), TRIM(p_phone), p_password_hash, 'user', FALSE);

        SET p_user_id = LAST_INSERT_ID();

        INSERT INTO user_profiles (user_id, home_city)
        VALUES (p_user_id, COALESCE(NULLIF(TRIM(p_home_city), ''), 'Chandigarh'));

        INSERT INTO user_roles (user_id, role_id, assigned_by)
        VALUES (p_user_id, 1, p_user_id);
    COMMIT;
END$$

-- 2. add_emergency_contact (IN + OUT parameters)
CREATE PROCEDURE add_emergency_contact(
    IN p_user_id INT,
    IN p_name VARCHAR(100),
    IN p_phone VARCHAR(20),
    IN p_relationship VARCHAR(50),
    IN p_is_primary BOOLEAN,
    OUT p_contact_id INT
)
BEGIN
    IF p_is_primary = TRUE THEN
        UPDATE emergency_contacts SET is_primary = FALSE WHERE user_id = p_user_id;
    END IF;

    INSERT INTO emergency_contacts (user_id, name, phone, relationship, is_primary)
    VALUES (p_user_id, TRIM(p_name), TRIM(p_phone), COALESCE(NULLIF(TRIM(p_relationship), ''), 'Friend'), p_is_primary);

    SET p_contact_id = LAST_INSERT_ID();
END$$

-- 3. create_incident_report (IN + INOUT + OUT parameters)
CREATE PROCEDURE create_incident_report(
    IN p_user_id INT,
    IN p_category_name VARCHAR(60),
    IN p_title VARCHAR(200),
    IN p_description TEXT,
    IN p_latitude DECIMAL(10,7),
    IN p_longitude DECIMAL(10,7),
    IN p_address VARCHAR(255),
    IN p_city VARCHAR(80),
    INOUT p_severity VARCHAR(20),
    OUT p_incident_id INT
)
BEGIN
    DECLARE v_cat_id INT DEFAULT 9;
    DECLARE v_nearby_count INT DEFAULT 0;

    SELECT id INTO v_cat_id
    FROM incident_categories
    WHERE category_name = p_category_name
    LIMIT 1;

    -- Proximity boost check (within ~1km in last 14 days)
    SELECT COUNT(*) INTO v_nearby_count
    FROM incident_reports
    WHERE category_id = v_cat_id
      AND ABS(latitude - p_latitude) <= 0.009
      AND ABS(longitude - p_longitude) <= 0.009
      AND status <> 'Resolved'
      AND created_at >= DATE_SUB(NOW(), INTERVAL 14 DAY);

    IF v_nearby_count > 0 THEN
        SET p_severity = 'High';
    ELSEIF p_severity IS NULL OR p_severity = '' THEN
        SET p_severity = 'Medium';
    END IF;

    INSERT INTO incident_reports (user_id, category_id, title, description, latitude, longitude, address, city, severity, status)
    VALUES (p_user_id, v_cat_id, p_title, p_description, p_latitude, p_longitude, COALESCE(p_address, 'Detected Location'), COALESCE(p_city, 'Chandigarh'), p_severity, 'Unresolved');

    SET p_incident_id = LAST_INSERT_ID();
END$$

-- 4. create_sos_alert (Transactional SOS + Alert Location + Mock Notifications)
CREATE PROCEDURE create_sos_alert(
    IN p_user_id INT,
    IN p_trigger_method VARCHAR(20),
    IN p_message VARCHAR(255),
    IN p_latitude DECIMAL(10,7),
    IN p_longitude DECIMAL(10,7),
    IN p_address VARCHAR(255),
    OUT p_alert_id INT,
    OUT p_notified_count INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
        INSERT INTO sos_alerts (user_id, alert_status, trigger_method, message)
        VALUES (p_user_id, 'Active', COALESCE(p_trigger_method, 'HoldButton'), COALESCE(p_message, 'Emergency SOS Triggered'));

        SET p_alert_id = LAST_INSERT_ID();

        INSERT INTO alert_locations (alert_id, latitude, longitude, address)
        VALUES (p_alert_id, p_latitude, p_longitude, COALESCE(p_address, 'Live GPS Location'));

        -- Mock SMS notifications logged for each emergency contact
        INSERT INTO notifications (user_id, alert_id, title, message, type, delivery_channel, delivery_status)
        SELECT
            p_user_id,
            p_alert_id,
            CONCAT('SOS Mock SMS -> ', ec.name),
            CONCAT('Mock emergency SMS dispatched to ', ec.name, ' (', ec.phone, ') with GPS (', p_latitude, ', ', p_longitude, ').'),
            'sos_alert',
            'mock_sms',
            'Delivered (Mock)'
        FROM emergency_contacts ec
        WHERE ec.user_id = p_user_id;

        SET p_notified_count = ROW_COUNT();
    COMMIT;
END$$

-- 5. get_user_incident_history
CREATE PROCEDURE get_user_incident_history(IN p_user_id INT)
BEGIN
    SELECT ir.id, ir.title, ic.category_name, ir.city, ir.severity, ir.status, ir.created_at
    FROM incident_reports ir
    JOIN incident_categories ic ON ir.category_id = ic.id
    WHERE ir.user_id = p_user_id
    ORDER BY ir.created_at DESC;
END$$

-- 6. get_unsafe_locations
CREATE PROCEDURE get_unsafe_locations(IN p_min_incidents INT)
BEGIN
    SELECT sl.id, sl.location_name, sl.city, sl.location_type,
           COUNT(ir.id) AS incident_count,
           calculate_safety_score(sl.id) AS dynamic_safety_score,
           get_location_risk_level(calculate_safety_score(sl.id)) AS risk_level
    FROM safety_locations sl
    JOIN incident_reports ir ON sl.id = ir.location_id
    GROUP BY sl.id, sl.location_name, sl.city, sl.location_type
    HAVING COUNT(ir.id) >= p_min_incidents
    ORDER BY incident_count DESC;
END$$

-- 7. get_monthly_incident_statistics
CREATE PROCEDURE get_monthly_incident_statistics()
BEGIN
    SELECT * FROM monthly_incident_statistics_view;
END$$

-- 8. demonstrate_control_flow (IF/ELSEIF/ELSE, CASE, WHILE, REPEAT, LOOP)
CREATE PROCEDURE demonstrate_control_flow(IN p_limit INT)
BEGIN
    DECLARE v_i INT DEFAULT 1;
    DECLARE v_sum_while INT DEFAULT 0;
    DECLARE v_sum_repeat INT DEFAULT 0;
    DECLARE v_sum_loop INT DEFAULT 0;
    DECLARE v_label VARCHAR(40);

    -- IF / ELSEIF / ELSE
    IF p_limit <= 0 THEN
        SET v_label = 'Non-positive';
    ELSEIF p_limit <= 5 THEN
        SET v_label = 'Small Batch';
    ELSE
        SET v_label = 'Standard Batch';
    END IF;

    -- WHILE loop
    WHILE v_i <= p_limit DO
        SET v_sum_while = v_sum_while + v_i;
        SET v_i = v_i + 1;
    END WHILE;

    -- REPEAT loop
    SET v_i = 1;
    REPEAT
        SET v_sum_repeat = v_sum_repeat + v_i;
        SET v_i = v_i + 1;
    UNTIL v_i > p_limit END REPEAT;

    -- LOOP with LEAVE
    SET v_i = 1;
    sum_loop: LOOP
        IF v_i > p_limit THEN
            LEAVE sum_loop;
        END IF;
        SET v_sum_loop = v_sum_loop + v_i;
        SET v_i = v_i + 1;
    END LOOP sum_loop;

    -- CASE expression
    SELECT
        v_label AS batch_classification,
        v_sum_while AS while_total,
        v_sum_repeat AS repeat_total,
        v_sum_loop AS loop_total,
        CASE
            WHEN v_sum_while = v_sum_repeat AND v_sum_repeat = v_sum_loop THEN 'All 3 Loops Match'
            ELSE 'Mismatch'
        END AS verification_status;
END$$

DELIMITER ;
