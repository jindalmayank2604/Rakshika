# Relational Algebra in WeSafe

Executable queries are in `database/relational_algebra.sql`.

| Operation | Symbol | Relational Algebra Expression | MySQL 8.0+ Equivalent |
|---|---|---|---|
| **Selection** | $\sigma$ | $\sigma_{\text{status}='Pending'}(\text{incident\_reports})$ | `SELECT * FROM incident_reports WHERE status = 'Pending';` |
| **Projection** | $\pi$ | $\pi_{\text{name, email}}(\text{users})$ | `SELECT name, email FROM users;` |
| **Union** | $\cup$ | $\pi_{\text{user\_id}}(\text{incident\_reports}) \cup \pi_{\text{user\_id}}(\text{sos\_alerts})$ | `SELECT user_id FROM incident_reports UNION SELECT user_id FROM sos_alerts;` |
| **Set Difference** | $-$ | $\pi_{\text{id, name}}(\text{users}) - \pi_{\text{u.id, u.name}}(\text{users} \bowtie \text{incident\_reports})$ | `SELECT id, name FROM users EXCEPT SELECT u.id, u.name FROM users u JOIN incident_reports ir ON u.id = ir.user_id;` |
| **Intersection** | $\cap$ | $\pi_{\text{user\_id}}(\text{incident\_reports}) \cap \pi_{\text{user\_id}}(\text{sos\_alerts})$ | `SELECT user_id FROM incident_reports INTERSECT SELECT user_id FROM sos_alerts;` |
| **Cartesian Product** | $\times$ | $\text{incident\_categories} \times \text{roles}$ | `SELECT * FROM incident_categories CROSS JOIN roles;` |
| **Rename** | $\rho$ | $\rho_{\text{Reporter(reporter\_id, full\_name)}}(\pi_{\text{id, name}}(\text{users}))$ | `SELECT u.id AS reporter_id, u.name AS full_name FROM users AS u;` |
| **Theta Join** | $\bowtie$ | $\text{users} \bowtie_{\text{users.id = incident\_reports.user\_id}} \text{incident\_reports}$ | `SELECT * FROM users u INNER JOIN incident_reports ir ON u.id = ir.user_id;` |
