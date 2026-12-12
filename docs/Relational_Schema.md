# WeSafe Relational Schema & Model Basics

## 1. Relational Model Terminology
- **Relation**: A 2D table in `wesafe_db` (e.g., `incident_reports`).
- **Tuple**: A single row representing one incident, user, or SOS alert.
- **Attribute & Domain**: Named columns with strict data types and `CHECK` domains (e.g., `rating_score TINYINT CHECK (rating_score BETWEEN 1 AND 5)`).
- **Keys**:
  - **Primary Key (PK)**: `users.id`, `user_roles(user_id, role_id)` (composite PK).
  - **Candidate / Alternate Keys**: `users.email` (`UNIQUE`), `users.phone` (`UNIQUE`), `admins.badge_number` (`UNIQUE`), `incident_categories.category_name` (`UNIQUE`).
  - **Foreign Keys (FK)**: 20+ referential integrity constraints across all tables.

## 2. All 20 Tables in `wesafe_db`
1. `users` — Core user credentials & roles.
2. `user_profiles` — 1:1 extended profile (city, blood group, language).
3. `roles` — RBAC role definitions (`user`, `moderator`, `admin`).
4. `user_roles` — M:N user-role mapping.
5. `emergency_contacts` — Trusted SOS recipients per user.
6. `incident_categories` — Normalized hazard category lookup.
7. `safety_locations` — Monitored zones & 24x7 safe havens.
8. `incident_reports` — Community-reported safety hazards.
9. `incident_attachments` — Media URLs for incident reports.
10. `safety_ratings` — User safety/lighting/crowd ratings per location.
11. `sos_alerts` — Panic trigger records.
12. `alert_locations` — GPS coordinates for each SOS alert.
13. `safety_routes` — Safe navigation corridors (`JSON` waypoints).
14. `route_segments` — Normalized segments per route.
15. `community_posts` — Local safety updates & discussions.
16. `post_comments` — Comments on community posts.
17. `safety_tips` — Curated safety tips carousel.
18. `notifications` — In-app & mock SMS delivery logs.
19. `admins` — Specialization table for admin/moderator metadata.
20. `audit_logs` — Moderation & trigger-driven audit trail.
