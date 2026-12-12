-- ============================================================================
-- WeSafe: Reset Demo Data Script
-- Removes only is_demo = TRUE rows (preserving real user-created records)
-- ============================================================================

USE wesafe_db;

SET FOREIGN_KEY_CHECKS = 0;

DELETE FROM post_comments WHERE post_id IN (SELECT id FROM community_posts WHERE is_demo = TRUE);
DELETE FROM community_posts WHERE is_demo = TRUE;
DELETE FROM route_segments WHERE route_id IN (SELECT id FROM safety_routes WHERE is_demo = TRUE);
DELETE FROM safety_routes WHERE is_demo = TRUE;
DELETE FROM alert_locations WHERE alert_id IN (SELECT id FROM sos_alerts WHERE is_demo = TRUE);
DELETE FROM sos_alerts WHERE is_demo = TRUE;
DELETE FROM incident_attachments WHERE incident_id IN (SELECT id FROM incident_reports WHERE is_demo = TRUE);
DELETE FROM audit_logs WHERE incident_id IN (SELECT id FROM incident_reports WHERE is_demo = TRUE);
DELETE FROM incident_reports WHERE is_demo = TRUE;
DELETE FROM safety_ratings WHERE location_id IN (SELECT id FROM safety_locations WHERE is_demo = TRUE);
DELETE FROM safety_locations WHERE is_demo = TRUE;
DELETE FROM emergency_contacts WHERE is_demo = TRUE;
DELETE FROM notifications WHERE user_id IN (SELECT id FROM users WHERE is_demo = TRUE);
DELETE FROM admins WHERE admin_id IN (SELECT id FROM users WHERE is_demo = TRUE);
DELETE FROM user_roles WHERE user_id IN (SELECT id FROM users WHERE is_demo = TRUE);
DELETE FROM user_profiles WHERE user_id IN (SELECT id FROM users WHERE is_demo = TRUE);
DELETE FROM users WHERE is_demo = TRUE;

SET FOREIGN_KEY_CHECKS = 1;
