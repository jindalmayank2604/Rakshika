# Transactions and ACID Properties in WeSafe

See `database/transactions.sql` and `server/src/config/db.js` (`withTransaction`).

## 1. ACID Properties in Action
- **Atomicity**: `triggerSosAlert` (`POST /api/sos`) inserts into `sos_alerts`, `alert_locations`, and `notifications` inside `START TRANSACTION ... COMMIT`. If any step fails, `ROLLBACK` undoes all changes.
- **Consistency**: `CHECK`, `UNIQUE`, `NOT NULL`, and `FOREIGN KEY` constraints remain valid before and after every transaction.
- **Isolation**: InnoDB defaults to `REPEATABLE READ` (MVCC + gap/next-key locks). `database/transactions.sql` demonstrates switching `READ UNCOMMITTED`, `READ COMMITTED`, `REPEATABLE READ`, and `SERIALIZABLE`.
- **Durability**: Committed transactions are persisted to InnoDB redo logs and tablespace files.

## 2. Savepoints
`database/transactions.sql` demonstrates `SAVEPOINT after_location_saved` and `ROLLBACK TO SAVEPOINT after_location_saved` for partial rollback within an active transaction.
