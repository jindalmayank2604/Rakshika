# Lossless Decomposition & Lossless Join

## 1. Chase / Intersection Rule
A decomposition of relation $R$ into $R_1$ and $R_2$ is **lossless** if and only if:
$$(R_1 \cap R_2) \rightarrow R_1 \quad \text{or} \quad (R_1 \cap R_2) \rightarrow R_2$$

## 2. Proof in WeSafe
- **Decomposition**: `incident_reports(id, user_id, category_id, title, ...)` and `incident_categories(id, category_name, default_severity)`.
- **Common Attribute**: `category_id` (which is `incident_categories.id`, a **Primary Key**).
- Since `category_id -> category_name, default_severity`, the intersection `category_id` is a superkey of `incident_categories`.
- Therefore, joining `incident_reports ⋈ incident_categories` produces **exact original tuples** with zero spurious rows (verified in `database/normalization_examples.sql`).
