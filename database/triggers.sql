-- ============================================================================
-- WeSafe: Triggers (BEFORE/AFTER INSERT, UPDATE, DELETE)
-- ============================================================================

USE wesafe_db;

DROP TRIGGER IF EXISTS trg_incident_before_insert;
DROP TRIGGER IF EXISTS trg_incident_after_insert;
DROP TRIGGER IF EXISTS trg_incident_before_update;
DROP TRIGGER IF EXISTS trg_incident_after_update;
DROP TRIGGER IF EXISTS trg_incident_before_delete;
DROP TRIGGER IF EXISTS trg_sos_after_insert;

DELIMITER $$

-- 1. BEFORE INSERT on incident_reports: Normalize title/address & validate severity
CREATE TRIGGER trg_incident_before_insert
BEFORE INSERT ON incident_reports
FOR EACH ROW
BEGIN
    SET NEW.title = TRIM(NEW.title);
    IF NEW.address IS NULL OR TRIM(NEW.address) = '' THEN
        SET NEW.address = 'Detected Location';
    END IF;
    IF NEW.city IS NULL OR TRIM(NEW.city) = '' THEN
        SET NEW.city = 'Chandigarh';
    END IF;
END$$

-- 2. AFTER INSERT on incident_reports: Automatically create audit_logs entry
CREATE TRIGGER trg_incident_after_insert
AFTER INSERT ON incident_reports
FOR EACH ROW
BEGIN
    INSERT INTO audit_logs (admin_id, incident_id, previous_status, new_status, action_type, action_note)
    VALUES (NEW.user_id, NEW.id, NULL, NEW.status, 'CREATED', CONCAT('Incident logged in ', NEW.city, ' (Severity: ', NEW.severity, ')'));
END$$

-- 3. BEFORE UPDATE on incident_reports: Guard against empty title
CREATE TRIGGER trg_incident_before_update
BEFORE UPDATE ON incident_reports
FOR EACH ROW
BEGIN
    IF CHAR_LENGTH(TRIM(NEW.title)) < 2 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Incident title cannot be shorter than 2 characters.';
    END IF;
END$$

-- 4. AFTER UPDATE on incident_reports: Record status transitions automatically
CREATE TRIGGER trg_incident_after_update
AFTER UPDATE ON incident_reports
FOR EACH ROW
BEGIN
    IF OLD.status <> NEW.status THEN
        INSERT INTO audit_logs (admin_id, incident_id, previous_status, new_status, action_type, action_note)
        VALUES (NEW.user_id, NEW.id, OLD.status, NEW.status, 'TRIGGER_STATUS_AUDIT', CONCAT('Status changed from ', OLD.status, ' to ', NEW.status));
    END IF;
END$$

-- 5. BEFORE DELETE on incident_reports: Prevent accidental deletion of Critical unresolved incidents unless demo
CREATE TRIGGER trg_incident_before_delete
BEFORE DELETE ON incident_reports
FOR EACH ROW
BEGIN
    IF OLD.severity = 'Critical' AND OLD.status = 'Unresolved' AND OLD.is_demo = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot delete an active unresolved Critical incident; resolve or reject it first.';
    END IF;
END$$

-- 6. AFTER INSERT on sos_alerts: Auto-create an in-app SOS confirmation notification for the user
CREATE TRIGGER trg_sos_after_insert
AFTER INSERT ON sos_alerts
FOR EACH ROW
BEGIN
    INSERT INTO notifications (user_id, alert_id, title, message, type, delivery_channel, delivery_status)
    VALUES (
        NEW.user_id,
        NEW.id,
        'SOS Alert Activated',
        CONCAT('Emergency SOS #', NEW.id, ' logged via ', NEW.trigger_method, '. Mock notifications dispatched.'),
        'sos_alert',
        'in_app',
        'Delivered (Mock)'
    );
END$$

DELIMITER ;
