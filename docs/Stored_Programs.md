# MySQL Stored Programs in WeSafe

## 1. Stored Procedures (`database/procedures.sql`)
- `register_user(IN, OUT)`: Transactional user + profile + role creation.
- `add_emergency_contact(IN, OUT)`: Demotes previous primary contact if `is_primary = TRUE` and inserts contact.
- `create_incident_report(IN, INOUT, OUT)`: Resolves category, checks 1km proximity consensus, upgrades `p_severity` (`INOUT`), inserts report.
- `create_sos_alert(IN, OUT)`: Atomically inserts `sos_alerts`, `alert_locations`, and mock SMS `notifications`.
- `get_user_incident_history(IN)` / `get_unsafe_locations(IN)` / `get_monthly_incident_statistics()`.
- `demonstrate_control_flow(IN)`: Demonstrates `DECLARE`, `SET`, `IF/ELSEIF/ELSE`, `CASE`, `WHILE`, `REPEAT`, and `LOOP`/`LEAVE`.

## 2. Stored Functions (`database/functions.sql`)
- `calculate_safety_score(p_location_id)` (`READS SQL DATA`): Computes 20–100 dynamic safety score from `base_safety_score` minus unresolved severity penalties.
- `get_user_incident_count(p_user_id)` (`READS SQL DATA`): Counts reports by user.
- `get_location_risk_level(p_safety_score)` (`DETERMINISTIC`): Pure classifier returning `'Low Risk'`, `'Moderate Risk'`, `'High Risk'`, or `'Critical Risk'`.

## 3. Triggers (`database/triggers.sql`)
- `trg_incident_before_insert`: Trims title, sets default address/city.
- `trg_incident_after_insert`: Auto-logs `CREATED` entry in `audit_logs`.
- `trg_incident_before_update`: Guards title length using `SIGNAL SQLSTATE '45000'`.
- `trg_incident_after_update`: Records status transitions in `audit_logs`.
- `trg_incident_before_delete`: Prevents deleting active unresolved Critical non-demo incidents.
- `trg_sos_after_insert`: Auto-creates an in-app SOS confirmation notification.

## 4. Cursors & Error Handling (`database/cursors.sql`, `database/error_handling.sql`)
- `summarize_incidents_by_severity_cursor`: Uses `DECLARE CURSOR`, `DECLARE CONTINUE HANDLER FOR NOT FOUND`, `OPEN`, `FETCH`, `CLOSE`.
- `safe_submit_rating_with_error_handling`: Uses `DECLARE EXIT HANDLER FOR SQLEXCEPTION`, `ROLLBACK`, `SIGNAL`, `RESIGNAL`.
