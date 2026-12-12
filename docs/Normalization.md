# Normalization (1NF, 2NF, 3NF, BCNF) in WeSafe

See `database/normalization_examples.sql` for the executable SQL demonstration.

## Sample Relation 1: User-Contact-Report (`UserReport`)
- **Unnormalized (UNF)**: `UserReport(user_id, user_name, home_city, contact_phones_csv, report_id, category_id, category_name, default_severity, report_title)`
- **1NF**: Split repeating `contact_phones_csv` into atomic rows (`emergency_contacts`); composite PK `(user_id, report_id)` with atomic attributes.
- **2NF**: Remove partial dependency `user_id -> user_name, home_city` into `users` / `user_profiles`, leaving `report_id -> user_id, category_id, category_name, default_severity, report_title`.
- **3NF**: Remove transitive dependency `report_id -> category_id -> category_name, default_severity` by extracting `incident_categories(id, category_name, default_severity)`. Every non-prime attribute depends **only** on the key, the whole key, and nothing but the key.

## Sample Relation 2: Location-Zone-Moderator (`ZoneMod`) -> BCNF
- **Relation**: `ZoneMod(location_id, area_zone, moderator_id)`
- **FDs**: `(location_id, area_zone) -> moderator_id` and `moderator_id -> area_zone` (a non-superkey determinant!).
- **BCNF Decomposition**:
  - `ModZone(moderator_id PK, area_zone)`
  - `LocMod(location_id, moderator_id, PK(location_id, moderator_id))`
  - Every non-trivial FD now has a superkey on its left-hand side.

## Sample Relation 3: Safety Routes & Segments
- **Unnormalized**: `Route(route_id, title, segments_list_csv)`
- **3NF/BCNF**: `safety_routes(id PK, title, ...)` and `route_segments(id PK, route_id FK, segment_order, ...)` with `UNIQUE(route_id, segment_order)`.
