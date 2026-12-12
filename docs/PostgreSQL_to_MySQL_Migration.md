# PostgreSQL to MySQL Migration Report

## 1. Pre-Migration Inspection & Backup
- **Original Source**: `server/database/postgres_schema.sql`, `server/database/postgres_seed.sql`, `server/src/config/db.js` (`pg` Pool).
- **Local Environment Check**: No live PostgreSQL server was running on port 5432; the existing PostgreSQL schema and seed files are preserved intact in `server/database/` for rollback reference.
- **Target Database**: **MySQL 8.0.46 (InnoDB, utf8mb4_unicode_ci)**, 100% compatible with MySQL 8.4 LTS syntax.

## 2. Data Type & Syntax Conversion Mapping
| PostgreSQL Construct | MySQL 8.0+ / 8.4 Equivalent | Notes |
|---|---|---|
| `SERIAL` / `BIGSERIAL` | `INT AUTO_INCREMENT` | Clustered primary key in InnoDB |
| `JSONB` (`safe_routes.waypoints`) | `JSON` (`safety_routes.waypoints`) | Native JSON validation & functions |
| `DOUBLE PRECISION` | `DECIMAL(10, 7)` | Exact fixed-point GPS coordinates |
| `TIMESTAMP WITH TIME ZONE` | `TIMESTAMP DEFAULT CURRENT_TIMESTAMP` | Session timezone `+05:30` (IST) |
| `ILIKE '%term%'` | `LOWER(col) LIKE LOWER(?)` | Case-insensitive `utf8mb4_unicode_ci` |
| `ANY($1::int[])` | `WHERE id IN (?)` | Parameterized via `mysql2` |
| `RETURNING *` | `INSERT` + `LAST_INSERT_ID()` / `SELECT` | Wrapped in `withTransaction()` |
| `NOW() - INTERVAL '14 days'` | `DATE_SUB(NOW(), INTERVAL 14 DAY)` | Standard MySQL date arithmetic |
| `ON CONFLICT DO NOTHING` | `INSERT IGNORE` / `ON DUPLICATE KEY UPDATE` | Repeatable idempotent seeding |

## 3. Backend Driver Migration
- Removed `pg` from `server/package.json` and replaced `pg.Pool` with `mysql2/promise` connection pool in `server/src/config/db.js`.
- Converted all `$1, $2` placeholders to `?` parameterized queries across `authController.js`, `contactController.js`, `reportController.js`, `adminController.js`, `seedAdmin.js`, and `testTwoClients.js`.
- Verified end-to-end API -> MySQL persistence via `node scripts/testTwoClients.js` (exit code 0).
