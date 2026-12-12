-- ============================================================================
-- WeSafe: Normalization Demonstration (1NF -> 2NF -> 3NF -> BCNF)
-- Executed in an isolated schema (wesafe_norm_demo) with sample records,
-- demonstrating Lossless Join & Dependency Preservation.
-- ============================================================================

CREATE DATABASE IF NOT EXISTS wesafe_norm_demo
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE wesafe_norm_demo;

-- ============================================================================
-- EXAMPLE 1: Unnormalized User-Contact-Report Relation -> 1NF -> 2NF -> 3NF
-- Unnormalized: UserReport(user_id, user_name, city, contact_phones_csv, category_id, category_name, default_severity, report_id, title)
-- ============================================================================

-- Step 1 (1NF): Atomic values (no repeating groups / CSV phones)
CREATE TABLE norm_1nf_user_report (
    user_id INT NOT NULL,
    report_id INT NOT NULL,
    user_name VARCHAR(100) NOT NULL,
    home_city VARCHAR(80) NOT NULL,
    category_id INT NOT NULL,
    category_name VARCHAR(60) NOT NULL,
    default_severity VARCHAR(20) NOT NULL,
    report_title VARCHAR(200) NOT NULL,
    PRIMARY KEY (user_id, report_id)
) ENGINE=InnoDB;

INSERT INTO norm_1nf_user_report VALUES
(2, 1, 'Priya Sharma', 'Rajpura', 1, 'Poor Lighting', 'Medium', 'Dark stretch near Rajpura Old Bus Stand'),
(2, 6, 'Priya Sharma', 'Rajpura', 7, 'Unsafe Transit Stop', 'High', 'Unmonitored night bus pickup at Rajpura Bypass'),
(6, 2, 'Ananya Sharma', 'Rajpura', 2, 'Harassment', 'High', 'Verbal harassment near Rajpura Auto Stand');

-- Step 2 (2NF): Remove partial dependencies (user_id -> user_name, home_city)
CREATE TABLE norm_2nf_users (
    user_id INT PRIMARY KEY,
    user_name VARCHAR(100) NOT NULL,
    home_city VARCHAR(80) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE norm_2nf_reports (
    report_id INT PRIMARY KEY,
    user_id INT NOT NULL,
    category_id INT NOT NULL,
    category_name VARCHAR(60) NOT NULL,
    default_severity VARCHAR(20) NOT NULL,
    report_title VARCHAR(200) NOT NULL,
    FOREIGN KEY (user_id) REFERENCES norm_2nf_users(user_id)
) ENGINE=InnoDB;

INSERT INTO norm_2nf_users SELECT DISTINCT user_id, user_name, home_city FROM norm_1nf_user_report;
INSERT INTO norm_2nf_reports SELECT report_id, user_id, category_id, category_name, default_severity, report_title FROM norm_1nf_user_report;

-- Step 3 (3NF): Remove transitive dependency (report_id -> category_id -> category_name, default_severity)
CREATE TABLE norm_3nf_categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(60) NOT NULL UNIQUE,
    default_severity VARCHAR(20) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE norm_3nf_reports (
    report_id INT PRIMARY KEY,
    user_id INT NOT NULL,
    category_id INT NOT NULL,
    report_title VARCHAR(200) NOT NULL,
    FOREIGN KEY (user_id) REFERENCES norm_2nf_users(user_id),
    FOREIGN KEY (category_id) REFERENCES norm_3nf_categories(category_id)
) ENGINE=InnoDB;

INSERT INTO norm_3nf_categories SELECT DISTINCT category_id, category_name, default_severity FROM norm_2nf_reports;
INSERT INTO norm_3nf_reports SELECT report_id, user_id, category_id, report_title FROM norm_2nf_reports;

-- Verify Lossless Join: Natural join of 3NF tables reconstructs exact original tuples with 0 spurious rows
SELECT u.user_id, r.report_id, u.user_name, u.home_city, c.category_id, c.category_name, c.default_severity, r.report_title
FROM norm_3nf_reports r
JOIN norm_2nf_users u ON r.user_id = u.user_id
JOIN norm_3nf_categories c ON r.category_id = c.category_id
ORDER BY r.report_id;

-- ============================================================================
-- EXAMPLE 2: BCNF Decomposition (Location-Zone-Moderator Assignment)
-- Relation: ZoneMod(location_id, area_zone, moderator_id)
-- Suppose each moderator oversees one area_zone (moderator_id -> area_zone),
-- and (location_id, area_zone) is a candidate key.
-- BCNF decomposes into: ModZone(moderator_id, area_zone) & LocMod(location_id, moderator_id)
-- ============================================================================
CREATE TABLE norm_bcnf_mod_zone (
    moderator_id INT PRIMARY KEY,
    area_zone VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE norm_bcnf_loc_mod (
    location_id INT NOT NULL,
    moderator_id INT NOT NULL,
    PRIMARY KEY (location_id, moderator_id),
    FOREIGN KEY (moderator_id) REFERENCES norm_bcnf_mod_zone(moderator_id)
) ENGINE=InnoDB;

INSERT INTO norm_bcnf_mod_zone VALUES (4, 'Phase 3B2 Mohali'), (5, 'Sector 17 Chandigarh');
INSERT INTO norm_bcnf_loc_mod VALUES (13, 4), (5, 5);

SELECT lm.location_id, mz.area_zone, lm.moderator_id
FROM norm_bcnf_loc_mod lm
JOIN norm_bcnf_mod_zone mz ON lm.moderator_id = mz.moderator_id;

-- Clean up isolated normalization demo database
DROP DATABASE IF EXISTS wesafe_norm_demo;
