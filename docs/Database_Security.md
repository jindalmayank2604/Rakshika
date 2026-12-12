# Database Security & DCL (GRANT / REVOKE)

See `database/permissions.sql`.

## Least-Privilege Roles & Accounts
| MySQL User | Role | Privileges on `wesafe_db` |
|---|---|---|
| `wesafe_admin@localhost` | `wesafe_admin_role` | `ALL PRIVILEGES` on `wesafe_db.*` |
| `wesafe_app@localhost` | `wesafe_app_role` | `SELECT, INSERT, UPDATE, DELETE, EXECUTE` (used by Node.js backend `.env`) |
| `wesafe_analyst@localhost` | `wesafe_analyst_role` | `SELECT` only on reporting views & lookup tables |
| `wesafe_maint@localhost` | `wesafe_maint_role` | `SELECT, INDEX, ALTER, SHOW VIEW, LOCK TABLES` |

- `root` credentials are **never** stored in `.env` or used by the Express server.
- All application SQL queries use parameterized `?` placeholders via `mysql2` to prevent SQL injection.
- Passwords are hashed using `bcryptjs` (cost factor 10) and never returned in API responses.
