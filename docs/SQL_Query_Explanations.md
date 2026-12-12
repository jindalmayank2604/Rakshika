# SQL Query Explanations (Viva Quick Reference)

1. **FULL OUTER JOIN in MySQL**: MySQL lacks a `FULL OUTER JOIN` keyword. `database/joins.sql` combines `LEFT JOIN` with `UNION ALL` and a `RIGHT JOIN ... WHERE left.id IS NULL` so matched rows are not duplicated.
2. **HAVING vs. WHERE**: `WHERE` filters rows *before* grouping (e.g., `WHERE status <> 'Resolved'`), whereas `HAVING` filters groups *after* aggregation (e.g., `HAVING COUNT(ir.id) > 5`).
3. **INTERSECT & EXCEPT**: Supported natively in MySQL 8.0.31+ (and 8.4 LTS). `EXCEPT` is equivalent to `MINUS` in Oracle.
4. **Updatable Views**: `active_users_view` maps 1:1 to `users` without `GROUP BY`, `DISTINCT`, or aggregates, so `UPDATE active_users_view ...` succeeds; `unsafe_locations_view` uses `GROUP BY` and aggregates, so it is read-only.
5. **DETERMINISTIC vs. READS SQL DATA**: `get_location_risk_level(score)` depends only on its input integer -> `DETERMINISTIC`. `calculate_safety_score(location_id)` queries `incident_reports` -> `READS SQL DATA` (non-deterministic).
