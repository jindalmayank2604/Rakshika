# 🛡️ WESAFE — Women's Safety & Community Security Platform

> **Protect. Prevent. Empower.**  
> *Smart safety for every journey.*

**WeSafe** (Rakshika) is a full-stack, MySQL-backed women's safety and community security platform. It combines proactive community hazard reporting, interactive safety mapping, safe corridor routing, a 3-second hold SOS emergency trigger with mock SMS dispatch, Gemini AI safety assistance, and an administrative Safety Command Center.

---

## 🌟 Key Features

### 1. 🚨 Press-and-Hold 3-Second SOS Panic Trigger
- Radial countdown interaction prevents accidental emergency activations.
- Executes an ACID MySQL transaction (`POST /api/sos`) that records the `sos_alerts` entry, logs live GPS coordinates in `alert_locations`, and dispatches mock SMS `notifications` to the user's designated emergency circle.

### 2. 🗺️ Interactive Community Safety Map
- Real-time visualization of crowdsourced hazards, poorly lit pathways, harassment hotspots, and verified 24/7 Safe Havens (`safety_locations`).
- Category filtering (**Poor Lighting**, **Harassment**, **Suspicious Activity**, **Broken CCTV**, **Isolated Area**, **Unsafe Transit Stop**, **Stalking**, **Unsafe Area**, **Other**).
- Dynamic location safety scores (`calculate_safety_score`) and user safety ratings (`safety_ratings`).

### 3. 🧭 Safer Route Recommendations
- Evaluates **Safety Routes** (`safety_routes` & `route_segments`) with lighting index, CCTV coverage percentage, and police booth counts.
- Dynamic Safety Score (0–100) computed from active community hazard density and proximity.

### 4. 🤖 WeSafe AI Safety Assistant (Google Gemini)
- 24/7 situational safety guidance, late-night transit preparation, and automatic incident text classification (`POST /api/ai/classify`).
- Includes a built-in rule-based fallback engine when `GEMINI_API_KEY` is not configured.

### 5. 📝 5-Step Incident Reporting Wizard
- Guided reporting with severity assessment, interactive map coordinate picker, media attachment support, and 1 km proximity consensus priority boosting.
- Automatically audited via MySQL `AFTER INSERT` and `AFTER UPDATE` triggers into `audit_logs`.

### 6. 📊 Administrative Safety Command Center (`/admin`)
- Live MySQL telemetry: Total Reports, Pending/Unresolved, Verified Hazards, Resolved count, Resolution Rate, Registered Users, Active SOS Alerts, Community Posts, and Average Location Rating.
- Monthly incident vs. resolution bar chart and category distribution pie chart.
- Live **Emergency SOS Monitoring** (Acknowledge / Resolve), **Safety Location Monitoring**, **User Activity**, and **Report Review & Verification Queue**.

### 7. 📱 Progressive Web App (PWA) & Custom Design System
- Custom Light Mode (**Parchment**, **Dust Grey**, **Linen**, **Powder Petal**, **Almond Silk**) and Dark Mode (**Silver**, **Bone**, **Almond Silk**, **Smoky Rose**, **Wine Plum**).
- Responsive across mobile, tablet, and desktop with offline PWA support.

---

## 🛠️ Technology Stack

- **Frontend:** React 18, Vite, Tailwind CSS, React Router 6, Lucide Icons, Leaflet / React-Leaflet, MapLibre GL, Recharts.
- **Backend:** Node.js (ESM), Express.js, `mysql2/promise`, JWT (`jsonwebtoken`), `bcryptjs`, `cookie-parser`, CORS, Multer, Cloudinary, Google Gemini AI (`@google/generative-ai`).
- **Database:** MySQL 8.0+ / 8.4 LTS (`InnoDB`, `utf8mb4_unicode_ci`) with 20 normalized tables, 24 foreign keys, 7 views, 53 indexes, 10 stored procedures, 3 stored functions, and 6 triggers.

---

## 📁 Project Structure

```text
Rakshika/
├── client/                 # React 18 + Vite frontend application
│   └── src/
│       ├── components/     # UI, maps, SOS, reports, AI assistant, layout
│       ├── context/        # AuthContext, SafetyContext, NotificationContext, ThemeContext
│       ├── pages/          # Dashboard, Map, Report, Contacts, Admin, Profile, etc.
│       └── services/       # REST API client (api.js) & safe routing
├── server/                 # Node.js + Express REST API backend
│   ├── src/
│   │   ├── config/         # MySQL connection pool & transaction helper (db.js)
│   │   ├── controllers/    # Auth, Reports, Contacts, SOS, Safety, Community, Admin, AI
│   │   ├── middleware/     # JWT auth, RBAC role guards, error handler
│   │   └── routes/         # Express API routes
│   ├── database/           # Legacy PostgreSQL backup files (for rollback reference)
│   └── scripts/            # Integration & admin seed scripts
├── database/               # Complete MySQL 8.0+ / 8.4 LTS SQL scripts
│   ├── schema.sql          # 20-table normalized InnoDB schema
│   ├── seed_data.sql       # 521 fictional records (Rajpura, Chandigarh, Patiala, Mohali)
│   ├── views.sql           # 7 analytical & security views
│   ├── procedures.sql      # Stored procedures (IN, OUT, INOUT, control flow)
│   ├── functions.sql       # Stored functions (safety score & risk level)
│   ├── triggers.sql        # Audit & notification triggers
│   ├── cursors.sql         # Cursor-based incident severity summary
│   ├── error_handling.sql  # SIGNAL / RESIGNAL / SQLEXCEPTION handlers
│   ├── transactions.sql    # ACID, SAVEPOINT & isolation level demonstrations
│   ├── permissions.sql     # Least-privilege roles & MySQL users (GRANT / REVOKE)
│   └── ...                 # DDL, DML, DQL, Joins, Subqueries, Set Ops, Normalization, Indexes
└── docs/                   # Architecture, ER Diagram, Normalization & DBMS documentation
```

---

## 🚀 Getting Started

### Prerequisites
- **Node.js 18+** & **npm**
- **MySQL Server 8.0+** (or **8.4 LTS**) running on `127.0.0.1:3306`

### 1. Initialize the MySQL Database
Run the core scripts in `database/` using MySQL CLI or MySQL Workbench:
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

### 2. Configure & Start Backend Server
Ensure `server/.env` is configured (see `server/.env.example`), using the least-privilege `wesafe_app` account:
```bash
cd server
npm install
npm start
```
Backend runs at **`http://localhost:5000`** (Health check: `http://localhost:5000/api/health`).

### 3. Start Frontend Web Application
```bash
cd client
npm install
npm run dev
```
Create `client/.env` from `client/.env.example`. For local development, set
`VITE_API_BASE_URL` to the backend API URL. Frontend runs at
**`http://localhost:5173/Rakshika/`**.

---

## 🔑 Demo Credentials

| Role | Email | Password | Description |
| :--- | :--- | :--- | :--- |
| **Admin** | `admin@wesafe.org` | `AdminSecure2026!` | Full Safety Command Center, SOS monitoring & moderation |
| **User** | `priya@example.com` | `Password123!` | Standard commuter account with contacts, reports & SOS |

---

## 🎨 Color Palette Reference

- **Light Mode:** Parchment (`#edede9`), Dust Grey (`#d6ccc2`), Linen (`#f5ebe0`), Powder Petal (`#e3d5ca`), Almond Silk (`#d5bdaf`)
- **Dark Mode:** Silver (`#cebebe`), Bone (`#ece2d0`), Almond Silk (`#d5b9b2`), Smoky Rose (`#a26769`), Wine Plum (`#6d2e46`)

---

## 🔒 Safety & Responsible AI Disclaimer
WeSafe is a proactive safety empowerment platform and academic/community prototype. SOS notifications in demo mode use mock delivery records (`delivery_channel = 'mock_sms'`). In life-threatening emergencies, immediately contact official emergency services (**112** National Emergency / **1091** Women Helpline).
