# Database guide

Live app: https://YOUR-APP.vercel.app (sign in as staff). Backend: Supabase (PostgreSQL).

## Run order
The files in `/database/` are mirrored as saved queries with the same names in the Supabase SQL Editor. Run them in this order on a fresh database:

1. `01_schema.sql` – `audit` schema and ENUM types
2. `02_tables.sql` – tables, primary keys, foreign keys with ON DELETE rules, NOT NULL, DEFAULT
3. `03_rules.sql` – named UNIQUE and CHECK constraints
4. `04_queries_views.sql` – joins, subqueries, CTEs and views
5. `05_logic.sql` – functions, RPC action, trigger, row level security
6. `06_seed.sql` – sample data for testing only (create a Supabase Auth user first)

## Requirement map

| Requirement | SQL file | Database object | App page |
|---|---|---|---|
| Schemas, ENUMs | 01_schema.sql | schema `audit`; types `staff_role`, `member_status`, `equipment_condition` | all pages |
| PK, FK (ON DELETE), NOT NULL, DEFAULT | 02_tables.sql | 8 public tables and `audit.payment_log` | Members, Plans, Payments, Attendance, Workouts, Equipment, Issue log, Staff |
| UNIQUE and CHECK | 03_rules.sql | `uq_*` and `chk_*` constraints | validation errors on any form |
| INNER JOIN, LEFT JOIN | 04_queries_views.sql | view `v_payment_ledger` | Reports > Payment ledger |
| LEFT JOIN, GROUP BY, COALESCE | 04_queries_views.sql | view `v_member_summary` | Reports > Member summary |
| SELF JOIN | 04_queries_views.sql | view `v_staff_hierarchy` | Reports > Staff and managers |
| FULL OUTER JOIN | 04_queries_views.sql | view `v_trainer_assignments` | Reports > Trainer assignments |
| GROUP BY with HAVING | 04_queries_views.sql | view `v_repeat_payers` | Reports > Repeat payers |
| Correlated subquery (NOT EXISTS) | 04_queries_views.sql | view `v_members_without_workout` | Overview |
| Regular CTE | 04_queries_views.sql | view `v_plan_revenue` | Overview |
| Recursive CTE | 04_queries_views.sql | view `v_staff_tree` | Overview > Reporting chain |
| Views on the dashboard | 04_queries_views.sql | `v_monthly_revenue`, `v_equipment_health` and the views above | Overview |
| Scalar function | 05_logic.sql | `calc_plan_price(member, plan)` | Renew > price shown before saving |
| Table-valued function | 05_logic.sql | `get_frequent_visitors(min_visits, days)` | Reports > Frequent visitors |
| Multi-step RPC action | 05_logic.sql | `record_payment(member, plan, method)` called with `supabase.rpc()` | Renew > Record payment |
| Trigger and audit log | 05_logic.sql | `after_payment_insert`, `audit.payment_log` | runs on every payment |
