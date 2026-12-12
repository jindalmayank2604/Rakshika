-- ============================================================================
-- WeSafe: DCL (Data Control Language) & Database Security
-- Demonstrates: CREATE ROLE, CREATE USER, GRANT, REVOKE, SHOW GRANTS
-- ============================================================================

USE wesafe_db;

-- 1. Create Database Roles (MySQL 8.0+ Native Roles)
CREATE ROLE IF NOT EXISTS 'wesafe_admin_role';
CREATE ROLE IF NOT EXISTS 'wesafe_app_role';
CREATE ROLE IF NOT EXISTS 'wesafe_analyst_role';
CREATE ROLE IF NOT EXISTS 'wesafe_maint_role';

-- 2. Assign Privileges to Roles (Least Privilege Principle)
-- Administrator Role: full control over wesafe_db
GRANT ALL PRIVILEGES ON wesafe_db.* TO 'wesafe_admin_role';

-- Application Role: CRUD on tables + EXECUTE on stored procedures/functions (no DROP/ALTER/GRANT)
GRANT SELECT, INSERT, UPDATE, DELETE ON wesafe_db.* TO 'wesafe_app_role';
GRANT EXECUTE ON wesafe_db.* TO 'wesafe_app_role';

-- Read-Only Analyst Role: SELECT only on reporting views & analytics tables
GRANT SELECT ON wesafe_db.active_users_view TO 'wesafe_analyst_role';
GRANT SELECT ON wesafe_db.recent_incidents_view TO 'wesafe_analyst_role';
GRANT SELECT ON wesafe_db.sos_alerts_view TO 'wesafe_analyst_role';
GRANT SELECT ON wesafe_db.unsafe_locations_view TO 'wesafe_analyst_role';
GRANT SELECT ON wesafe_db.user_activity_view TO 'wesafe_analyst_role';
GRANT SELECT ON wesafe_db.monthly_incident_statistics_view TO 'wesafe_analyst_role';
GRANT SELECT ON wesafe_db.unresolved_incidents_view TO 'wesafe_analyst_role';
GRANT SELECT ON wesafe_db.incident_categories TO 'wesafe_analyst_role';
GRANT SELECT ON wesafe_db.safety_locations TO 'wesafe_analyst_role';

-- Maintenance Role: INDEX, ALTER, SHOW VIEW, LOCK TABLES
GRANT SELECT, INDEX, ALTER, SHOW VIEW, LOCK TABLES ON wesafe_db.* TO 'wesafe_maint_role';

-- 3. Create Dedicated MySQL Accounts (Never use root in application .env)
CREATE USER IF NOT EXISTS 'wesafe_admin'@'localhost' IDENTIFIED BY 'WeSafeAdmin#2026';
CREATE USER IF NOT EXISTS 'wesafe_app'@'localhost' IDENTIFIED BY 'WeSafeApp#2026';
CREATE USER IF NOT EXISTS 'wesafe_analyst'@'localhost' IDENTIFIED BY 'WeSafeAnalyst#2026';
CREATE USER IF NOT EXISTS 'wesafe_maint'@'localhost' IDENTIFIED BY 'WeSafeMaint#2026';

-- 4. Grant Roles to Users & Set Default Roles
GRANT 'wesafe_admin_role' TO 'wesafe_admin'@'localhost';
GRANT 'wesafe_app_role' TO 'wesafe_app'@'localhost';
GRANT 'wesafe_analyst_role' TO 'wesafe_analyst'@'localhost';
GRANT 'wesafe_maint_role' TO 'wesafe_maint'@'localhost';

SET DEFAULT ROLE ALL TO
    'wesafe_admin'@'localhost',
    'wesafe_app'@'localhost',
    'wesafe_analyst'@'localhost',
    'wesafe_maint'@'localhost';

-- 5. Demonstrate REVOKE & re-GRANT (example: revoking DELETE from app user temporarily, then restoring or demonstrating)
GRANT DELETE ON wesafe_db.audit_logs TO 'wesafe_analyst_role';
REVOKE DELETE ON wesafe_db.audit_logs FROM 'wesafe_analyst_role';

-- 6. Inspect Granted Privileges
SHOW GRANTS FOR 'wesafe_admin'@'localhost';
SHOW GRANTS FOR 'wesafe_app'@'localhost';
SHOW GRANTS FOR 'wesafe_analyst'@'localhost';
SHOW GRANTS FOR 'wesafe_maint'@'localhost';
