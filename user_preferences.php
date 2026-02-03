<?php
/**
 * User Preferences API
 * Manage personal user settings (theme, notifications, etc.)
 */

require_once '../database/db.php';
session_start();
header('Content-Type: application/json');

if (!isLoggedIn()) {
    jsonResponse(false, null, 'Login required');
}

$method = $_SERVER['REQUEST_METHOD'];
$action = $_REQUEST['action'] ?? '';

// ============================================================================
// GET USER PREFERENCES
// ============================================================================
if ($action === 'get' && $method === 'GET') {
    try {
        $sql = "SELECT * FROM user_preferences WHERE user_id = ?";
        $prefs = dbQueryOne($sql, [getCurrentUserId()]);
        
        if (!$prefs) {
            // Create default preferences
            dbExecute("INSERT INTO user_preferences (user_id) VALUES (?)", [getCurrentUserId()]);
            $prefs = dbQueryOne($sql, [getCurrentUserId()]);
        }
        
        jsonResponse(true, $prefs);
        
    } catch (Exception $e) {
        error_log('Get preferences error: ' . $e->getMessage());
        jsonResponse(false, null, 'Error fetching preferences');
    }
}

// ============================================================================
// UPDATE USER PREFERENCES
// ============================================================================
if ($action === 'update' && $method === 'POST') {
    try {
        $data = json_decode(file_get_contents('php://input'), true);
        
        $updates = [];
        $params = [];
        
        if (isset($data['theme'])) {
            $updates[] = "theme = ?";
            $params[] = $data['theme'];
        }
        
        if (isset($data['notifications_enabled'])) {
            $updates[] = "notifications_enabled = ?";
            $params[] = $data['notifications_enabled'] ? 1 : 0;
        }
        
        if (isset($data['email_notifications'])) {
            $updates[] = "email_notifications = ?";
            $params[] = $data['email_notifications'] ? 1 : 0;
        }
        
        if (isset($data['announcement_notifications'])) {
            $updates[] = "announcement_notifications = ?";
            $params[] = $data['announcement_notifications'] ? 1 : 0;
        }
        
        if (isset($data['event_notifications'])) {
            $updates[] = "event_notifications = ?";
            $params[] = $data['event_notifications'] ? 1 : 0;
        }
        
        if (isset($data['chat_notifications'])) {
            $updates[] = "chat_notifications = ?";
            $params[] = $data['chat_notifications'] ? 1 : 0;
        }
        
        if (isset($data['language'])) {
            $updates[] = "language = ?";
            $params[] = $data['language'];
        }
        
        if (isset($data['timezone'])) {
            $updates[] = "timezone = ?";
            $params[] = $data['timezone'];
        }
        
        if (empty($updates)) {
            jsonResponse(false, null, 'No updates provided');
        }
        
        $sql = "UPDATE user_preferences SET " . implode(', ', $updates) . " WHERE user_id = ?";
        $params[] = getCurrentUserId();
        
        dbExecute($sql, $params);
        
        jsonResponse(true, null, 'Preferences updated');
        
    } catch (Exception $e) {
        error_log('Update preferences error: ' . $e->getMessage());
        jsonResponse(false, null, 'Error updating preferences');
    }
}

// ============================================================================
// UPDATE USER PROFILE
// ============================================================================
if ($action === 'update-profile' && $method === 'POST') {
    try {
        $data = json_decode(file_get_contents('php://input'), true);
        
        $updates = [];
        $params = [];
        
        if (isset($data['first_name'])) {
            $updates[] = "first_name = ?";
            $params[] = sanitizeInput($data['first_name']);
        }
        
        if (isset($data['last_name'])) {
            $updates[] = "last_name = ?";
            $params[] = sanitizeInput($data['last_name']);
        }
        
        if (isset($data['email'])) {
            // Check if email is already taken
            $existing = dbQueryOne("SELECT id FROM users WHERE email = ? AND id != ?", [$data['email'], getCurrentUserId()]);
            if ($existing) {
                jsonResponse(false, null, 'Email already in use');
            }
            $updates[] = "email = ?";
            $params[] = sanitizeInput($data['email']);
        }
        
        if (empty($updates)) {
            jsonResponse(false, null, 'No updates provided');
        }
        
        $sql = "UPDATE users SET " . implode(', ', $updates) . " WHERE id = ?";
        $params[] = getCurrentUserId();
        
        dbExecute($sql, $params);
        
        // Update session if email or name changed
        if (isset($data['email'])) {
            $_SESSION['email'] = $data['email'];
        }
        if (isset($data['first_name'])) {
            $_SESSION['first_name'] = $data['first_name'];
        }
        if (isset($data['last_name'])) {
            $_SESSION['last_name'] = $data['last_name'];
        }
        
        jsonResponse(true, null, 'Profile updated');
        
    } catch (Exception $e) {
        error_log('Update profile error: ' . $e->getMessage());
        jsonResponse(false, null, 'Error updating profile');
    }
}

// ============================================================================
// CHANGE PASSWORD
// ============================================================================
if ($action === 'change-password' && $method === 'POST') {
    try {
        $data = json_decode(file_get_contents('php://input'), true);
        
        if (empty($data['current_password']) || empty($data['new_password'])) {
            jsonResponse(false, null, 'Current and new password required');
        }
        
        if (strlen($data['new_password']) < 8) {
            jsonResponse(false, null, 'Password must be at least 8 characters');
        }
        
        // Verify current password
        $user = dbQueryOne("SELECT password_hash FROM users WHERE id = ?", [getCurrentUserId()]);
        
        if (!verifyPassword($data['current_password'], $user['password_hash'])) {
            jsonResponse(false, null, 'Current password is incorrect');
        }
        
        // Update password
        $newHash = hashPassword($data['new_password']);
        dbExecute("UPDATE users SET password_hash = ? WHERE id = ?", [$newHash, getCurrentUserId()]);
        
        jsonResponse(true, null, 'Password changed successfully');
        
    } catch (Exception $e) {
        error_log('Change password error: ' . $e->getMessage());
        jsonResponse(false, null, 'Error changing password');
    }
}

// Invalid action
jsonResponse(false, null, 'Invalid action');
