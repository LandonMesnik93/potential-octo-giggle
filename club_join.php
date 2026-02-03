<?php
/**
 * Club Join Request API
 * Allows users to request to join clubs using access codes
 */

require_once '../database/db.php';
session_start();
header('Content-Type: application/json');

$method = $_SERVER['REQUEST_METHOD'];
$action = $_REQUEST['action'] ?? '';

// ============================================================================
// REQUEST TO JOIN CLUB
// ============================================================================
if ($action === 'request-join' && $method === 'POST') {
    if (!isLoggedIn()) {
        jsonResponse(false, null, 'Login required');
    }
    
    try {
        $data = json_decode(file_get_contents('php://input'), true);
        
        if (empty($data['access_code'])) {
            jsonResponse(false, null, 'Access code is required');
        }
        
        // Find club by access code
        $club = dbQueryOne("SELECT id, name, require_approval FROM clubs WHERE access_code = ? AND is_active = TRUE", 
            [strtoupper($data['access_code'])]);
        
        if (!$club) {
            jsonResponse(false, null, 'Invalid access code');
        }
        
        // Check if user is already a member
        $existing = dbQueryOne("SELECT id, status FROM club_members WHERE club_id = ? AND user_id = ?", 
            [$club['id'], getCurrentUserId()]);
        
        if ($existing) {
            if ($existing['status'] === 'active') {
                jsonResponse(false, null, 'You are already a member of this club');
            } else {
                jsonResponse(false, null, 'You have been removed from this club');
            }
        }
        
        // Check if user already has a pending request
        $pendingRequest = dbQueryOne("SELECT id FROM club_join_requests WHERE club_id = ? AND user_id = ? AND status = 'pending'", 
            [$club['id'], getCurrentUserId()]);
        
        if ($pendingRequest) {
            jsonResponse(false, null, 'You already have a pending request for this club');
        }
        
        // Create join request
        $sql = "INSERT INTO club_join_requests (club_id, user_id, access_code_used, message) 
                VALUES (?, ?, ?, ?)";
        
        $requestId = dbExecute($sql, [
            $club['id'],
            getCurrentUserId(),
            strtoupper($data['access_code']),
            sanitizeInput($data['message'] ?? '')
        ]);
        
        if (!$requestId) {
            jsonResponse(false, null, 'Failed to create join request');
        }
        
        jsonResponse(true, [
            'request_id' => $requestId,
            'club_name' => $club['name']
        ], 'Join request submitted successfully');
        
    } catch (Exception $e) {
        error_log('Join request error: ' . $e->getMessage());
        jsonResponse(false, null, 'Error creating join request');
    }
}

// ============================================================================
// GET PENDING JOIN REQUESTS (for club officers)
// ============================================================================
if ($action === 'pending' && $method === 'GET') {
    if (!isLoggedIn()) {
        jsonResponse(false, null, 'Login required');
    }
    
    $clubId = $_GET['club_id'] ?? null;
    if (!$clubId) {
        jsonResponse(false, null, 'Club ID required');
    }
    
    try {
        // Check if user has permission to manage members
        $permission = checkPermission($clubId, getCurrentUserId(), 'manage_members');
        if (!$permission) {
            jsonResponse(false, null, 'Permission denied');
        }
        
        $sql = "SELECT jr.*, u.email, u.first_name, u.last_name
                FROM club_join_requests jr
                JOIN users u ON jr.user_id = u.id
                WHERE jr.club_id = ? AND jr.status = 'pending'
                ORDER BY jr.created_at ASC";
        
        $requests = dbQuery($sql, [$clubId]);
        jsonResponse(true, $requests);
        
    } catch (Exception $e) {
        error_log('Get join requests error: ' . $e->getMessage());
        jsonResponse(false, null, 'Error fetching join requests');
    }
}

// ============================================================================
// APPROVE JOIN REQUEST
// ============================================================================
if ($action === 'approve' && $method === 'POST') {
    if (!isLoggedIn()) {
        jsonResponse(false, null, 'Login required');
    }
    
    try {
        $data = json_decode(file_get_contents('php://input'), true);
        $requestId = $data['request_id'] ?? null;
        $roleId = $data['role_id'] ?? null;
        
        if (!$requestId || !$roleId) {
            jsonResponse(false, null, 'Request ID and Role ID required');
        }
        
        // Get request details
        $request = dbQueryOne("SELECT * FROM club_join_requests WHERE id = ? AND status = 'pending'", [$requestId]);
        
        if (!$request) {
            jsonResponse(false, null, 'Request not found or already processed');
        }
        
        // Check if user has permission to manage members
        $permission = checkPermission($request['club_id'], getCurrentUserId(), 'manage_members');
        if (!$permission) {
            jsonResponse(false, null, 'Permission denied');
        }
        
        // Verify role belongs to this club
        $role = dbQueryOne("SELECT id FROM club_roles WHERE id = ? AND club_id = ?", [$roleId, $request['club_id']]);
        if (!$role) {
            jsonResponse(false, null, 'Invalid role for this club');
        }
        
        dbBeginTransaction();
        
        try {
            // Add user to club
            $sql = "INSERT INTO club_members (club_id, user_id, role_id, status) 
                    VALUES (?, ?, ?, 'active')";
            dbExecute($sql, [$request['club_id'], $request['user_id'], $roleId]);
            
            // Update request status
            $sql = "UPDATE club_join_requests 
                    SET status = 'approved', reviewed_by = ?, reviewed_at = NOW(), assigned_role_id = ? 
                    WHERE id = ?";
            dbExecute($sql, [getCurrentUserId(), $roleId, $requestId]);
            
            // Add user to general chat room
            $generalRoom = dbQueryOne("SELECT id FROM chat_rooms WHERE club_id = ? AND is_general = TRUE", [$request['club_id']]);
            if ($generalRoom) {
                dbExecute("INSERT INTO chat_room_members (room_id, user_id) VALUES (?, ?)", 
                    [$generalRoom['id'], $request['user_id']]);
            }
            
            dbCommit();
            
            jsonResponse(true, null, 'Member approved and added to club');
            
        } catch (Exception $e) {
            dbRollback();
            throw $e;
        }
        
    } catch (Exception $e) {
        error_log('Approve join error: ' . $e->getMessage());
        jsonResponse(false, null, 'Error approving join request');
    }
}

// ============================================================================
// REJECT JOIN REQUEST
// ============================================================================
if ($action === 'reject' && $method === 'POST') {
    if (!isLoggedIn()) {
        jsonResponse(false, null, 'Login required');
    }
    
    try {
        $data = json_decode(file_get_contents('php://input'), true);
        $requestId = $data['request_id'] ?? null;
        $reason = $data['reason'] ?? '';
        
        if (!$requestId) {
            jsonResponse(false, null, 'Request ID required');
        }
        
        // Get request details
        $request = dbQueryOne("SELECT club_id FROM club_join_requests WHERE id = ? AND status = 'pending'", [$requestId]);
        
        if (!$request) {
            jsonResponse(false, null, 'Request not found or already processed');
        }
        
        // Check if user has permission to manage members
        $permission = checkPermission($request['club_id'], getCurrentUserId(), 'manage_members');
        if (!$permission) {
            jsonResponse(false, null, 'Permission denied');
        }
        
        $sql = "UPDATE club_join_requests 
                SET status = 'rejected', reviewed_by = ?, reviewed_at = NOW(), rejection_reason = ? 
                WHERE id = ?";
        
        dbExecute($sql, [getCurrentUserId(), $reason, $requestId]);
        
        jsonResponse(true, null, 'Request rejected');
        
    } catch (Exception $e) {
        error_log('Reject join error: ' . $e->getMessage());
        jsonResponse(false, null, 'Error rejecting request');
    }
}

// ============================================================================
// GET MY JOIN REQUESTS
// ============================================================================
if ($action === 'my-requests' && $method === 'GET') {
    if (!isLoggedIn()) {
        jsonResponse(false, null, 'Login required');
    }
    
    try {
        $sql = "SELECT jr.*, c.name as club_name, c.logo_url
                FROM club_join_requests jr
                JOIN clubs c ON jr.club_id = c.id
                WHERE jr.user_id = ?
                ORDER BY jr.created_at DESC";
        
        $requests = dbQuery($sql, [getCurrentUserId()]);
        jsonResponse(true, $requests);
        
    } catch (Exception $e) {
        error_log('Get my requests error: ' . $e->getMessage());
        jsonResponse(false, null, 'Error fetching requests');
    }
}

// Helper function to check permissions
function checkPermission($clubId, $userId, $permissionKey) {
    $sql = "SELECT rp.permission_value
            FROM club_members cm
            JOIN role_permissions rp ON cm.role_id = rp.role_id
            WHERE cm.club_id = ? AND cm.user_id = ? AND cm.status = 'active'
            AND rp.permission_key = ?";
    
    $result = dbQueryOne($sql, [$clubId, $userId, $permissionKey]);
    return $result && $result['permission_value'];
}

// Invalid action
jsonResponse(false, null, 'Invalid action');
