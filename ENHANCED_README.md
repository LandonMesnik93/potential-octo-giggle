# Club Hub - Enhanced Multi-Club Management System

A complete, production-ready multi-club management system with authentication, role-based permissions, and super owner dashboard.

## 🚀 New Features

### ✅ **Multi-Club Support**
- Users can be members of multiple clubs
- Each club operates independently with its own settings and members

### ✅ **Authentication System**
- User registration and login
- Secure password hashing (bcrypt)
- Session management
- Email verification support

### ✅ **Super Owner Dashboard**
- System-wide view of all clubs and users
- Approve/reject club creation requests
- Manage users (activate/deactivate)
- Access any club's dashboard
- View system statistics

### ✅ **Club Creation Request System**
- Users can request to create new clubs
- Requires super owner approval
- Clubs get unique access codes upon approval
- Creator automatically becomes club president

### ✅ **Club Join System**
- Users join clubs using access codes
- Join requests require officer approval
- Officers can assign roles upon approval

### ✅ **Advanced Role Management**
- Create unlimited custom roles per club
- Granular permissions for each role
- Real-time role preview showing UI visibility
- Assign/reassign roles to members
- Cannot delete roles with active members

### ✅ **Permission System**
19 granular permissions per role:
- **Announcements**: view, create, edit, delete
- **Events**: view, create, edit, delete
- **Members**: view, manage, remove
- **Attendance**: view, export
- **Stats**: view statistics
- **Settings**: modify club settings
- **Roles**: create, assign, manage
- **Chat**: access chat rooms

### ✅ **Personal Settings**
- Theme preferences (light/dark)
- Notification settings
- Profile management
- Password change
- Settings persist per user across all clubs

### ✅ **Club Settings**
- Accessible based on permissions
- Club information
- Access code management
- Club branding/theming

## 📁 File Structure

```
club-hub/
├── index.html                    # Main application (updated)
├── login.html                    # Login page (NEW)
├── register.html                 # Registration page (NEW)
├── super-owner-dashboard.html    # Super owner dashboard (NEW)
├── styles.css                    # Modern minimalist styles
├── app.js                        # Frontend JavaScript (updated)
├── database/
│   ├── db.php                    # Database connection
│   └── enhanced_schema.sql       # NEW enhanced database schema
└── api/
    ├── auth.php                  # Authentication (NEW)
    ├── club_requests.php         # Club creation requests (NEW)
    ├── club_join.php             # Join club requests (NEW)
    ├── super_owner.php           # Super owner API (NEW)
    ├── roles.php                 # Role management (NEW)
    ├── user_preferences.php      # User preferences (NEW)
    ├── stats.php                 # Dashboard stats (updated)
    ├── announcements.php         # Announcements API
    ├── events.php                # Events API
    ├── members.php               # Members API (updated)
    ├── signin.php                # Sign-in API
    └── attendance.php            # Attendance API
```

## 🔧 Installation

### 1. Database Setup

```bash
# Create database
mysql -u root -p

CREATE DATABASE club_hub;
USE club_hub;

# Import enhanced schema
mysql -u root -p club_hub < database/enhanced_schema.sql
```

### 2. Configure Database Connection

Edit `database/db.php` and update credentials:

```php
define('DB_HOST', 'localhost');
define('DB_NAME', 'club_hub');
define('DB_USER', 'your_username');
define('DB_PASS', 'your_password');
```

### 3. Default Accounts

After running the schema, you'll have these test accounts:

**Super Owner (System Admin):**
- Email: `owner@clubhub.com`
- Password: `superadmin123`
- Can approve clubs, manage all users, access everything

**Test User (John Doe - Drama Club President):**
- Email: `john.doe@example.com`
- Password: `password123`
- President of Drama Club

**Test User (Jane Smith):**
- Email: `jane.smith@example.com`
- Password: `password123`
- Vice President of Drama Club

**Test User (Bob Johnson):**
- Email: `bob.johnson@example.com`
- Password: `password123`
- Member of Drama Club

⚠️ **IMPORTANT**: Change these credentials immediately in production!

## 🎯 User Workflows

### For Regular Users

1. **Register Account**
   - Go to `/register.html`
   - Create account with email and password
   - Automatically logged in after registration

2. **Request to Create a Club**
   - Click "Request New Club" in dashboard
   - Fill out club information:
     - Club name (required)
     - Description (optional)
     - Staff advisor (optional)
     - President name (required)
     - Comments for super owner (optional)
   - Wait for super owner approval

3. **Join an Existing Club**
   - Get access code from club officer
   - Click "Join Club" in dashboard
   - Enter access code
   - Wait for officer approval

4. **Manage Personal Settings**
   - Click on user avatar → Settings
   - Update profile, theme, notifications
   - Change password

### For Club Officers

1. **Manage Join Requests**
   - View pending requests in Members section
   - See requester's information
   - Assign a role and approve, or reject

2. **Create Custom Roles**
   - Go to Club Settings → Roles
   - Click "Create Role"
   - Set granular permissions
   - Preview what users will see
   - Save role

3. **Assign Roles**
   - Go to Members section
   - Click on member
   - Select new role
   - View preview of their permissions

4. **Change President**
   - Go to Members section
   - Select new president
   - Click "Set as President"
   - Must always have one president

### For Super Owner

1. **Access Super Dashboard**
   - Login as super owner
   - Automatically redirected to super dashboard
   - View system-wide statistics

2. **Approve Club Requests**
   - View pending requests
   - Review club information
   - See requester's comments
   - Approve or reject with reason
   - Approved clubs get access code

3. **Manage All Clubs**
   - View all clubs in system
   - Access any club's dashboard
   - Deactivate clubs if needed

4. **Manage Users**
   - View all registered users
   - Activate/deactivate accounts
   - See user club memberships

5. **Update Request Roles**
   - Before approving, can add notes
   - After approval, can access club and change member's role

## 🔐 API Endpoints

### Authentication (`/api/auth.php`)

**Register**
```
POST /api/auth.php?action=register
{
  "email": "user@example.com",
  "password": "password123",
  "first_name": "John",
  "last_name": "Doe"
}
```

**Login**
```
POST /api/auth.php?action=login
{
  "email": "user@example.com",
  "password": "password123"
}
```

**Check Session**
```
GET /api/auth.php?action=check
```

**Get My Clubs**
```
GET /api/auth.php?action=my-clubs
```

**Logout**
```
POST /api/auth.php?action=logout
```

### Club Requests (`/api/club_requests.php`)

**Create Club Request**
```
POST /api/club_requests.php?action=create
{
  "club_name": "Robotics Club",
  "description": "Build and program robots",
  "staff_advisor": "Mr. Thompson",
  "president_name": "Jane Smith",
  "requester_comment": "I'd like to be VP if possible"
}
```

**Get My Requests**
```
GET /api/club_requests.php?action=my-requests
```

### Club Join (`/api/club_join.php`)

**Request to Join**
```
POST /api/club_join.php?action=request-join
{
  "access_code": "DRAMA2024",
  "message": "I'm interested in theater"
}
```

**Get Pending Requests (officers)**
```
GET /api/club_join.php?action=pending&club_id=1
```

**Approve Request**
```
POST /api/club_join.php?action=approve
{
  "request_id": 5,
  "role_id": 3
}
```

**Reject Request**
```
POST /api/club_join.php?action=reject
{
  "request_id": 5,
  "reason": "Not accepting new members"
}
```

### Role Management (`/api/roles.php`)

**List Roles**
```
GET /api/roles.php?action=list&club_id=1
```

**Create Role**
```
POST /api/roles.php?action=create
{
  "club_id": 1,
  "role_name": "Treasurer",
  "role_description": "Manages club finances",
  "permissions": {
    "view_announcements": true,
    "create_announcements": true,
    "view_events": true,
    "view_stats": true,
    "access_chat": true
  }
}
```

**Update Role**
```
POST /api/roles.php?action=update
{
  "role_id": 4,
  "role_name": "Updated Name",
  "permissions": {
    "view_announcements": true,
    "create_announcements": false
  }
}
```

**Delete Role**
```
POST /api/roles.php?action=delete
{
  "role_id": 4
}
```

**Assign Role**
```
POST /api/roles.php?action=assign
{
  "club_id": 1,
  "user_id": 5,
  "role_id": 3
}
```

**Get Role Preview**
```
GET /api/roles.php?action=preview&role_id=3
```

**Set President**
```
POST /api/roles.php?action=set-president
{
  "club_id": 1,
  "user_id": 5
}
```

### Super Owner (`/api/super_owner.php`)

**Get System Stats**
```
GET /api/super_owner.php?action=stats
```

**Get All Clubs**
```
GET /api/super_owner.php?action=clubs
```

**Get All Users**
```
GET /api/super_owner.php?action=users
```

**Get Pending Club Requests**
```
GET /api/super_owner.php?action=pending-requests
```

**Approve Club**
```
POST /api/super_owner.php?action=approve-club
{
  "request_id": 2
}
```

**Reject Club**
```
POST /api/super_owner.php?action=reject-club
{
  "request_id": 2,
  "reason": "Duplicate club already exists"
}
```

**Deactivate User**
```
POST /api/super_owner.php?action=deactivate-user
{
  "user_id": 5
}
```

**Access Club**
```
GET /api/super_owner.php?action=access-club&club_id=1
```

### User Preferences (`/api/user_preferences.php`)

**Get Preferences**
```
GET /api/user_preferences.php?action=get
```

**Update Preferences**
```
POST /api/user_preferences.php?action=update
{
  "theme": "dark",
  "notifications_enabled": true,
  "email_notifications": false
}
```

**Update Profile**
```
POST /api/user_preferences.php?action=update-profile
{
  "first_name": "John",
  "last_name": "Smith",
  "email": "newemail@example.com"
}
```

**Change Password**
```
POST /api/user_preferences.php?action=change-password
{
  "current_password": "oldpass123",
  "new_password": "newpass123"
}
```

## 📊 Permission Keys

All available permissions for role customization:

| Permission Key | Description |
|---|---|
| `view_announcements` | View announcements |
| `create_announcements` | Create new announcements |
| `edit_announcements` | Edit existing announcements |
| `delete_announcements` | Delete announcements |
| `view_events` | View events calendar |
| `create_events` | Create new events |
| `edit_events` | Edit existing events |
| `delete_events` | Delete events |
| `view_members` | View member directory |
| `manage_members` | Approve/manage join requests |
| `remove_members` | Remove members from club |
| `view_attendance` | View attendance data |
| `export_attendance` | Export attendance reports |
| `view_stats` | View club statistics |
| `modify_club_settings` | Edit club settings |
| `create_roles` | Create new roles |
| `assign_roles` | Assign roles to members |
| `manage_roles` | Edit/delete roles |
| `access_chat` | Access chat rooms |

## 🎨 Role Preview Feature

When creating or editing a role, you can preview what the UI will look like for users with that role:

**Navigation Items Shown:**
- Dashboard (always visible)
- Announcements (if `view_announcements`)
- Events (if `view_events`)
- Members (if `view_members`)
- Sign-In (always visible)
- Attendance (if `view_attendance`)
- Chat (if `access_chat`)
- Personal Settings (always visible)
- Club Settings (if `modify_club_settings`)

**Feature Capabilities:**
Lists all actions the role can perform based on permissions

## 🔒 Security Features

- ✅ Password hashing with bcrypt
- ✅ Session management
- ✅ SQL injection prevention (prepared statements)
- ✅ XSS protection (input sanitization)
- ✅ Permission-based access control
- ✅ Role validation before actions
- ✅ President requirement (always one president per club)

## 🌐 Browser Support

- Chrome 90+
- Firefox 88+
- Safari 14+
- Edge 90+

## 📝 License

MIT License - feel free to use for your club management needs!

## 🆘 Support

For issues or questions, please file an issue on GitHub or contact support.

---

## 🚧 Next Steps After Installation

1. **Change Default Passwords**
   - Login as super owner
   - Change password in settings
   - Update test user passwords

2. **Create Your First Club**
   - Login as regular user
   - Request club creation
   - Login as super owner and approve

3. **Customize Roles**
   - Access club as president
   - Create custom roles for your needs
   - Assign roles to members

4. **Invite Members**
   - Share your club's access code
   - Approve join requests
   - Assign appropriate roles

5. **Configure Settings**
   - Set club branding
   - Configure notifications
   - Customize themes
