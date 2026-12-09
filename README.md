# Tata 1mg --- Pharmacy, Express Delivery & Diagnostics Analytics

> **Independent portfolio case study using simulated data.** This
> project is not affiliated with, endorsed by, or representative of the
> live systems of Tata 1mg.

## Project overview

This case study uses SQL Server and Power BI to investigate business
questions across pharmacy orders, express delivery, and diagnostics
bookings. The work combines transactional analysis, operational
performance measurement, and management-facing reporting.

The Power BI report is organized into three pages:

1.  **Executive Overview** --- order volume, delivered revenue, average
    order value, delivery outcomes, city demand, and acquisition-channel
    AOV.
2.  **Pharmacy & Commercial Performance** --- Fever & Cold seasonal
    sales, out-of-stock exposure, and estimated customer savings from
    cheaper generic substitutions.
3.  **Operations & Service Performance** --- Express delivery SLA
    breaches, average delivery duration, Pune hourly delivery patterns,
    and weekly Fever Panel bookings.

## Technology

-   Microsoft SQL Server --- relational querying and business analysis
-   Microsoft Power BI Desktop --- data model, DAX measures, and report
    visuals
-   CSV --- source data files

The supplied reference presentation contains MySQL examples. The
implementation for this portfolio is intended for **SQL Server**; do not
copy MySQL-only syntax into the final SQL scripts without conversion and
validation.

## Dataset and scope

Eight CSV tables were loaded into the analytical model:

  Table                           Rows
  ---------------------- -------------
  `cities`                          15
  `customers`                    5,000
  `orders`                      29,998
  `order_items`                 64,736
  `products`                       116
  `lab_bookings`                11,565
  `lab_tests`                       20
  `phlebotomists`                   63
  **Total model rows**     **111,513**

A ninth supplied file, `consultations_sorted.csv` (6,000 rows), is not
part of the current eight-table Power BI model because the selected ten
questions do not analyze consultations. The data files themselves are
not redistributed in this documentation package. Confirm the source's
redistribution terms before publishing data files to GitHub.

See [Data Dictionary](data_dictionary.csv) and [Data Quality
Report](docs/data_quality_report.md).

## Business questions

The project register contains ten questions:

1.  October 2026 order performance: total orders, delivered orders,
    delivered revenue, delivered AOV, and delivered order rate.
2.  Top 10 cities by order count and share of all orders.
3.  Express delivery SLA: percentage of completed Express orders
    delivered more than 60 minutes after order placement, by city.
4.  Fever & Cold sales comparison: September--October 2025 versus
    September--October 2026 by region, with YoY growth.
5.  Weekly Fever Panel bookings by laboratory city since August 2026;
    flag weeks with more than 50% WoW growth and at least 15 bookings.
6.  Fever & Cold out-of-stock impact during September--October 2026:
    affected orders and units lost by city and product; retain
    combinations with at least five affected orders.
7.  Top three phlebotomists per city by completed collections, using
    dense ranking and retaining ties.
8.  Generic substitution: switched items, switch percentage, and
    estimated customer savings by product category.
9.  Pune Express delivery: average delivery time by order placement
    hour.
10. Acquisition channel with the highest average order value.

Q7 is retained as SQL analysis but intentionally has no dedicated
dashboard visual. Q5's current report visual shows weekly booking
volume; the spike rule still needs to be visibly demonstrated or
documented separately before claiming that the dashboard flags
qualifying spikes.

## Selected findings shown in the current report

-   **Overall:** 29,998 orders; 27,904 delivered; delivered order rate
    93.02%; delivered revenue approximately ₹32.61M; delivered AOV
    approximately ₹1.17K.
-   **City demand:** Delhi (5,022), Bengaluru (4,501), and Mumbai
    (3,929) are the top three cities by order count in the current
    report.
-   **Fever & Cold sales:** approximately ₹106,103 in Sep--Oct 2025 and
    ₹168,151 in Sep--Oct 2026, a reported increase of 58.48%. North is
    the strongest regional growth contributor in the current analysis.
-   **Stockout exposure:** 88 affected orders and 168 units lost in the
    current report.
-   **Generic substitution:** estimated customer savings of
    approximately ₹777,909.30 across categories. This is an estimate
    based on catalogue selling price as the reference price, not a
    verified cash refund or realized saving.
-   **Diagnostics:** 803 Fever Panel bookings since August 2026 and
    10,157 completed collections are displayed in the current report.
-   **Express delivery:** the corrected CSV baseline is 9.23% SLA
    breach overall (796 of 8,621 completed Express deliveries), with
    Pune at 28.22% (204 of 723). The Power BI measure has been replaced
    with the matching strict threshold (`DATEDIFF` in seconds > 3,600).
    Average Express delivery time remains 42.41 minutes. Refresh and
    visually verify the PBIX before publishing.

Full detail and validation notes are in [Dashboard
Findings](docs/dashboard_findings.md), [SQL Review
Report](docs/sql_review_report.md), and [Methodology, Assumptions and
Limitations](docs/methodology_assumptions_limitations.md).

## Repository contents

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
│   ├── sql_review_report.md
│   └── validation_checklist.md
├── powerbi/
│   ├── screenshots/
│   └── Tata1mg_Analytics.pbix   # add your final PBIX
└── sql/
    ├── README.md
    ├── 01_q01_october_performance.sql
    ├── 02_q02_city_order_share.sql
    ├── 03_q03_express_sla_by_city.sql
    ├── 03a_q03_exact_60_minute_diagnostic.sql
    ├── 04_q04_fever_cold_yoy_sales.sql
    ├── 05_q05_weekly_fever_panel_spikes.sql
    ├── 06_q06_stockout_impact.sql
    ├── 07_q07_phlebotomist_rank.sql
    ├── 08_q08_generic_savings.sql
    ├── 09_q09_pune_hourly_delivery.sql
    └── 10_q10_acquisition_channel_aov.sql
```

The uploaded SQL Server file has been split into ten individual
question scripts. The original upload is preserved under
`sql/original/`. Static review corrections and CSV-based result
cross-checks are documented in `docs/sql_review_report.md`. The scripts
still require execution in the user's SQL Server instance before final
publication.

## Reproducibility

1.  Create the SQL Server database and import the approved source CSVs.
2.  Run the final SQL scripts in question order.
3.  Validate query outputs against the documented findings and the Power
    BI measures.
4.  Open the PBIX and refresh the model using the documented
    relationships and date columns.
5.  Confirm the refreshed Express SLA KPI is 9.23% overall and 28.22%
    for Pune under the matching city filter.
6.  Replace the pre-fix Page 3 screenshot with a screenshot of the
    refreshed report.
7.  Review the dashboard screenshots and final limitations.
6.  Publish the repository only after removing local paths, credentials,
    and any data that cannot be redistributed.

## Data provenance and limitations

The source presentation explicitly describes its data as simulated and
states that it is not affiliated with or endorsed by Tata 1mg. The
project therefore demonstrates analytical methods on a simulated case
study; it must not be presented as an audit of Tata 1mg's actual
business performance.
