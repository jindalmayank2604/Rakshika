-- ============================================================================
-- WeSafe: Women's Safety & Community Security Platform
-- MySQL 8.0+ / 8.4 LTS Normalized Relational Schema (InnoDB, utf8mb4)
-- Migrated from PostgreSQL (server/database/postgres_schema.sql)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS wesafe_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE wesafe_db;

-- Disable FK checks temporarily for clean ordered drop during full rebuild
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS audit_logs;
DROP TABLE IF EXISTS admins;
DROP TABLE IF EXISTS notifications;
DROP TABLE IF EXISTS safety_tips;
DROP TABLE IF EXISTS post_comments;
DROP TABLE IF EXISTS community_posts;
DROP TABLE IF EXISTS route_segments;
DROP TABLE IF EXISTS safety_routes;
DROP TABLE IF EXISTS alert_locations;
DROP TABLE IF EXISTS sos_alerts;
DROP TABLE IF EXISTS safety_ratings;
DROP TABLE IF EXISTS safety_locations;
DROP TABLE IF EXISTS incident_attachments;
DROP TABLE IF EXISTS incident_reports;
DROP TABLE IF EXISTS incident_categories;
DROP TABLE IF EXISTS emergency_contacts;
DROP TABLE IF EXISTS user_roles;
DROP TABLE IF EXISTS roles;
DROP TABLE IF EXISTS user_profiles;
DROP TABLE IF EXISTS users;

SET FOREIGN_KEY_CHECKS = 1;

-- 1. USERS (Core authentication & identity entity)
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('user', 'moderator', 'admin') NOT NULL DEFAULT 'user',
    profile_image TEXT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    is_demo BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_users_email UNIQUE (email),
    CONSTRAINT uq_users_phone UNIQUE (phone),
    CONSTRAINT chk_users_name_len CHECK (CHAR_LENGTH(TRIM(name)) >= 2)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. USER_PROFILES (1-to-1 relationship with users)
CREATE TABLE user_profiles (
    user_id INT PRIMARY KEY,
    date_of_birth DATE NULL,
    blood_group ENUM('A+','A-','B+','B-','AB+','AB-','O+','O-','Unknown') DEFAULT 'Unknown',
    home_city VARCHAR(80) DEFAULT 'Chandigarh',
    home_address VARCHAR(255) NULL,
    bio VARCHAR(500) NULL,
    preferred_language VARCHAR(30) DEFAULT 'English',
    sos_message_template VARCHAR(255) DEFAULT 'EMERGENCY: I need immediate help. Please track my live GPS location.',
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_profiles_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. ROLES (RBAC role catalog)
CREATE TABLE roles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(30) NOT NULL,
    description VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_roles_name UNIQUE (role_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. USER_ROLES (Many-to-Many bridge between users and roles, composite PK)
CREATE TABLE user_roles (
    user_id INT NOT NULL,
    role_id INT NOT NULL,
    assigned_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    assigned_by INT NULL,
    PRIMARY KEY (user_id, role_id),
    CONSTRAINT fk_ur_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_ur_role FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE RESTRICT,
    CONSTRAINT fk_ur_assigned_by FOREIGN KEY (assigned_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. EMERGENCY_CONTACTS (1-to-Many with users)
CREATE TABLE emergency_contacts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    relationship VARCHAR(50) NOT NULL DEFAULT 'Friend',
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    is_verified BOOLEAN NOT NULL DEFAULT TRUE,
    is_demo BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_contacts_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT uq_user_contact_phone UNIQUE (user_id, phone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. INCIDENT_CATEGORIES (Lookup/reference entity for 3NF)
CREATE TABLE incident_categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(60) NOT NULL,
    description VARCHAR(255) NOT NULL,
    default_severity ENUM('Low', 'Medium', 'High', 'Critical') NOT NULL DEFAULT 'Medium',
    color_hex VARCHAR(10) NOT NULL DEFAULT '#a26769',
    icon_name VARCHAR(40) NOT NULL DEFAULT 'ShieldAlert',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_category_name UNIQUE (category_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. SAFETY_LOCATIONS (Monitored areas, safe havens, transit hubs)
CREATE TABLE safety_locations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    location_name VARCHAR(150) NOT NULL,
    city VARCHAR(80) NOT NULL,
    area_zone VARCHAR(100) NOT NULL,
    location_type ENUM('Police Booth', 'Pharmacy / First Aid', 'Transit Safe Zone', 'Hospital', 'University Campus', 'Market Area', 'Bus Stop', 'Residential Zone') NOT NULL,
    latitude DECIMAL(10, 7) NOT NULL,
    longitude DECIMAL(10, 7) NOT NULL,
    phone VARCHAR(30) NULL,
    is_24_7 BOOLEAN NOT NULL DEFAULT TRUE,
    verified BOOLEAN NOT NULL DEFAULT TRUE,
    base_safety_score TINYINT UNSIGNED NOT NULL DEFAULT 80,
    is_demo BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_loc_lat CHECK (latitude BETWEEN -90.0 AND 90.0),
    CONSTRAINT chk_loc_lng CHECK (longitude BETWEEN -180.0 AND 180.0),
    CONSTRAINT chk_loc_score CHECK (base_safety_score BETWEEN 0 AND 100),
    CONSTRAINT uq_location_name_city UNIQUE (location_name, city)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. INCIDENT_REPORTS (Core incident reporting entity)
CREATE TABLE incident_reports (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NULL,
    category_id INT NOT NULL,
    location_id INT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    latitude DECIMAL(10, 7) NOT NULL,
    longitude DECIMAL(10, 7) NOT NULL,
    address VARCHAR(255) NOT NULL DEFAULT 'Detected Location',
    city VARCHAR(80) NOT NULL DEFAULT 'Chandigarh',
    severity ENUM('Low', 'Medium', 'High', 'Critical') NOT NULL DEFAULT 'Medium',
    status ENUM('Pending', 'Submitted', 'Under Review', 'Verified', 'Unresolved', 'Resolved', 'Rejected') NOT NULL DEFAULT 'Unresolved',
    verification_status VARCHAR(50) NOT NULL DEFAULT 'Publicly Live',
    ai_summary TEXT NULL,
    ai_severity_score DECIMAL(4, 2) NULL,
    is_demo BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_reports_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    CONSTRAINT fk_reports_category FOREIGN KEY (category_id) REFERENCES incident_categories(id) ON DELETE RESTRICT,
    CONSTRAINT fk_reports_location FOREIGN KEY (location_id) REFERENCES safety_locations(id) ON DELETE SET NULL,
    CONSTRAINT chk_rep_lat CHECK (latitude BETWEEN -90.0 AND 90.0),
    CONSTRAINT chk_rep_lng CHECK (longitude BETWEEN -180.0 AND 180.0),
    CONSTRAINT chk_rep_ai_score CHECK (ai_severity_score IS NULL OR (ai_severity_score BETWEEN 0.00 AND 10.00))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9. INCIDENT_ATTACHMENTS (1-to-Many media attachments per incident)
CREATE TABLE incident_attachments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    incident_id INT NOT NULL,
    file_url TEXT NOT NULL,
    cloudinary_public_id VARCHAR(255) NULL,
    file_type ENUM('image', 'video', 'document') NOT NULL DEFAULT 'image',
    uploaded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_attach_incident FOREIGN KEY (incident_id) REFERENCES incident_reports(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 10. SAFETY_RATINGS (Many-to-Many user ratings for safety_locations)
CREATE TABLE safety_ratings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    location_id INT NOT NULL,
    user_id INT NOT NULL,
    rating_score TINYINT UNSIGNED NOT NULL,
    lighting_score TINYINT UNSIGNED NOT NULL DEFAULT 3,
    crowd_safety_score TINYINT UNSIGNED NOT NULL DEFAULT 3,
    review_comment VARCHAR(400) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_rating_location FOREIGN KEY (location_id) REFERENCES safety_locations(id) ON DELETE CASCADE,
    CONSTRAINT fk_rating_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT uq_user_location_rating UNIQUE (location_id, user_id),
    CONSTRAINT chk_rating_score CHECK (rating_score BETWEEN 1 AND 5),
    CONSTRAINT chk_lighting_score CHECK (lighting_score BETWEEN 1 AND 5),
    CONSTRAINT chk_crowd_score CHECK (crowd_safety_score BETWEEN 1 AND 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 11. SOS_ALERTS (Emergency SOS triggers)
CREATE TABLE sos_alerts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    alert_status ENUM('Active', 'Acknowledged', 'Resolved', 'Cancelled') NOT NULL DEFAULT 'Active',
    trigger_method ENUM('HoldButton', 'FloatingSOS', 'QuickShortcut', 'API') NOT NULL DEFAULT 'HoldButton',
    message VARCHAR(255) NOT NULL DEFAULT 'Emergency SOS Triggered',
    triggered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    resolved_at TIMESTAMP NULL,
    is_demo BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_sos_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 12. ALERT_LOCATIONS (GPS coordinate history for an SOS alert)
CREATE TABLE alert_locations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    alert_id INT NOT NULL,
    latitude DECIMAL(10, 7) NOT NULL,
    longitude DECIMAL(10, 7) NOT NULL,
    address VARCHAR(255) NULL,
    accuracy_meters DECIMAL(6, 2) DEFAULT 10.00,
    recorded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_alert_loc_sos FOREIGN KEY (alert_id) REFERENCES sos_alerts(id) ON DELETE CASCADE,
    CONSTRAINT chk_alert_lat CHECK (latitude BETWEEN -90.0 AND 90.0),
    CONSTRAINT chk_alert_lng CHECK (longitude BETWEEN -180.0 AND 180.0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 13. SAFETY_ROUTES (Recommended safe corridors; JSONB migrated to JSON)
CREATE TABLE safety_routes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    origin_name VARCHAR(150) NOT NULL,
    destination_name VARCHAR(150) NOT NULL,
    city VARCHAR(80) NOT NULL DEFAULT 'Chandigarh',
    safety_score TINYINT UNSIGNED NOT NULL DEFAULT 90,
    distance_km DECIMAL(5, 2) NOT NULL,
    estimated_minutes INT NOT NULL,
    lighting_index TINYINT UNSIGNED NOT NULL DEFAULT 90,
    cctv_coverage_pct TINYINT UNSIGNED NOT NULL DEFAULT 85,
    police_booths_count TINYINT UNSIGNED NOT NULL DEFAULT 2,
    waypoints JSON NULL,
    is_demo BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_route_score CHECK (safety_score BETWEEN 0 AND 100),
    CONSTRAINT chk_route_dist CHECK (distance_km > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 14. ROUTE_SEGMENTS (Normalized segments of each safety_route)
CREATE TABLE route_segments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    route_id INT NOT NULL,
    segment_order SMALLINT UNSIGNED NOT NULL,
    segment_name VARCHAR(150) NOT NULL,
    start_lat DECIMAL(10, 7) NOT NULL,
    start_lng DECIMAL(10, 7) NOT NULL,
    end_lat DECIMAL(10, 7) NOT NULL,
    end_lng DECIMAL(10, 7) NOT NULL,
    lighting_status ENUM('Well-Lit', 'Moderate', 'Poor') NOT NULL DEFAULT 'Well-Lit',
    risk_level ENUM('Low', 'Medium', 'High') NOT NULL DEFAULT 'Low',
    cctv_present BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_seg_route FOREIGN KEY (route_id) REFERENCES safety_routes(id) ON DELETE CASCADE,
    CONSTRAINT uq_route_seg_order UNIQUE (route_id, segment_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 15. COMMUNITY_POSTS (Community safety updates & discussions)
CREATE TABLE community_posts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    location_id INT NULL,
    title VARCHAR(200) NOT NULL,
    content TEXT NOT NULL,
    post_type ENUM('Safety Update', 'Alert', 'Tip', 'Discussion') NOT NULL DEFAULT 'Safety Update',
    city VARCHAR(80) NOT NULL DEFAULT 'Chandigarh',
    upvotes_count INT UNSIGNED NOT NULL DEFAULT 0,
    is_pinned BOOLEAN NOT NULL DEFAULT FALSE,
    is_demo BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_post_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_post_location FOREIGN KEY (location_id) REFERENCES safety_locations(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 16. POST_COMMENTS (1-to-Many comments on community_posts)
CREATE TABLE post_comments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    comment_text VARCHAR(600) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_comment_post FOREIGN KEY (post_id) REFERENCES community_posts(id) ON DELETE CASCADE,
    CONSTRAINT fk_comment_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 17. SAFETY_TIPS (Curated safety tips carousel)
CREATE TABLE safety_tips (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(120) NOT NULL,
    tip_content VARCHAR(500) NOT NULL,
    category ENUM('Travel', 'Awareness', 'Preparedness', 'Fast Action', 'Digital Safety') NOT NULL DEFAULT 'Awareness',
    priority_order SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 18. NOTIFICATIONS (User alerts & mock SOS notifications)
CREATE TABLE notifications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    alert_id INT NULL,
    incident_id INT NULL,
    title VARCHAR(150) NOT NULL,
    message TEXT NOT NULL,
    type ENUM('report_submitted', 'report_verified', 'report_resolved', 'safety_alert', 'sos_alert', 'contact_alert', 'general') NOT NULL DEFAULT 'general',
    delivery_channel ENUM('in_app', 'mock_sms', 'mock_email') NOT NULL DEFAULT 'in_app',
    delivery_status ENUM('Pending', 'Delivered (Mock)', 'Read', 'Failed') NOT NULL DEFAULT 'Delivered (Mock)',
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notif_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_notif_alert FOREIGN KEY (alert_id) REFERENCES sos_alerts(id) ON DELETE SET NULL,
    CONSTRAINT fk_notif_incident FOREIGN KEY (incident_id) REFERENCES incident_reports(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 19. ADMINS (Specialization entity for administrators)
CREATE TABLE admins (
    admin_id INT PRIMARY KEY,
    department VARCHAR(100) NOT NULL DEFAULT 'Community Safety & Moderation',
    badge_number VARCHAR(40) NOT NULL,
    jurisdiction_city VARCHAR(80) NOT NULL DEFAULT 'Tricity & Patiala',
    access_level ENUM('SuperAdmin', 'Moderator', 'Analyst') NOT NULL DEFAULT 'Moderator',
    appointed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_admin_user FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT uq_admin_badge UNIQUE (badge_number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 20. AUDIT_LOGS (Moderation & trigger-driven audit trail)
CREATE TABLE audit_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    admin_id INT NULL,
    incident_id INT NULL,
    previous_status VARCHAR(30) NULL,
    new_status VARCHAR(30) NULL,
    action_type VARCHAR(50) NOT NULL DEFAULT 'STATUS_CHANGE',
    action_note TEXT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_audit_admin FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE SET NULL,
    CONSTRAINT fk_audit_incident FOREIGN KEY (incident_id) REFERENCES incident_reports(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Core Indexes for Frequently Queried Columns
CREATE INDEX idx_incident_user ON incident_reports(user_id);
CREATE INDEX idx_incident_category ON incident_reports(category_id);
CREATE INDEX idx_incident_location_id ON incident_reports(location_id);
CREATE INDEX idx_incident_coords ON incident_reports(latitude, longitude);
CREATE INDEX idx_incident_status ON incident_reports(status);
CREATE INDEX idx_incident_date ON incident_reports(created_at);
CREATE INDEX idx_incident_city ON incident_reports(city);

CREATE INDEX idx_contacts_user ON emergency_contacts(user_id);
CREATE INDEX idx_sos_user_status ON sos_alerts(user_id, alert_status);
CREATE INDEX idx_alert_loc_alert ON alert_locations(alert_id);
CREATE INDEX idx_notif_user_read ON notifications(user_id, is_read);
CREATE INDEX idx_audit_incident ON audit_logs(incident_id);
CREATE INDEX idx_posts_city_date ON community_posts(city, created_at);
