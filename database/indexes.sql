-- ============================================================================
-- WeSafe: Indexing, EXPLAIN, EXPLAIN ANALYZE & HASH Index Demonstration
-- Demonstrates: Primary (Clustered), Secondary B-Tree, Composite Index,
-- SHOW INDEX, CREATE INDEX, DROP INDEX, EXPLAIN, and MEMORY-engine HASH index.
-- ============================================================================

USE wesafe_db;

-- 1. Inspect existing indexes on incident_reports
SHOW INDEX FROM incident_reports;

-- 2. EXPLAIN query using composite / secondary index
EXPLAIN
SELECT id, title, city, severity, status, created_at
FROM incident_reports
WHERE status = 'Unresolved' AND city = 'Rajpura'
ORDER BY created_at DESC;

-- 3. EXPLAIN ANALYZE (actual execution timing in MySQL 8.0.18+)
EXPLAIN ANALYZE
SELECT ir.id, ir.title, ic.category_name, ir.severity
FROM incident_reports ir
JOIN incident_categories ic ON ir.category_id = ic.id
WHERE ir.category_id = 1 AND ir.status = 'Unresolved';

-- 4. Demonstrate CREATE INDEX, EXPLAIN before/after, and DROP INDEX
CREATE INDEX idx_demo_city_status ON incident_reports(city, status);

EXPLAIN
SELECT id, title, severity
FROM incident_reports
WHERE city = 'Chandigarh' AND status = 'Verified';

DROP INDEX idx_demo_city_status ON incident_reports;

-- 5. Demonstrate explicit HASH index using the MEMORY storage engine
-- (Note: InnoDB uses B+Tree indexes and internal Adaptive Hash Index automatically;
--  explicit USING HASH is supported by MEMORY tables.)
CREATE TEMPORARY TABLE tmp_sos_hash_lookup (
    alert_id INT NOT NULL,
    user_id INT NOT NULL,
    alert_status VARCHAR(20) NOT NULL,
    INDEX idx_hash_alert USING HASH (alert_id)
) ENGINE=MEMORY;

INSERT INTO tmp_sos_hash_lookup
SELECT id, user_id, alert_status FROM sos_alerts;

EXPLAIN SELECT * FROM tmp_sos_hash_lookup WHERE alert_id = 5;
SHOW INDEX FROM tmp_sos_hash_lookup;
DROP TEMPORARY TABLE IF EXISTS tmp_sos_hash_lookup;
