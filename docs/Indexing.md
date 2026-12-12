# Indexing & InnoDB File Structures in WeSafe

See `database/indexes.sql` and `database/file_structures.sql`.

## 1. InnoDB Storage & Record Formats
- **Pages**: InnoDB stores rows in **16 KB pages** (`innodb_page_size = 16384`).
- **Row Format**: `DYNAMIC` (fixed-length `INT`, `DECIMAL`, `TIMESTAMP` inline; long `TEXT`/`VARCHAR` overflow pointers off-page).
- **Clustered Primary Index**: Every InnoDB table stores its actual row data inside the leaf pages of its `PRIMARY KEY` B+Tree.

## 2. Secondary B-Tree Indexes in `wesafe_db`
- `idx_incident_user` (`incident_reports.user_id`)
- `idx_incident_category` (`incident_reports.category_id`)
- `idx_incident_location_id` (`incident_reports.location_id`)
- `idx_incident_coords` (`incident_reports(latitude, longitude)`)
- `idx_incident_status` (`incident_reports.status`)
- `idx_incident_date` (`incident_reports.created_at`)
- `idx_incident_city` (`incident_reports.city`)
- `idx_sos_user_status` (`sos_alerts(user_id, alert_status)`)

## 3. Hashing vs. B-Tree
- Ordinary InnoDB indexes are **B+Tree** indexes (supporting range queries `>=`, `BETWEEN`, and `ORDER BY`).
- InnoDB uses an internal **Adaptive Hash Index (AHI)** automatically for hot equality lookups.
- Explicit `USING HASH` indexes are supported by the `MEMORY` storage engine (demonstrated in `database/indexes.sql` via `tmp_sos_hash_lookup`).
