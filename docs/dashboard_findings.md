# Dashboard Findings and Metric Register

> Values below are transcribed from the current dashboard screenshots
> and project notes. They are provisional until reconciled against the
> final SQL Server outputs and PBIX measures.

## Page 1 --- Executive Overview

### KPI cards

  KPI                      Current dashboard value
  ---------------------- -------------------------
  Total Orders                              29,998
  Delivered Orders                          27,904
  Delivered Revenue          Approximately ₹32.61M
  Delivered AOV               Approximately ₹1.17K
  Delivered Order Rate                      93.02%

### City demand

  City          Orders
  ----------- --------
  Delhi          5,022
  Bengaluru      4,501
  Mumbai         3,929
  Hyderabad      2,451
  Pune           2,105
  Chennai        1,899
  Gurugram       1,706
  Kolkata        1,536
  Jaipur         1,534
  Noida          1,520

Delhi, Bengaluru, and Mumbai together account for approximately 44.8% of
all orders, using the displayed order counts and 29,998 total orders.

### Acquisition channel AOV

  Channel              AOV
  ------------ -----------
  Corporate      ₹1,210.19
  Google Ads     ₹1,181.58
  Organic        ₹1,152.15
  Referral       ₹1,127.21

Corporate is the highest-AOV channel in the current dashboard. Document
the exact order-status population and AOV denominator from the final SQL
Server query before publication.

## Page 2 --- Pharmacy & Commercial Performance

### Fever & Cold seasonal sales

  Metric                              Current value
  --------------------- ---------------------------
  Sep--Oct 2025 sales     Approximately ₹106,103.13
  Sep--Oct 2026 sales     Approximately ₹168,150.86
  Absolute increase        Approximately ₹62,047.73
  YoY growth                                 58.48%

North recorded the strongest regional growth, at approximately 98.5%, in
the current analysis.

The intended population is fulfilled Fever & Cold order lines on
Delivered orders. Verify that both years use identical filters.

### Stockout exposure

  KPI                 Current value
  ----------------- ---------------
  Orders affected                88
  Units lost                    168

The table displays city-product combinations with at least five affected
orders. An order may contain more than one out-of-stock product, so a
sum of product-row distinct-order counts may exceed the overall
distinct-order KPI. Do not add the row counts to derive the KPI.

### Estimated customer savings

  KPI                            Current value
  ---------------------------- ---------------
  Estimated customer savings       ₹777,909.30
  Generic-substituted items              6,593

Category savings currently shown in the project analysis:

  Category         Approximate estimated savings
  -------------- -------------------------------
  Diabetes                              ₹275,292
  Digestive                             ₹136,323
  Cardiac                               ₹134,352
  Pain Relief                           ₹133,134
  Fever & Cold                           ₹98,808

**Metric qualification:** This is estimated savings using the original
catalogue selling price as a baseline, compared with the fulfilled
generic unit price multiplied by quantity. It is not a verified refund,
realized saving, or customer-level cash benefit.

## Page 3 --- Operations & Service Performance

### Express delivery — reconciled CSV baseline

| KPI | Corrected baseline |
|---|---:|
| Completed Express orders | 8,621 |
| Breached orders (>3,600 seconds) | 796 |
| Express SLA breach rate | **9.23%** |
| Average Express delivery time | 42.41 minutes |

The denominator includes Express orders with a nonblank
`delivered_datetime`. In the supplied CSV, this population contains
8,389 orders with status `Delivered` and 232 with status `Returned`.
Cancelled orders without a delivery timestamp are excluded.

The breach test is strictly greater than 3,600 elapsed seconds.
Exactly-60-minute deliveries are not breaches.

| City | Breached orders | Completed Express orders | Corrected breach rate |
|---|---:|---:|---:|
| Pune | 204 | 723 | **28.22%** |
| Delhi | 131 | 1,612 | 8.13% |
| Gurugram | 45 | 559 | 8.05% |
| Mumbai | 100 | 1,255 | 7.97% |
| Chennai | 50 | 661 | 7.56% |
| Bengaluru | 112 | 1,499 | 7.47% |
| Hyderabad | 58 | 826 | 7.02% |
| Noida | 34 | 506 | 6.72% |
| Jaipur | 32 | 489 | 6.54% |
| Kolkata | 30 | 491 | 6.11% |

**Power BI correction:** The previous measure used a DateTime-plus-
`TIME(1,0,0)` comparison. The corrected measure now uses
`DATEDIFF(..., SECOND) > 3600`, matching the SQL rule and avoiding the
false-positive exact-threshold rows seen with the earlier expression.
The user confirmed that the measure was replaced. The refreshed Page 3
screenshot has not yet been supplied, so visual confirmation of the
displayed 9.23% / 28.22% values remains pending.

The hourly Pune visual is a time-of-day diagnostic. It answers when
average delivery duration is highest; it does not identify the hour with
the greatest order volume.

### Diagnostics

| KPI | Current dashboard value |
|---|---:|
| Fever Panel Bookings since Aug 2026 | 803 |
| Completed Collections | 10,157 |

The current weekly line chart displays booking volume by week and is
filtered by the shared city dimension. The original Q5 analytical
condition is stricter: flag a city-week only when bookings are at least
15 and week-over-week growth is greater than 50%. The current screenshot
does not visibly distinguish qualifying spikes. Add a separate result
table/highlight or state clearly that the chart is a trend view rather
than a spike-flag visual.

### Q7 dashboard treatment

Q7 --- Top 3 Phlebotomists by City --- remains part of the SQL analysis.
The user decided not to include a dedicated Q7 visual in the three-page
report. Document it as SQL-only analysis; do not claim it is displayed
on Page 3.

## Publication rule

Replace provisional values with reconciled outputs from the final SQL
Server scripts and PBIX. Record the validation date and the filter
population for each KPI.
