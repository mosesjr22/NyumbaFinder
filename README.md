# 🏠 NyumbaFinder Kenya — Full Stack Setup Guide

## What's Included
```
nyumbafinder/
├── index.html          ← Full frontend (single page app)
├── config.php          ← Database config + helpers
├── database.sql        ← Complete database schema + seed data
├── auth/
│   └── auth.php        ← Register, Login, Profile, Password
├── api/
│   ├── locations.php   ← Counties, towns, institutions, areas
│   └── listings.php    ← Browse, create, apply, contact, save
└── uploads/
    └── rooms/          ← Room photos (auto-created)
```

## 3-Step Setup

### Step 1: Database
```bash
mysql -u root -p < database.sql
```
Or open phpMyAdmin → Import → select `database.sql`

### Step 2: Edit config.php
```php
define('DB_HOST', 'localhost');
define('DB_NAME', 'nyumbafinder');
define('DB_USER', 'your_db_username');   // ← change this
define('DB_PASS', 'your_db_password');   // ← change this
define('UPLOAD_URL', '/nyumbafinder/uploads/rooms/');  // ← match your path
```

### Step 3: Upload & Set Permissions
- Copy the entire `nyumbafinder/` folder to `public_html/` (cPanel) or `/var/www/html/`
- Make uploads directory writable:
  ```bash
  chmod 755 uploads/rooms/
  ```

### Step 4: Update API URL in index.html
Find this line near the top of the `<script>` section:
```javascript
const API = 'http://localhost/nyumbafinder';
```
Change to your actual URL:
```javascript
const API = 'https://yourdomain.co.ke/nyumbafinder';
```

## Default Admin Login
- **Email:** admin@nyumbafinder.co.ke
- **Password:** Admin@1234

## PHP Requirements
- PHP 8.0+
- PDO + PDO_MySQL extension
- GD or Imagick (for image uploads)
- `file_uploads = On` in php.ini

## Features Included
✅ User Registration & Login (seeker / owner roles)  
✅ All 47 Counties with towns, institutions, residential areas  
✅ Post listings with photos, amenities, water, electricity details  
✅ Browse & filter by location, room type, price range  
✅ Apply for rooms online (with move-in date, occupants, message)  
✅ Track application status (pending/approved/rejected/withdrawn)  
✅ Owner dashboard: manage listings, view contacts, approve applications  
✅ Contact owner via message, WhatsApp deep-link, or phone  
✅ Save/bookmark listings  
✅ Dark/light theme toggle  
✅ Mobile responsive with bottom navigation  
✅ Profile management & password change  
✅ Listing view counter  
✅ Pagination on all listing pages  
