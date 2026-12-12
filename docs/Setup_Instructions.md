# WeSafe Setup & Execution Instructions

## Prerequisites
- **MySQL Server 8.0+ / 8.4 LTS** running on `127.0.0.1:3306`
- **Node.js 18+** & **npm**

## 1. Initialize MySQL Database & Seed Data
Run the SQL scripts in order from `Rakshika/database/` using MySQL CLI:
```powershell
$mysql = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
Get-Content database\schema.sql -Raw | & $mysql -h 127.0.0.1 -u root -p
Get-Content database\seed_data.sql -Raw | & $mysql -h 127.0.0.1 -u root -p
Get-Content database\views.sql -Raw | & $mysql -h 127.0.0.1 -u root -p
Get-Content database\functions.sql -Raw | & $mysql -h 127.0.0.1 -u root -p
Get-Content database\procedures.sql -Raw | & $mysql -h 127.0.0.1 -u root -p
Get-Content database\triggers.sql -Raw | & $mysql -h 127.0.0.1 -u root -p
Get-Content database\cursors.sql -Raw | & $mysql -h 127.0.0.1 -u root -p
Get-Content database\error_handling.sql -Raw | & $mysql -h 127.0.0.1 -u root -p
Get-Content database\permissions.sql -Raw | & $mysql -h 127.0.0.1 -u root -p
```

## 2. Configure & Start Backend
```powershell
cd Rakshika\server
npm install
npm start
```
Backend runs at `http://localhost:5000` (health check: `http://localhost:5000/api/health`).

## 3. Start Frontend
```powershell
cd Rakshika\client
npm install
npm run dev
```
Frontend runs at `http://localhost:5173`.

## 4. Demo Login Credentials
- **Admin (Command Center + DBMS Lab)**: `admin@wesafe.org` / `AdminSecure2026!`
- **Standard User**: `priya@example.com` / `Password123!`
