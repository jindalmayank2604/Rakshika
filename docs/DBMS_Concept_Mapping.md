# Complete University DBMS Syllabus Concept Mapping

| # | Syllabus Topic | SQL / App Implementation | File / Location |
|---|---|---|---|
| 1-3 | DBMS vs File System, Architecture, Users/Schema/Instance/Metadata | 3-schema mapping & `information_schema` | `docs/Project_Architecture.md`, `database/constraints.sql` |
| 4-8 | Keys, Entities, ER Model & ER-to-Relational | 20-table normalized ER model | `docs/ER_Diagram.md`, `database/schema.sql` |
| 9-12 | Relational Algebra ($\sigma, \pi, \cup, -, \times, \rho, \cap, \bowtie$) | Equivalent MySQL 8.0+ queries | `database/relational_algebra.sql`, `docs/Relational_Algebra.md` |
| 13 | DDL (`CREATE`, `ALTER`, `DROP`) | Isolated `wesafe_ddl_demo` script | `database/ddl_examples.sql` |
| 14-15 | DML & DQL (`INSERT`, `UPDATE`, `DELETE`, `SELECT`, `WHERE`, `ORDER BY`, `DISTINCT`, `LIMIT`) | Live CRUD + SQL demos | `database/dml_examples.sql`, `database/dql_examples.sql` |
| 16-18 | Aggregate Functions, `GROUP BY`, `HAVING` | 9 analytical queries + Admin charts | `database/aggregate_queries.sql`, `adminController.js` |
| 19-22 | Joins (`INNER`, `LEFT`, `RIGHT`, `FULL OUTER` emulation) | Separate queries per join type | `database/joins.sql` |
| 23 | Nested & Correlated Subqueries (`IN`, `EXISTS`, `NOT EXISTS`, `ANY`, `ALL`) | 8 subquery demonstrations | `database/subqueries.sql` |
| 24-26 | Set Operations (`UNION`, `UNION ALL`, `INTERSECT`, `EXCEPT` / `MINUS`) | Native MySQL 8.0.31+ set ops | `database/set_operations.sql` |
| 27-28 | Views & Updatable View Operations | 7 views + `UPDATE` + `DROP VIEW` | `database/views.sql` |
| 29 | DCL (`GRANT`, `REVOKE`, Roles) | 4 roles & 4 MySQL accounts | `database/permissions.sql` |
| 30-37 | FDs, Decomposition, Lossless Join, Dependency Preservation, 1NF–BCNF | Isolated normalization demo + proofs | `database/normalization_examples.sql`, `docs/Normalization.md` |
| 38-39 | File Structures & Record Formats | InnoDB 16KB pages & `DYNAMIC` rows | `database/file_structures.sql` |
| 40-45 | Indexing (Primary/Clustered, Secondary, B-Tree, Hashing, `EXPLAIN`) | B-Tree indexes + `MEMORY` HASH demo | `database/indexes.sql`, `docs/Indexing.md` |
| 46-56 | MySQL Stored Programs (Blocks, Variables, Scope, Control Flow, Cursors, Error Handling, Procedures, Functions, Triggers) | All stored programs live in `wesafe_db` | `database/procedures.sql`, `functions.sql`, `triggers.sql`, `cursors.sql`, `error_handling.sql` |
| 57-58 | Transactions, `SAVEPOINT`, Isolation Levels & ACID | Transactional SOS & report flows | `database/transactions.sql`, `sosController.js` |
