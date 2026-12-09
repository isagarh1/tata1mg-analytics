# GitHub Repository Structure

Use this structure for the final repository. Keep source data separate
from documentation and SQL code.

``` text
tata1mg-analytics/
├── README.md
├── data/
│   └── README.md
├── docs/
│   ├── business_problem_statement.md
│   ├── data_quality_report.md
│   ├── dashboard_findings.md
│   ├── methodology_assumptions_limitations.md
│   ├── repository_structure.md
│   └── validation_checklist.md
├── sql/
│   ├── README.md
│   ├── 01_q01_october_performance.sql
│   ├── 02_q02_city_order_share.sql
│   ├── 03_q03_express_sla_by_city.sql
│   ├── 03a_q03_exact_60_minute_diagnostic.sql
│   ├── 04_q04_fever_cold_yoy_sales.sql
│   ├── 05_q05_weekly_fever_panel_spikes.sql
│   ├── 06_q06_stockout_impact.sql
│   ├── 07_q07_phlebotomist_rank.sql
│   ├── 08_q08_generic_savings.sql
│   ├── 09_q09_pune_hourly_delivery.sql
│   └── 10_q10_acquisition_channel_aov.sql
└── powerbi/
    ├── Tata1mg_Analytics.pbix
    └── screenshots/
        ├── 01_executive_overview.webp
        ├── 02_pharmacy_commercial.webp
        └── 03_operations_service.webp
```

## File naming rules

-   Use lowercase snake_case for SQL filenames.
-   Keep one business question per SQL file.
-   Use numbered prefixes so query order is stable.
-   Use descriptive names for screenshots.
-   Do not commit database credentials, local file paths, or unapproved
    source data.
-   Include the PBIX only if it can be opened without machine-specific
    dependencies, or document the required refresh setup.

## GitHub publication checks

-   README explains the simulated-data disclaimer.
-   SQL files execute in SQL Server from a clean database.
-   PBIX opens and refreshes without local-only paths.
-   Screenshots are legible and match the final PBIX.
-   No credentials, private customer data, or unlicensed source files
    are committed.
