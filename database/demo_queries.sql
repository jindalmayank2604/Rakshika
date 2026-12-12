-- ============================================================================
-- WeSafe: Master Viva & Evaluation Demonstration Queries
-- Quick verification of record counts and key DBMS queries across all tables.
-- ============================================================================

USE wesafe_db;

SELECT 'users' AS table_name, COUNT(*) AS row_count FROM users
UNION ALL SELECT 'user_profiles', COUNT(*) FROM user_profiles
UNION ALL SELECT 'roles', COUNT(*) FROM roles
UNION ALL SELECT 'user_roles', COUNT(*) FROM user_roles
UNION ALL SELECT 'emergency_contacts', COUNT(*) FROM emergency_contacts
UNION ALL SELECT 'incident_categories', COUNT(*) FROM incident_categories
UNION ALL SELECT 'safety_locations', COUNT(*) FROM safety_locations
UNION ALL SELECT 'incident_reports', COUNT(*) FROM incident_reports
UNION ALL SELECT 'incident_attachments', COUNT(*) FROM incident_attachments
UNION ALL SELECT 'safety_ratings', COUNT(*) FROM safety_ratings
UNION ALL SELECT 'sos_alerts', COUNT(*) FROM sos_alerts
UNION ALL SELECT 'alert_locations', COUNT(*) FROM alert_locations
UNION ALL SELECT 'safety_routes', COUNT(*) FROM safety_routes
UNION ALL SELECT 'route_segments', COUNT(*) FROM route_segments
UNION ALL SELECT 'community_posts', COUNT(*) FROM community_posts
UNION ALL SELECT 'post_comments', COUNT(*) FROM post_comments
UNION ALL SELECT 'safety_tips', COUNT(*) FROM safety_tips
UNION ALL SELECT 'notifications', COUNT(*) FROM notifications
UNION ALL SELECT 'admins', COUNT(*) FROM admins
UNION ALL SELECT 'audit_logs', COUNT(*) FROM audit_logs;
