-- ============================================================================
-- WeSafe: DML (Data Manipulation Language) Examples
-- Demonstrates: INSERT, UPDATE, DELETE using actual WeSafe entities
-- Wrapped in a demonstration transaction or targeting safe demo test records.
-- ============================================================================

USE wesafe_db;

-- 1. INSERT: Register a temporary demo user, profile, emergency contact, and report
INSERT INTO users (name, email, phone, password_hash, role, is_demo)
VALUES ('DML Demo User', 'dml.demo@wesafe-demo.in', '+91 90000 99901', '$2a$10$a.I/W6ZhDe3koLB6qrzvuuJNUhsoXWHN5.FS9ywdF0EeSmsP7dMNG', 'user', TRUE);

SET @demo_uid = LAST_INSERT_ID();

INSERT INTO user_profiles (user_id, home_city, preferred_language)
VALUES (@demo_uid, 'Rajpura', 'English');

INSERT INTO emergency_contacts (user_id, name, phone, relationship, is_primary, is_demo)
VALUES (@demo_uid, 'DML Emergency Contact', '+91 90000 99902', 'Sister', TRUE, TRUE);

INSERT INTO incident_reports (user_id, category_id, location_id, title, description, latitude, longitude, address, city, severity, status, is_demo)
VALUES (@demo_uid, 1, 2, 'DML Demo Streetlight Fault', 'Temporary demo incident for DML testing.', 30.4840, 76.5945, 'GT Road, Rajpura', 'Rajpura', 'Medium', 'Pending', TRUE);

SET @demo_rep_id = LAST_INSERT_ID();

-- 2. UPDATE: Update user profile city & incident report status
UPDATE user_profiles
SET home_city = 'Chandigarh', bio = 'Updated via DML demonstration'
WHERE user_id = @demo_uid;

UPDATE incident_reports
SET status = 'Verified', verification_status = 'Community Verified'
WHERE id = @demo_rep_id;

-- 3. DELETE: Remove the temporary DML demonstration records cleanly
DELETE FROM incident_reports WHERE id = @demo_rep_id;
DELETE FROM emergency_contacts WHERE user_id = @demo_uid;
DELETE FROM user_profiles WHERE user_id = @demo_uid;
DELETE FROM users WHERE id = @demo_uid;
