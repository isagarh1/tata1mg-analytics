# Data Quality Report

## Scope and method

This report profiles the eight CSV tables loaded into the current
analytical model. Counts and checks were calculated from the uploaded
`*_sorted.csv` source files in this conversation, not by querying the
user's SQL Server instance. Re-run the checks against the final SQL
Server tables before publication.

## Table volumes

  ---------------------------------------------------------------------------
  Table                     Rows        Columns    Primary key       Full-row
                                                duplicate rows     duplicates
  --------------- -------------- -------------- -------------- --------------
  cities                      15              5              0              0

  customers                5,000              7              0              0

  orders                  29,998              8              0              0

  order_items             64,736              7              0              0

  products                   116              8              0              0

  lab_bookings            11,565              7              0              0

  lab_tests                   20              4              0              0

  phlebotomists               63              4              0              0

  **Total**          **111,513**         **50**          **0**          **0**
  ---------------------------------------------------------------------------

`consultations_sorted.csv` is also present among the supplied files
(6,000 rows, 7 columns), but is excluded from the current eight-table
model and this table-level total.

## Missing values

  --------------------------------------------------------------------------------------------
  Table.column                                                     Nulls Interpretation /
                                                                         action
  ----------------------------------------- ---------------------------- ---------------------
  orders.delivered_datetime                                        1,335 These rows are all
                                                                         Cancelled orders in
                                                                         the supplied data.
                                                                         This is consistent
                                                                         with no delivery
                                                                         timestamp for
                                                                         cancelled orders.

  order_items.substituted_from_product_id                         58,075 Optional substitution
                                                                         reference. 6,661
                                                                         order lines have a
                                                                         non-null
                                                                         original-product
                                                                         reference. Treat
                                                                         blank as no
                                                                         substitution
                                                                         recorded, not as a
                                                                         data defect.

  products.composition                                                54 Missing product
                                                                         composition. Not
                                                                         required for the ten
                                                                         selected analyses;
                                                                         retain as a
                                                                         documented
                                                                         completeness
                                                                         limitation.

  All other columns in the eight model                                 0 No nulls observed in
  tables                                                                 the supplied CSVs.
  --------------------------------------------------------------------------------------------

## Key integrity

-   All eight model tables have non-null, unique primary keys in the
    supplied files.
-   No duplicate primary-key values were found.
-   No full-row duplicates were found in any of the eight tables.
-   All tested non-null foreign-key values matched a parent key:
    -   `customers.city_id` → `cities.city_id`
    -   `orders.customer_id` → `customers.customer_id`
    -   `order_items.order_id` → `orders.order_id`
    -   `order_items.product_id` → `products.product_id`
    -   `order_items.substituted_from_product_id` →
        `products.product_id` (optional relationship; nulls allowed)
    -   `phlebotomists.city_id` → `cities.city_id`
    -   `lab_bookings.customer_id` → `customers.customer_id`
    -   `lab_bookings.test_id` → `lab_tests.test_id`
    -   `lab_bookings.phlebotomist_id` → `phlebotomists.phlebotomist_id`

## Domain and range checks

  ----------------------------------------------------------------------------------
  Check                              Observed result         Assessment
  ---------------------------------- ----------------------- -----------------------
  `orders.order_status`              Delivered 27,904;       Three distinct statuses
                                     Cancelled 1,335;        observed.
                                     Returned 759            

  `orders.delivered_datetime` nulls  1,335, all in Cancelled Consistent with
                                     status                  cancelled orders.
                                                             Delivered and Returned
                                                             rows have a timestamp.

  `orders.order_value`               124 rows have a value   Requires business
                                     of 0                    interpretation. Do not
                                                             silently remove or
                                                             replace zero-value
                                                             orders.

  `order_items.quantity`             Minimum 1; maximum 4    No zero or negative
                                                             quantities observed.

  `order_items.unit_price`           Minimum 6.26; maximum   No zero or negative
                                     2,400.11                unit prices observed.

  `order_items.item_status`          Fulfilled 63,863; Out   Two statuses observed.
                                     of Stock 873            

  `lab_bookings.collection_status`   Collected 10,157;       Three statuses
                                     Missed 718; Rescheduled observed.
                                     690                     

  Date coverage                      Orders: 2025-01-01 to   Current analysis
                                     2026-10-31; bookings:   windows are within the
                                     2025-01-01 to           observed event-date
                                     2026-10-31              range.

  Delivery timestamp maximum         2026-11-03              Some orders placed by
                                                             the end of October were
                                                             delivered in November.
  ----------------------------------------------------------------------------------

## Data-quality decisions

1.  Preserve cancelled orders with null `delivered_datetime`; exclude
    them from completed-delivery duration calculations.
2.  Treat blank `substituted_from_product_id` as no recorded
    substitution.
3.  Do not impute the 54 missing product compositions unless a later
    analysis requires composition.
4.  Investigate the 124 zero-value orders and document the business
    rule. The current report's revenue logic and order counts should be
    reconciled with this population.
5.  Keep order-level and order-line-level grains distinct. Use distinct
    order counts where the metric is orders affected; do not sum
    line-level order counts.
6.  Validate the same checks against SQL Server after import. CSV
    profiling does not prove the SQL Server import preserved every type
    and value.
