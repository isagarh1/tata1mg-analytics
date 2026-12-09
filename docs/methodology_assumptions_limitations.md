# Technical Methodology, Assumptions and Limitations

## Data ingestion

The user supplied sorted CSV files and loaded eight core tables into the
current analytical model:

`cities`, `customers`, `orders`, `order_items`, `products`,
`lab_bookings`, `lab_tests`, and `phlebotomists`.

The supplied folder also contains `consultations_sorted.csv`; it is
excluded from the current report scope.

## Analytical workflow

1.  Inspect source tables, row counts, column types, nulls, duplicate
    keys, and referential integrity.
2.  Load the selected tables into SQL Server.
3.  Answer the ten business questions with SQL Server queries.
4.  Build a Power BI semantic model with shared dimensions and date
    filtering.
5.  Define DAX measures for management KPIs and fixed analytical
    windows.
6.  Build three report pages around executive, commercial, and
    operational decisions.
7.  Reconcile SQL outputs with Power BI measures and document
    assumptions.

## Model relationships

The logical relationship paths used by the analysis are:

-   `Cities` → `Customers` → `Orders` → `OrderItems`
-   `Cities` → `Phlebotomists` → `LabBookings`
-   `Products` → `OrderItems`
-   `LabTests` → `LabBookings`
-   `Dim_Date` → `Orders` through a date-only order date
-   `Dim_Date` → `LabBookings` through a date-only booking date

For the optional generic-substitution reference,
`order_items.substituted_from_product_id` points to
`products.product_id`. The user's Power BI measure uses a lookup for the
original product's catalogue selling price rather than requiring a
second visible product dimension.

Confirm that the final PBIX has the intended active relationships,
cardinalities, and filter directions. A timestamp column should not be
related directly to a date-only calendar key if the time component
prevents exact matches; use date-only columns.

## Metric definitions and assumptions

### Q1 --- October order performance

-   Period: 1 October 2026 through 31 October 2026.
-   Delivered revenue and delivered AOV use Delivered orders only.
-   Delivered order rate = Delivered orders / all orders in the period.
-   Validate the treatment of zero-value orders and any returned-order
    revenue policy.

### Q2 --- City order share

-   City is assigned through the customer associated with each order.
-   City share = city order count / total order count in the same
    analysis population.
-   Return the top 10 cities by order count.

### Q3 --- Express SLA breach

-   Express population only.
-   Include orders with a nonblank `delivered_datetime`; exclude
    Express orders without a delivery timestamp.
-   In the supplied data, this population includes 8,389 `Delivered`
    and 232 `Returned` orders; cancelled orders have no delivery
    timestamp and are excluded.
-   Breach threshold: strictly more than 3,600 elapsed seconds.
-   SQL and DAX use `DATEDIFF(..., SECOND) > 3600`.
-   CSV cross-check: 796 breaches / 8,621 completed Express orders =
    **9.23%** overall. Pune = 204 / 723 = **28.22%**.
-   The Page 3 City slicer remains able to filter this measure. Verify
    the refreshed visual against these reference values.

### Q4 --- Fever & Cold YoY sales

-   Category: Fever & Cold.
-   Periods: September--October 2025 versus September--October 2026.
-   Include Fulfilled order lines on Delivered orders.
-   Sales = quantity × unit price.
-   YoY growth = (2026 sales − 2025 sales) / 2025 sales.
-   Confirm the report's region mapping and date filters.

### Q5 --- Weekly Fever Panel demand spikes

-   Test category: Fever Panel.
-   Booking date: from 1 August 2026 onward.
-   Group by ISO year-week and laboratory city (phlebotomist city).
-   Compare each city-week with its previous week.
-   Qualifying spike: current bookings ≥ 15 and WoW growth \> 50%.
-   The first partial week beginning 1 August 2026 should not be treated
    as a full comparable week without an explicit rule.
-   Use a year-week key or week-start date; do not sort by week number
    alone.

### Q6 --- Out-of-stock exposure

-   Period: September--October 2026.
-   Category: Fever & Cold.
-   Item status: Out of Stock.
-   Group by customer city and product.
-   Orders affected = distinct order count.
-   Units lost = sum of order-line quantity.
-   Keep city-product combinations with at least five affected orders.
-   A single order can contribute to more than one product row; avoid
    summing row-level distinct-order counts as an overall KPI.

### Q7 --- Phlebotomist ranking

-   Completed collection = `collection_status = 'Collected'`.
-   Rank within each phlebotomist city by completed collections
    descending.
-   Use `DENSE_RANK` and retain ranks 1--3, including ties.
-   SQL analysis only; no dashboard visual is included by decision.

### Q8 --- Generic substitution savings

-   Use `substituted_from_product_id` to identify the original branded
    item.
-   Compare original product catalogue `selling_price` with the
    fulfilled generic line's `unit_price`.
-   Estimated saving = (original catalogue selling price − generic unit
    price) × quantity.
-   Apply only where a substitution is recorded, the purchased product
    is Generic, and the generic price is lower.
-   This is an estimate based on catalogue price, not a verified
    realized customer saving.

### Q9 --- Pune hourly Express delivery

-   City: Pune.
-   Delivery type: Express.
-   Use orders with a recorded delivery timestamp.
-   Duration is measured in minutes from order placement to delivery.
-   Group by order-placement hour and calculate average duration.
-   This chart answers average duration by hour, not order volume by
    hour.

### Q10 --- Acquisition-channel AOV

-   Group customers by acquisition channel and calculate AOV.
-   The exact status population and denominator must match the final SQL
    Server query and Power BI measure.
-   Do not assume all orders or Delivered orders until the final query
    definition is confirmed.

## Known limitations and open validation items

1.  The dataset is simulated and does not represent live Tata 1mg
    performance.
2.  The source presentation contains MySQL examples; the user's
    implementation is SQL Server. Final scripts must be the tested SQL
    Server versions.
3.  `orders.order_value` is zero for 124 supplied rows. The reason is
    not documented; investigate before deciding how those rows affect
    revenue/AOV.
4.  `products.composition` is missing for 54 rows; it is not used by the
    selected questions.
5.  `delivered_datetime` is null for 1,335 rows, all of which are
    Cancelled in the supplied CSV. This is consistent with the order
    lifecycle.
6.  `substituted_from_product_id` is null for 58,075 order lines; treat
    this as no substitution recorded, not automatically as a defect.
7.  Express SLA logic is reconciled to the supplied CSV baseline:
    796 / 8,621 = 9.23% overall, and Pune is 204 / 723 = 28.22%.
    The DAX measure has been replaced with the same strict
    `DATEDIFF(..., SECOND) > 3600` threshold. SQL Server execution and
    refreshed-PBIX visual confirmation remain to be completed.
8.  Q5's weekly chart currently shows a trend, but qualifying spike
    conditions are not visibly marked in the latest screenshot.
9.  Q7 is included in SQL analysis but intentionally omitted from the
    dashboard.
10. The current eight-table report excludes consultations.
11. Validate the model's date relationships, city filter propagation,
    and fixed-period DAX behaviour in the final PBIX.


## Script review status

The ten SQL Server scripts were split from the user's uploaded file.
Corrections and CSV cross-checks are documented in `sql_review_report.md`.
The scripts have not been executed against the user's SQL Server
instance in this session; run them there and compare results before
publication.


## Power BI reference measure — Q3

The simplified measure used in the current report is:

```dax
Express SLA Breach % =
VAR CompletedOrders =
    COUNTROWS(
        FILTER(
            Orders,
            Orders[delivery_type] = "Express"
                && NOT ISBLANK(Orders[delivered_datetime])
        )
    )
VAR LateOrders =
    COUNTROWS(
        FILTER(
            Orders,
            Orders[delivery_type] = "Express"
                && NOT ISBLANK(Orders[delivered_datetime])
                && DATEDIFF(
                    Orders[order_datetime],
                    Orders[delivered_datetime],
                    SECOND
                ) > 3600
        )
    )
RETURN
    DIVIDE(LateOrders, CompletedOrders)
```

The measure preserves report filter context, including the shared City
slicer. Page 3 currently has no date slicer for this KPI.
