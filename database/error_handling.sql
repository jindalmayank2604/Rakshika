-- ============================================================================
-- WeSafe: Error Handling Demonstration
-- Demonstrates: DECLARE EXIT HANDLER, DECLARE CONTINUE HANDLER,
-- SQLEXCEPTION, NOT FOUND, SIGNAL, RESIGNAL, and Transaction ROLLBACK on error
-- ============================================================================

USE wesafe_db;

DROP PROCEDURE IF EXISTS safe_submit_rating_with_error_handling;

DELIMITER $$

CREATE PROCEDURE safe_submit_rating_with_error_handling(
    IN p_location_id INT,
    IN p_user_id INT,
    IN p_rating TINYINT,
    OUT p_result_msg VARCHAR(200)
)
BEGIN
    DECLARE v_loc_exists INT DEFAULT 0;

    -- CONTINUE HANDLER for NOT FOUND
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_loc_exists = 0;

    -- EXIT HANDLER for any SQLEXCEPTION (rolls back transaction & captures message)
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result_msg = 'Transaction rolled back due to SQL constraint or validation error.';
        RESIGNAL;
    END;

    IF p_rating < 1 OR p_rating > 5 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Validation Error: rating_score must be between 1 and 5.';
    END IF;

    SELECT COUNT(*) INTO v_loc_exists FROM safety_locations WHERE id = p_location_id;
    IF v_loc_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Validation Error: Referenced safety_location does not exist.';
    END IF;

    START TRANSACTION;
        INSERT INTO safety_ratings (location_id, user_id, rating_score, lighting_score, crowd_safety_score, review_comment)
        VALUES (p_location_id, p_user_id, p_rating, p_rating, p_rating, 'Verified rating via error-handled procedure')
        ON DUPLICATE KEY UPDATE rating_score = VALUES(rating_score);
    COMMIT;

    SET p_result_msg = 'Rating saved successfully within transaction.';
END$$

DELIMITER ;

-- Test valid execution
CALL safe_submit_rating_with_error_handling(1, 2, 5, @msg);
SELECT @msg AS valid_call_result;
