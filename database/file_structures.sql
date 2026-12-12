-- ============================================================================
-- WeSafe: File Structures, Record Formats & InnoDB Storage Inspection
-- Connects DBMS storage theory (fixed vs variable-length records, pages,
-- clustered B+Tree storage) to actual MySQL 8.0+ InnoDB metadata.
-- ============================================================================

USE wesafe_db;

-- 1. Inspect InnoDB page size (default 16 KB = 16384 bytes)
SHOW VARIABLES LIKE 'innodb_page_size';

-- 2. Inspect row format (DYNAMIC), avg row length, data_length, and index_length per table
SELECT
    TABLE_NAME,
    ENGINE,
    ROW_FORMAT,
    TABLE_ROWS,
    AVG_ROW_LENGTH,
    DATA_LENGTH AS data_bytes,
    INDEX_LENGTH AS index_bytes
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'wesafe_db'
ORDER BY DATA_LENGTH DESC;

-- 3. Fixed-length vs Variable-length column demonstration via InnoDB metadata
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    CASE
        WHEN DATA_TYPE IN ('int','tinyint','smallint','decimal','timestamp','date') THEN 'Fixed-Length'
        WHEN DATA_TYPE IN ('varchar','text','json') THEN 'Variable-Length'
        ELSE 'Enum/Other'
    END AS record_field_format
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'wesafe_db'
  AND TABLE_NAME IN ('users', 'incident_reports', 'safety_locations')
ORDER BY TABLE_NAME, ORDINAL_POSITION;
