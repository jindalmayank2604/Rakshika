-- ============================================================================
-- WeSafe: Transactions, SAVEPOINT, ACID Properties & Isolation Levels
-- Demonstrates: START TRANSACTION, COMMIT, ROLLBACK, SAVEPOINT,
-- ROLLBACK TO SAVEPOINT, and SET TRANSACTION ISOLATION LEVEL
-- ============================================================================

USE wesafe_db;

-- ============================================================================
-- 1. ATOMICITY & SAVEPOINT DEMONSTRATION: SOS Transaction
-- ============================================================================
START TRANSACTION;

    -- Step 1: Insert SOS alert
    INSERT INTO sos_alerts (user_id, alert_status, trigger_method, message, is_demo)
    VALUES (2, 'Active', 'API', 'Transaction Demo SOS Alert', TRUE);
    SET @tx_alert_id = LAST_INSERT_ID();

    -- Step 2: Insert GPS location
    INSERT INTO alert_locations (alert_id, latitude, longitude, address)
    VALUES (@tx_alert_id, 30.5161, 76.6598, 'Chitkara Gate, Rajpura');

    SAVEPOINT after_location_saved;

    -- Step 3: Insert a temporary mock notification, then test partial rollback to SAVEPOINT
    INSERT INTO notifications (user_id, alert_id, title, message, type, delivery_channel, delivery_status)
    VALUES (2, @tx_alert_id, 'Temp Mock SMS', 'Will be rolled back to savepoint', 'sos_alert', 'mock_sms', 'Delivered (Mock)');

    ROLLBACK TO SAVEPOINT after_location_saved;

    -- Step 4: Roll back entire demo SOS transaction so seed counts stay clean
ROLLBACK;

-- ============================================================================
-- 2. TRANSACTIONAL INCIDENT REPORTING + AUDIT LOG (Committed cleanly then cleaned)
-- ============================================================================
START TRANSACTION;
    INSERT INTO incident_reports (user_id, category_id, location_id, title, description, latitude, longitude, address, city, severity, status, is_demo)
    VALUES (2, 1, 1, 'TX Demo Incident', 'Testing ACID commit across reports and audit_logs.', 30.5161, 76.6598, 'Rajpura', 'Rajpura', 'Low', 'Pending', TRUE);
    SET @tx_inc_id = LAST_INSERT_ID();
COMMIT;

-- Clean up the committed demo row
DELETE FROM incident_reports WHERE id = @tx_inc_id;

-- ============================================================================
-- 3. ISOLATION LEVELS IN MYSQL 8.0+ (InnoDB default is REPEATABLE READ)
-- ============================================================================
SELECT @@transaction_isolation AS current_session_isolation;

SET SESSION TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SELECT @@transaction_isolation AS level_1_read_uncommitted;

SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
SELECT @@transaction_isolation AS level_2_read_committed;

SET SESSION TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT @@transaction_isolation AS level_4_serializable;

-- Restore InnoDB default REPEATABLE READ
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT @@transaction_isolation AS restored_default_repeatable_read;
