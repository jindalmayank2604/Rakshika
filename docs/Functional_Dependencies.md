# Functional Dependencies (FDs) in WeSafe

## 1. Key Relations & Functional Dependencies
1. **`users(id, name, email, phone, password_hash, role, is_active)`**
   - `id -> name, email, phone, password_hash, role, is_active`
   - `email -> id, name, phone, password_hash, role` (Candidate Key)
   - `phone -> id, name, email, role` (Candidate Key)
   - **Prime attributes**: `{id, email, phone}`
   - **Non-prime attributes**: `{name, password_hash, role, is_active}`

2. **`incident_reports(id, user_id, category_id, location_id, title, description, latitude, longitude, address, city, severity, status)`**
   - `id -> user_id, category_id, location_id, title, description, latitude, longitude, address, city, severity, status`
   - `(category_id -> category_name, default_severity)` was extracted into `incident_categories` to eliminate the transitive dependency `id -> category_id -> category_name`.

3. **`safety_ratings(id, location_id, user_id, rating_score, lighting_score, crowd_safety_score, review_comment)`**
   - `id -> location_id, user_id, rating_score, lighting_score, crowd_safety_score, review_comment`
   - `(location_id, user_id) -> id, rating_score, lighting_score, crowd_safety_score, review_comment` (Composite Candidate Key)

## 2. Live Verification
See `database/functional_dependencies.sql` for SQL queries verifying 0 FD violations across all live rows.
