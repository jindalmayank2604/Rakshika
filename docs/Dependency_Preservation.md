# Dependency Preservation

## Definition
A decomposition $D = \{R_1, R_2, \dots, R_k\}$ preserves dependencies $F$ if $(F_1 \cup F_2 \cup \dots \cup F_k)^+ = F^+$, meaning every Functional Dependency can be enforced on a single decomposed table without requiring expensive cross-table joins on every insert/update.

## WeSafe Example
- Original FDs on `UserReport`:
  - $f_1$: `user_id -> user_name, home_city` (enforced locally in `users` & `user_profiles`)
  - $f_2$: `category_id -> category_name, default_severity` (enforced locally in `incident_categories` via `PRIMARY KEY (id)` and `UNIQUE (category_name)`)
  - $f_3$: `report_id -> user_id, category_id, title` (enforced locally in `incident_reports` via `PRIMARY KEY (id)`)
- Every FD is directly enforced by single-table `PRIMARY KEY` / `UNIQUE` constraints -> **100% Dependency Preserving**.
