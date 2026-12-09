# SQL Review Report — Uploaded `Sql Business Questions.sql`

## Summary

The uploaded file contains all ten numbered business questions and uses SQL Server syntax (for example `TOP`, `DATEPART`, `DATEDIFF`, and `DATEADD`). The queries have been split into ten scripts. The original upload is retained unchanged under `sql/original/`.

The scripts are static-reviewed and cross-checked against the uploaded CSV extracts using local calculations. They have **not** been executed in the user's SQL Server instance. Treat them as reviewed SQL Server scripts that still require a final execution test in that database.

## Fixes made

| Question | Issue in uploaded file | Resolution |
|---|---|---|
| Q1 | None material identified | Preserved the October 2026 period and Delivered-only revenue/AOV population. |
| Q2 | None material identified | Preserved top 10 city count and share logic; made `TOP (10)` explicit. |
| Q3 | Original SQL counts minute boundaries; Power BI used a floating-point DateTime addition with `TIME(1,0,0)`, which classified some exactly-60-minute rows as breaches | Standardized SQL and DAX on `DATEDIFF(..., SECOND) > 3600`. This excludes exactly 60-minute deliveries. |
| Q4 | Category filter was `'Fever & Cold '` with a trailing space; source data contains `'Fever & Cold'` | Corrected the category literal; used a single conditional aggregation for both seasons. |
| Q5 | WoW percentage used integer arithmetic; grouping by week number alone is less robust; `LAG` uses previous observed row | Added Monday `week_start`, explicit decimal growth, and a note that missing city-weeks are not filled with zeros. |
| Q6 | SQL text had corrupted/non-standard characters around the date filter; `units_lost` expression was commented out | Replaced corrupted characters and restored `SUM(quantity) AS units_lost`. |
| Q7 | `rankings < =3` is invalid syntax; grouping only by name could merge same-name records | Corrected to `rankings <= 3` and included `phlebotomist_id` in the grouping and output. |
| Q8 | Savings expression lacked parentheses around the unit-price difference; switch count included all recorded substitutions, not only cheaper Generic lines | Corrected to `(original selling_price - generic unit_price) * quantity`; counted only fulfilled cheaper-Generic substitutions. |
| Q9 | Query description said Pune Express, but WHERE clause did not restrict `delivery_type` | Added `delivery_type = 'Express'` to align with the business question and dashboard. |
| Q10 | No order-status filter | Preserved all-order population and added a note so the AOV population is explicit. |

## CSV cross-checks

The following checks were calculated from the supplied source CSVs, not executed through SQL Server.

| Question | Cross-check result |
|---|---|
| Q1 | 1,800 orders; 1,658 Delivered; ₹1,897,452.05 Delivered revenue; ₹1,144.42 Delivered AOV. |
| Q2 | Top cities: Delhi 5,022; Bengaluru 4,501; Mumbai 3,929; Hyderabad 2,451; Pune 2,105. |
| Q3 | Corrected: 796 / 8,621 = 9.23% overall; Pune 204 / 723 = 28.22%; Delhi 131 / 1,612 = 8.13%; Gurugram 45 / 559 = 8.05%; Mumbai 100 / 1,255 = 7.97%; Chennai 50 / 661 = 7.56%. The old DAX expression counted 28 of 87 exact-60-minute orders as breaches, resulting in 824 / 8,621 = 9.56%. |
| Q4 | Sep–Oct 2025 sales ₹106,103.13; Sep–Oct 2026 sales ₹168,150.86; overall growth 58.48%. |
| Q5 | 803 Fever Panel bookings since 1 Aug 2026. Qualifying observed-week increases: Delhi W38 (5→25, +400.0%); Jaipur W39 (3→17, +466.7%); Jaipur W40 (17→27, +58.8%); Lucknow W40 (1→15, +1,400.0%); Lucknow W41 (15→24, +60.0%). |
| Q6 | 88 distinct orders affected overall; 168 units lost overall. City-product combinations with ≥5 affected orders include six rows; product rows can overlap by order. |
| Q7 | Delhi example: Isha Khan rank 1 (248); Ishaan Mehta and Meera Bhatia tied at rank 2 (239); Manish Malhotra rank 3 (234). |
| Q8 | 6,593 qualifying cheaper-Generic lines; estimated savings ₹777,909.30. |
| Q9 | Highest Pune Express average duration is 60.00 minutes at order-placement hour 1 (1 AM), across 4 completed Express orders. |
| Q10 | Corporate ₹1,210.19; Google Ads ₹1,181.58; Organic ₹1,152.15; Referral ₹1,127.21. This is all-order AOV. |

## Dashboard reconciliation status

- **Q3 definition reconciled:** the DAX measure was replaced with
  `DATEDIFF(..., SECOND) > 3600`, matching the corrected SQL definition.
  CSV baseline: 796 / 8,621 = 9.23% overall; Pune 204 / 723 = 28.22%.
  The user confirmed replacing the DAX measure; a refreshed screenshot
  is still needed to verify the displayed report values.
- **Q3 SQL execution pending:** run the corrected script in the user's
  SQL Server instance and verify the result set against the CSV baseline.
- Q5 weekly chart currently shows the booking trend but does not visibly
  mark the qualifying spike rows. It should be described as a weekly
  trend chart unless spike flags are added.
- Q10 uses all order statuses. Page 1's Delivered AOV card uses
  Delivered orders. Keep that population distinction explicit when
  interpreting the chart.

## Execution sign-off

Before calling the SQL scripts production-ready:
1. Run all ten scripts in the user's SQL Server database.
2. Confirm `dbo` is the correct schema or remove the schema prefix if the tables are under another schema.
3. Compare result sets with the cross-check values above.
4. Reconcile Q3 and Q10 populations with Power BI measures.
5. Save the execution date and screenshots of final query outputs.


## Q3 precision reconciliation detail

- Express orders with a delivery timestamp: 8,621.
- Exactly-60-minute Express deliveries: 87.
- True breaches strictly greater than 3,600 seconds: 796.
- The old DAX DateTime-plus-`TIME(1,0,0)` expression produced 824
  breaches in the earlier report, 28 more than the strict threshold
  baseline. This difference is consistent with exact-threshold rows
  being misclassified by the prior comparison.
- Corrected SQL and DAX rule: `DATEDIFF(..., SECOND) > 3600`.
- Corrected rate: 796 / 8,621 = 9.23%.
- Corrected Pune rate: 204 / 723 = 28.22%.

The old Page 3 screenshot is retained with a `pre_sla_fix` filename so
it is not mistaken for a refreshed final screenshot.
