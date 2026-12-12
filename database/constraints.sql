-- ============================================================================
-- WeSafe: Database Constraints Verification & Demonstration Script
-- Demonstrates PK, FK, Candidate/Alternate Keys, Composite Keys,
-- UNIQUE, NOT NULL, CHECK, DEFAULT, and Referential Integrity in MySQL 8.0+
-- ============================================================================

USE wesafe_db;

-- 1. Inspect all PRIMARY KEY, UNIQUE (Candidate/Alternate), and FOREIGN KEY constraints
SELECT
    tc.TABLE_NAME,
    tc.CONSTRAINT_NAME,
    tc.CONSTRAINT_TYPE,
    GROUP_CONCAT(kcu.COLUMN_NAME ORDER BY kcu.ORDINAL_POSITION SEPARATOR ', ') AS COLUMNS_INVOLVED,
    MAX(kcu.REFERENCED_TABLE_NAME) AS REFERENCED_TABLE,
    MAX(kcu.REFERENCED_COLUMN_NAME) AS REFERENCED_COLUMN
FROM information_schema.TABLE_CONSTRAINTS tc
LEFT JOIN information_schema.KEY_COLUMN_USAGE kcu
    ON tc.CONSTRAINT_SCHEMA = kcu.CONSTRAINT_SCHEMA
   AND tc.TABLE_NAME = kcu.TABLE_NAME
   AND tc.CONSTRAINT_NAME = kcu.CONSTRAINT_NAME
WHERE tc.CONSTRAINT_SCHEMA = 'wesafe_db'
GROUP BY tc.TABLE_NAME, tc.CONSTRAINT_NAME, tc.CONSTRAINT_TYPE
ORDER BY tc.TABLE_NAME, tc.CONSTRAINT_TYPE;

-- 2. Inspect all CHECK constraints
SELECT
    cc.CONSTRAINT_NAME,
    tc.TABLE_NAME,
    cc.CHECK_CLAUSE
FROM information_schema.CHECK_CONSTRAINTS cc
JOIN information_schema.TABLE_CONSTRAINTS tc
    ON cc.CONSTRAINT_SCHEMA = tc.CONSTRAINT_SCHEMA
   AND cc.CONSTRAINT_NAME = tc.CONSTRAINT_NAME
WHERE cc.CONSTRAINT_SCHEMA = 'wesafe_db'
ORDER BY tc.TABLE_NAME;

-- 3. Inspect Referential Integrity Cascade Rules (ON DELETE / ON UPDATE)
SELECT
    rc.CONSTRAINT_NAME,
    rc.TABLE_NAME,
    rc.REFERENCED_TABLE_NAME,
    rc.UPDATE_RULE,
    rc.DELETE_RULE
FROM information_schema.REFERENTIAL_CONSTRAINTS rc
WHERE rc.CONSTRAINT_SCHEMA = 'wesafe_db'
ORDER BY rc.TABLE_NAME;
