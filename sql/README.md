# SQL Server Scripts

This folder contains ten separately named SQL Server scripts corresponding to business questions Q1–Q10.

| File | Question |
|---|---|
| `01_q01_october_performance.sql` | October 2026 order KPIs |
| `02_q02_city_order_share.sql` | Top 10 cities by order count and share |
| `03_q03_express_sla_by_city.sql` | Express SLA breach by city (elapsed seconds > 3,600) |
| `03a_q03_exact_60_minute_diagnostic.sql` | Diagnostic count of exactly-60-minute Express deliveries |
| `04_q04_fever_cold_yoy_sales.sql` | Fever & Cold seasonal sales by region |
| `05_q05_weekly_fever_panel_spikes.sql` | Weekly Fever Panel growth spikes |
| `06_q06_stockout_impact.sql` | Out-of-stock orders and units lost |
| `07_q07_phlebotomist_rank.sql` | Top 3 phlebotomists per city, including ties |
| `08_q08_generic_savings.sql` | Cheaper generic substitution and estimated savings |
| `09_q09_pune_hourly_delivery.sql` | Pune Express delivery duration by placement hour |
| `10_q10_acquisition_channel_aov.sql` | Acquisition-channel AOV |

The unmodified user upload is retained in `original/Sql_Business_Questions_original.sql`. Corrections are documented in `../docs/sql_review_report.md`.

## Important execution note

These scripts are written for SQL Server. They are static-reviewed but have not been executed against the user's live SQL Server database in this session. The table names are prefixed with `dbo.`; remove or change the schema prefix if the imported tables use a different schema.

Run each script and compare its results with the CSV cross-checks in the SQL Review Report.
