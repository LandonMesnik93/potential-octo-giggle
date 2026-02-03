-- ============================================================================
-- Club Hub Enhanced Database Schema
-- Multi-Club System with Authentication, Role Management & Super Owner Dashboard
-- ============================================================================

-- Drop existing tables (in reverse order of dependencies)
DROP TABLE IF EXISTS chat_messages;
DROP TABLE IF EXISTS chat_room_members;
DROP TABLE IF EXISTS chat_rate_limits;
DROP TABLE IF EXISTS chat_rooms;
DROP TABLE IF EXISTS club_attendance;
DROP TABLE IF EXISTS event_attendees;
DROP TABLE IF EXISTS events;
DROP TABLE IF EXISTS announcements;
DROP TABLE IF EXISTS club_join_requests;
DROP TABLE IF EXISTS club_members;
DROP TABLE IF EXISTS role_permissions;
DROP TABLE IF EXISTS club_roles;
DROP TABLE IF EXISTS club_creation_requests;
DROP TABLE IF EXISTS clubs;
DROP TABLE IF EXISTS user_preferences;
DROP TABLE IF EXISTS users;

-- ============================================================================
-- USERS TABLE
-- ============================================================================
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    is_system_owner BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    last_login TIMESTAMP NULL,
    email_verified BOOLEAN DEFAULT FALSE,
    verification_token VARCHAR(64) NULL,
    reset_token VARCHAR(64) NULL,
    reset_token_expires TIMESTAMP NULL,
    INDEX idx_email (email),
    INDEX idx_system_owner (is_system_owner),
    INDEX idx_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- USER PREFERENCES TABLE
-- ============================================================================
CREATE TABLE user_preferences (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    theme ENUM('light', 'dark', 'auto') DEFAULT 'light',
    notifications_enabled BOOLEAN DEFAULT TRUE,
    email_notifications BOOLEAN DEFAULT TRUE,
    announcement_notifications BOOLEAN DEFAULT TRUE,
    event_notifications BOOLEAN DEFAULT TRUE,
    chat_notifications BOOLEAN DEFAULT TRUE,
    language VARCHAR(10) DEFAULT 'en',
    timezone VARCHAR(50) DEFAULT 'UTC',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_prefs (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- CLUB CREATION REQUESTS TABLE
-- ============================================================================
CREATE TABLE club_creation_requests (
    id INT AUTO_INCREMENT PRIMARY KEY,
    requested_by INT NOT NULL,
    club_name VARCHAR(255) NOT NULL,
    description TEXT NULL,
    staff_advisor VARCHAR(255) NULL,
    president_name VARCHAR(255) NOT NULL,
    requester_comment TEXT NULL,
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    reviewed_at TIMESTAMP NULL,
    rejection_reason TEXT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (requested_by) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_status (status),
    INDEX idx_requested_by (requested_by),
    INDEX idx_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- CLUBS TABLE
-- ============================================================================
CREATE TABLE clubs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    staff_advisor VARCHAR(255) NULL,
    logo_url VARCHAR(500),
    banner_url VARCHAR(500),
    access_code VARCHAR(20) NOT NULL UNIQUE,
    theme_primary_color VARCHAR(7) DEFAULT '#3b82f6',
    theme_secondary_color VARCHAR(7) DEFAULT '#8b5cf6',
    theme_accent_color VARCHAR(7) DEFAULT '#f59e0b',
    current_president_id INT NULL,
    meeting_schedule VARCHAR(255),
    require_approval BOOLEAN DEFAULT TRUE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    created_from_request_id INT NULL,
    INDEX idx_access_code (access_code),
    INDEX idx_active (is_active),
    INDEX idx_president (current_president_id),
    FOREIGN KEY (current_president_id) REFERENCES users(id) ON DELETE SET NULL,
    FOREIGN KEY (created_from_request_id) REFERENCES club_creation_requests(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- CLUB ROLES TABLE
-- ============================================================================
CREATE TABLE club_roles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    club_id INT NOT NULL,
    role_name VARCHAR(100) NOT NULL,
    role_description TEXT NULL,
    is_system_role BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (club_id) REFERENCES clubs(id) ON DELETE CASCADE,
    UNIQUE KEY unique_club_role (club_id, role_name),
    INDEX idx_club (club_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- ROLE PERMISSIONS TABLE
-- ============================================================================
CREATE TABLE role_permissions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    role_id INT NOT NULL,
    permission_key VARCHAR(100) NOT NULL,
    permission_value BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (role_id) REFERENCES club_roles(id) ON DELETE CASCADE,
    UNIQUE KEY unique_role_permission (role_id, permission_key),
    INDEX idx_role (role_id),
    INDEX idx_permission (permission_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Permission keys:
-- view_announcements, create_announcements, edit_announcements, delete_announcements
-- view_events, create_events, edit_events, delete_events
-- view_members, manage_members, remove_members
-- view_attendance, export_attendance
-- view_stats
-- modify_club_settings
-- create_roles, assign_roles, manage_roles
-- access_chat

-- ============================================================================
-- CLUB MEMBERS TABLE
-- ============================================================================
CREATE TABLE club_members (
    id INT AUTO_INCREMENT PRIMARY KEY,
    club_id INT NOT NULL,
    user_id INT NOT NULL,
    role_id INT NOT NULL,
    is_president BOOLEAN DEFAULT FALSE,
    status ENUM('active', 'inactive', 'removed') DEFAULT 'active',
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_activity TIMESTAMP NULL,
    FOREIGN KEY (club_id) REFERENCES clubs(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (role_id) REFERENCES club_roles(id) ON DELETE RESTRICT,
    UNIQUE KEY unique_club_member (club_id, user_id),
    INDEX idx_club (club_id),
    INDEX idx_user (user_id),
    INDEX idx_role (role_id),
    INDEX idx_status (status),
    INDEX idx_president (is_president)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- CLUB JOIN REQUESTS TABLE
-- ============================================================================
CREATE TABLE club_join_requests (
    id INT AUTO_INCREMENT PRIMARY KEY,
    club_id INT NOT NULL,
    user_id INT NOT NULL,
    access_code_used VARCHAR(20) NOT NULL,
    message TEXT NULL,
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    reviewed_by INT NULL,
    reviewed_at TIMESTAMP NULL,
    assigned_role_id INT NULL,
    rejection_reason TEXT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (club_id) REFERENCES clubs(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (reviewed_by) REFERENCES users(id) ON DELETE SET NULL,
    FOREIGN KEY (assigned_role_id) REFERENCES club_roles(id) ON DELETE SET NULL,
    UNIQUE KEY unique_pending_request (club_id, user_id, status),
    INDEX idx_club (club_id),
    INDEX idx_user (user_id),
    INDEX idx_status (status),
    INDEX idx_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- ANNOUNCEMENTS TABLE
-- ============================================================================
CREATE TABLE announcements (
    id INT AUTO_INCREMENT PRIMARY KEY,
    club_id INT NOT NULL,
    user_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    priority ENUM('normal', 'high', 'urgent') DEFAULT 'normal',
    is_pinned BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (club_id) REFERENCES clubs(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_club (club_id),
    INDEX idx_priority (priority),
    INDEX idx_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- EVENTS TABLE
-- ============================================================================
CREATE TABLE events (
    id INT AUTO_INCREMENT PRIMARY KEY,
    club_id INT NOT NULL,
    created_by INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    event_date DATETIME NOT NULL,
    location VARCHAR(255),
    max_attendees INT NULL,
    require_rsvp BOOLEAN DEFAULT FALSE,
    is_cancelled BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (club_id) REFERENCES clubs(id) ON DELETE CASCADE,
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_club (club_id),
    INDEX idx_event_date (event_date),
    INDEX idx_created_by (created_by)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- EVENT ATTENDEES TABLE
-- ============================================================================
CREATE TABLE event_attendees (
    id INT AUTO_INCREMENT PRIMARY KEY,
    event_id INT NOT NULL,
    user_id INT NOT NULL,
    status ENUM('going', 'maybe', 'not_going') DEFAULT 'going',
    rsvp_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    checked_in BOOLEAN DEFAULT FALSE,
    checked_in_at TIMESTAMP NULL,
    FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_event_attendee (event_id, user_id),
    INDEX idx_event (event_id),
    INDEX idx_user (user_id),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- CLUB ATTENDANCE TABLE (Daily Sign-in)
-- ============================================================================
CREATE TABLE club_attendance (
    id INT AUTO_INCREMENT PRIMARY KEY,
    club_id INT NOT NULL,
    student_id VARCHAR(50) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    grade_level ENUM('9', '10', '11', '12') NULL,
    sign_in_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    notes TEXT NULL,
    FOREIGN KEY (club_id) REFERENCES clubs(id) ON DELETE CASCADE,
    INDEX idx_club (club_id),
    INDEX idx_student (student_id),
    INDEX idx_sign_in_date (sign_in_time),
    INDEX idx_student_date (student_id, sign_in_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- CHAT ROOMS TABLE
-- ============================================================================
CREATE TABLE chat_rooms (
    id INT AUTO_INCREMENT PRIMARY KEY,
    club_id INT NOT NULL,
    room_name VARCHAR(100) NOT NULL,
    description TEXT,
    created_by INT NOT NULL,
    is_general BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (club_id) REFERENCES clubs(id) ON DELETE CASCADE,
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_club (club_id),
    INDEX idx_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- CHAT ROOM MEMBERS TABLE
-- ============================================================================
CREATE TABLE chat_room_members (
    id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    user_id INT NOT NULL,
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_seen TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (room_id) REFERENCES chat_rooms(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_room_member (room_id, user_id),
    INDEX idx_room (room_id),
    INDEX idx_user (user_id),
    INDEX idx_last_seen (last_seen)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- CHAT MESSAGES TABLE
-- ============================================================================
CREATE TABLE chat_messages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    user_id INT NULL,
    username VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    message_hash VARCHAR(32) NULL,
    is_system_message BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (room_id) REFERENCES chat_rooms(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_room (room_id),
    INDEX idx_user (user_id),
    INDEX idx_created (created_at),
    INDEX idx_hash (message_hash)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- CHAT RATE LIMITS TABLE
-- ============================================================================
CREATE TABLE chat_rate_limits (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NULL,
    ip_address VARCHAR(45) NULL,
    action_type VARCHAR(50) NOT NULL,
    action_count INT DEFAULT 1,
    window_start TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_action TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_action (user_id, action_type),
    INDEX idx_ip_action (ip_address, action_type),
    INDEX idx_window (window_start)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- SAMPLE DATA
-- ============================================================================

-- System Owner (password: 'superadmin123')
INSERT INTO users (email, password_hash, first_name, last_name, is_system_owner, is_active, email_verified) VALUES
('owner@clubhub.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'System', 'Owner', TRUE, TRUE, TRUE);

-- Regular test users (password: 'password123')
INSERT INTO users (email, password_hash, first_name, last_name, email_verified) VALUES
('john.doe@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'John', 'Doe', TRUE),
('jane.smith@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Jane', 'Smith', TRUE),
('bob.johnson@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Bob', 'Johnson', TRUE);

-- User preferences for test users
INSERT INTO user_preferences (user_id, theme) VALUES
(1, 'dark'),
(2, 'light'),
(3, 'light'),
(4, 'dark');

-- Sample approved club creation request
INSERT INTO club_creation_requests (requested_by, club_name, description, staff_advisor, president_name, status, reviewed_at) VALUES
(2, 'Drama Club', 'A creative space for students passionate about theater and performance arts.', 'Ms. Anderson', 'John Doe', 'approved', NOW());

-- Sample club (created from approved request)
INSERT INTO clubs (name, description, staff_advisor, access_code, current_president_id, created_from_request_id) VALUES
('Drama Club', 'A creative space for students passionate about theater and performance arts.', 'Ms. Anderson', 'DRAMA2024', 2, 1);

-- Create default roles for Drama Club
INSERT INTO club_roles (club_id, role_name, role_description, is_system_role) VALUES
(1, 'President', 'Club president with full permissions', TRUE),
(1, 'Vice President', 'Assists president and manages operations', TRUE),
(1, 'Member', 'Regular club member', TRUE);

-- Set permissions for President role (full access)
INSERT INTO role_permissions (role_id, permission_key, permission_value) VALUES
(1, 'view_announcements', TRUE),
(1, 'create_announcements', TRUE),
(1, 'edit_announcements', TRUE),
(1, 'delete_announcements', TRUE),
(1, 'view_events', TRUE),
(1, 'create_events', TRUE),
(1, 'edit_events', TRUE),
(1, 'delete_events', TRUE),
(1, 'view_members', TRUE),
(1, 'manage_members', TRUE),
(1, 'remove_members', TRUE),
(1, 'view_attendance', TRUE),
(1, 'export_attendance', TRUE),
(1, 'view_stats', TRUE),
(1, 'modify_club_settings', TRUE),
(1, 'create_roles', TRUE),
(1, 'assign_roles', TRUE),
(1, 'manage_roles', TRUE),
(1, 'access_chat', TRUE);

-- Set permissions for Vice President role (most access)
INSERT INTO role_permissions (role_id, permission_key, permission_value) VALUES
(2, 'view_announcements', TRUE),
(2, 'create_announcements', TRUE),
(2, 'edit_announcements', TRUE),
(2, 'delete_announcements', FALSE),
(2, 'view_events', TRUE),
(2, 'create_events', TRUE),
(2, 'edit_events', TRUE),
(2, 'delete_events', FALSE),
(2, 'view_members', TRUE),
(2, 'manage_members', TRUE),
(2, 'remove_members', FALSE),
(2, 'view_attendance', TRUE),
(2, 'export_attendance', TRUE),
(2, 'view_stats', TRUE),
(2, 'modify_club_settings', FALSE),
(2, 'create_roles', FALSE),
(2, 'assign_roles', TRUE),
(2, 'manage_roles', FALSE),
(2, 'access_chat', TRUE);

-- Set permissions for Member role (limited access)
INSERT INTO role_permissions (role_id, permission_key, permission_value) VALUES
(3, 'view_announcements', TRUE),
(3, 'create_announcements', FALSE),
(3, 'edit_announcements', FALSE),
(3, 'delete_announcements', FALSE),
(3, 'view_events', TRUE),
(3, 'create_events', FALSE),
(3, 'edit_events', FALSE),
(3, 'delete_events', FALSE),
(3, 'view_members', TRUE),
(3, 'manage_members', FALSE),
(3, 'remove_members', FALSE),
(3, 'view_attendance', FALSE),
(3, 'export_attendance', FALSE),
(3, 'view_stats', FALSE),
(3, 'modify_club_settings', FALSE),
(3, 'create_roles', FALSE),
(3, 'assign_roles', FALSE),
(3, 'manage_roles', FALSE),
(3, 'access_chat', TRUE);

-- Add John as President of Drama Club
INSERT INTO club_members (club_id, user_id, role_id, is_president, status) VALUES
(1, 2, 1, TRUE, 'active');

-- Add other members
INSERT INTO club_members (club_id, user_id, role_id, status) VALUES
(1, 3, 2, 'active'),
(1, 4, 3, 'active');

-- Sample pending club creation request
INSERT INTO club_creation_requests (requested_by, club_name, description, staff_advisor, president_name, requester_comment, status) VALUES
(3, 'Robotics Club', 'Build, program, and compete with robots.', 'Mr. Thompson', 'Jane Smith', 'I would like to be Vice President if possible', 'pending');

-- Sample chat room
INSERT INTO chat_rooms (club_id, room_name, description, created_by, is_general) VALUES
(1, 'General', 'Main chat room for everyone', 2, TRUE);

-- Sample announcements
INSERT INTO announcements (club_id, user_id, title, content, priority) VALUES
(1, 2, 'Welcome to Drama Club!', 'We are excited to have you join us this semester. Check the schedule for upcoming rehearsals.', 'normal'),
(1, 2, 'Rehearsal This Friday', 'Don''t forget we have rehearsal this Friday at 3:30 PM in the auditorium. Please be on time!', 'high');

-- Sample events
INSERT INTO events (club_id, created_by, title, description, event_date, location) VALUES
(1, 2, 'Spring Play Performance', 'Our annual spring play performance. Invite your friends and family!', DATE_ADD(NOW(), INTERVAL 30 DAY), 'School Auditorium'),
(1, 2, 'Technical Rehearsal', 'Full technical rehearsal with lights, sound, and costumes.', DATE_ADD(NOW(), INTERVAL 7 DAY), 'Auditorium');
