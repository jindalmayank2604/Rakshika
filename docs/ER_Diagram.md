# WeSafe Entity-Relationship (ER) Diagram & Model

## 1. ER Diagram (Mermaid)
```mermaid
erDiagram
    USERS ||--|| USER_PROFILES : "has (1:1)"
    USERS ||--o| ADMINS : "specializes (1:0..1)"
    USERS ||--o{ USER_ROLES : "assigned"
    ROLES ||--o{ USER_ROLES : "grants"
    USERS ||--o{ EMERGENCY_CONTACTS : "maintains (1:N)"
    USERS ||--o{ INCIDENT_REPORTS : "submits (1:N)"
    INCIDENT_CATEGORIES ||--o{ INCIDENT_REPORTS : "classifies (1:N)"
    SAFETY_LOCATIONS ||--o{ INCIDENT_REPORTS : "hosts (1:N)"
    INCIDENT_REPORTS ||--o{ INCIDENT_ATTACHMENTS : "has (1:N)"
    INCIDENT_REPORTS ||--o{ AUDIT_LOGS : "audited_by (1:N)"
    USERS ||--o{ SAFETY_RATINGS : "rates (M:N)"
    SAFETY_LOCATIONS ||--o{ SAFETY_RATINGS : "rated_in (M:N)"
    USERS ||--o{ SOS_ALERTS : "triggers (1:N)"
    SOS_ALERTS ||--o{ ALERT_LOCATIONS : "tracks (1:N)"
    SAFETY_ROUTES ||--o{ ROUTE_SEGMENTS : "contains (1:N)"
    USERS ||--o{ COMMUNITY_POSTS : "authors (1:N)"
    COMMUNITY_POSTS ||--o{ POST_COMMENTS : "receives (1:N)"
    USERS ||--o{ NOTIFICATIONS : "receives (1:N)"
```

## 2. ER-to-Relational Conversion Rules Applied
1. **Strong Entities** (`users`, `roles`, `incident_categories`, `safety_locations`, `safety_routes`, `safety_tips`) -> Direct tables with single-column `AUTO_INCREMENT` PKs.
2. **1:1 Relationships** (`users` <-> `user_profiles`, `users` <-> `admins`) -> PK of child (`user_id` / `admin_id`) is also the FK to `users(id)`.
3. **1:N Relationships** (`users` -> `emergency_contacts`, `incident_reports` -> `incident_attachments`, `sos_alerts` -> `alert_locations`) -> FK placed on the `N` side.
4. **M:N Relationships** (`users` <-> `roles` via `user_roles`; `users` <-> `safety_locations` via `safety_ratings`) -> Junction tables with composite PK `(user_id, role_id)` or surrogate PK + `UNIQUE(location_id, user_id)`.
5. **Participation Constraints**: Total participation on `emergency_contacts.user_id`, `user_profiles.user_id`, `alert_locations.alert_id` (`NOT NULL` FKs); partial participation on `incident_reports.location_id` (`NULL` allowed).
