-- ============================================================================
-- WeSafe: Cursors Demonstration
-- Demonstrates: DECLARE CURSOR, CONTINUE HANDLER FOR NOT FOUND,
-- OPEN, FETCH, LOOP, CLOSE
-- ============================================================================

USE wesafe_db;

DROP PROCEDURE IF EXISTS summarize_incidents_by_severity_cursor;

DELIMITER $$

CREATE PROCEDURE summarize_incidents_by_severity_cursor(IN p_city VARCHAR(80))
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_sev VARCHAR(20);
    DECLARE v_status VARCHAR(30);

    DECLARE v_critical INT DEFAULT 0;
    DECLARE v_high INT DEFAULT 0;
    DECLARE v_medium INT DEFAULT 0;
    DECLARE v_low INT DEFAULT 0;
    DECLARE v_resolved INT DEFAULT 0;

    -- 1. DECLARE CURSOR
    DECLARE cur_incidents CURSOR FOR
        SELECT severity, status
        FROM incident_reports
        WHERE p_city IS NULL OR p_city = '' OR city = p_city;

    -- 2. DECLARE NOT FOUND HANDLER
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;

    -- 3. OPEN CURSOR
    OPEN cur_incidents;

    read_loop: LOOP
        -- 4. FETCH NEXT ROW
        FETCH cur_incidents INTO v_sev, v_status;
        IF v_done THEN
            LEAVE read_loop;
        END IF;

        IF v_sev = 'Critical' THEN
            SET v_critical = v_critical + 1;
        ELSEIF v_sev = 'High' THEN
            SET v_high = v_high + 1;
        ELSEIF v_sev = 'Medium' THEN
            SET v_medium = v_medium + 1;
        ELSE
            SET v_low = v_low + 1;
        END IF;

        IF v_status = 'Resolved' THEN
            SET v_resolved = v_resolved + 1;
        END IF;
    END LOOP;

    -- 5. CLOSE CURSOR
    CLOSE cur_incidents;

    SELECT
        COALESCE(NULLIF(p_city, ''), 'ALL CITIES') AS scope,
        v_critical AS critical_count,
        v_high AS high_count,
        v_medium AS medium_count,
        v_low AS low_count,
        v_resolved AS resolved_count;
END$$

DELIMITER ;

-- Execute cursor procedure
CALL summarize_incidents_by_severity_cursor('Rajpura');
CALL summarize_incidents_by_severity_cursor(NULL);
