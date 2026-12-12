# WeSafe — Project & DBMS Architecture

## 1. System Overview
**WeSafe (Rakshika)** is a women's safety and community security platform powered by a **React 18 + Vite** frontend, **Node.js + Express.js** REST API backend, and **MySQL 8.0+ / 8.4 LTS (InnoDB)** as the sole active relational database.

## 2. Three-Schema DBMS Architecture (ANSI-SPARC)
| Level | Description | WeSafe Implementation |
|---|---|---|
| **External Level (View)** | Tailored user/role views hiding sensitive columns | `active_users_view`, `recent_incidents_view`, `sos_alerts_view`, `unsafe_locations_view`, `user_activity_view`, `monthly_incident_statistics_view`, `unresolved_incidents_view` |
| **Conceptual / Logical Level** | Normalized 3NF/BCNF tables, PKs, FKs, CHECKs | 20 InnoDB tables in `wesafe_db` (`database/schema.sql`) |
| **Internal / Physical Level** | InnoDB clustered B+Tree indexes, 16 KB pages, `DYNAMIC` row format | Verified in `database/file_structures.sql` and `database/indexes.sql` |

## 3. Database vs. File-System Approach
Before DBMS integration, applications often rely on flat files or `localStorage` arrays (`client/src/data/mockData.js`), which suffer from:
- **Data Redundancy & Inconsistency** (duplicate contact/notification copies across clients).
- **No Concurrent Transaction Control** (race conditions when two users update the same report).
- **Weak Security** (no role-based `GRANT`/`REVOKE` or constraint enforcement).

WeSafe resolves all of these by using **MySQL InnoDB** with ACID transactions, foreign-key referential integrity, triggers, and least-privilege roles (`wesafe_app`, `wesafe_admin`, `wesafe_analyst`, `wesafe_maint`).

## 4. Database Users, Schema, Instance & Metadata
- **Database Users**: `wesafe_app` (application CRUD + `EXECUTE`), `wesafe_admin` (full control), `wesafe_analyst` (read-only views), `wesafe_maint` (index/maintenance).
- **Schema**: The logical blueprint defined in `database/schema.sql`.
- **Instance**: The live snapshot of rows at a given time (32 users, 45 incident reports, 22 SOS alerts, etc.).
- **Metadata (Data Dictionary)**: Stored in MySQL `information_schema` (`TABLES`, `COLUMNS`, `TABLE_CONSTRAINTS`, `REFERENTIAL_CONSTRAINTS`).
