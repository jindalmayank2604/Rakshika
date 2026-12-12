-- ============================================================================
-- WeSafe: DDL (Data Definition Language) Demonstration Script
-- Demonstrates: CREATE DATABASE, CREATE TABLE, ALTER TABLE, DROP TABLE, DROP DATABASE
-- Executed in an isolated demonstration database (wesafe_ddl_demo) so
-- production/application tables in wesafe_db are never modified destructively.
-- ============================================================================

-- 1. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS wesafe_ddl_demo
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE wesafe_ddl_demo;

-- 2. CREATE TABLE (WeSafe users & incident_reports demonstration)
CREATE TABLE IF NOT EXISTS demo_users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS demo_incident_reports (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    city VARCHAR(80) NOT NULL DEFAULT 'Rajpura',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 3. ALTER TABLE: Add an incident severity column
ALTER TABLE demo_incident_reports
    ADD COLUMN severity ENUM('Low', 'Medium', 'High', 'Critical') NOT NULL DEFAULT 'Medium' AFTER description;

-- 4. ALTER TABLE: Modify user's phone column length to support international format
ALTER TABLE demo_users
    MODIFY COLUMN phone VARCHAR(20) NOT NULL;

-- 5. ALTER TABLE: Add a Foreign Key constraint linking reports to users
ALTER TABLE demo_incident_reports
    ADD CONSTRAINT fk_demo_report_user
    FOREIGN KEY (user_id) REFERENCES demo_users(id)
    ON DELETE SET NULL;

-- Verify structure
SHOW COLUMNS FROM demo_users;
SHOW COLUMNS FROM demo_incident_reports;

-- 6. DROP TABLE (isolated demonstration table)
DROP TABLE IF EXISTS demo_incident_reports;
DROP TABLE IF EXISTS demo_users;

-- 7. DROP DATABASE (clean up isolated demonstration database)
DROP DATABASE IF EXISTS wesafe_ddl_demo;
