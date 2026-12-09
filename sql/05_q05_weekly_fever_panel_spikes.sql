/*
Q5 — Weekly Fever Panel bookings and qualifying WoW increases
Laboratory city is determined through phlebotomists.city_id.
Qualifying row: current week bookings >= 15 AND WoW growth > 50%.

Week buckets start on Monday. LAG compares with the prior observed
city-week row. If a city has a week with zero bookings, that zero week
is not materialized by this query; see the methodology notes.
*/
WITH weekly AS (
    SELECT
        ct.city_name,
        DATEADD(
            DAY,
            -(DATEDIFF(DAY, CONVERT(date, '19000101'), CONVERT(date, b.booking_datetime)) % 7),
            CONVERT(date, b.booking_datetime)
        ) AS week_start,
        COUNT(*) AS total_bookings
    FROM dbo.lab_bookings AS b
    INNER JOIN dbo.phlebotomists AS ph
        ON ph.phlebotomist_id = b.phlebotomist_id
    INNER JOIN dbo.cities AS ct
        ON ph.city_id = ct.city_id
    INNER JOIN dbo.lab_tests AS lt
        ON b.test_id = lt.test_id
    WHERE lt.test_category = 'Fever Panel'
      AND b.booking_datetime >= '2026-08-01'
    GROUP BY
        ct.city_name,
        DATEADD(
            DAY,
            -(DATEDIFF(DAY, CONVERT(date, '19000101'), CONVERT(date, b.booking_datetime)) % 7),
            CONVERT(date, b.booking_datetime)
        )
),
weekly_with_previous AS (
    SELECT
        city_name,
        week_start,
        total_bookings,
        LAG(total_bookings) OVER (
            PARTITION BY city_name
            ORDER BY week_start
        ) AS previous_observed_week_bookings
    FROM weekly
),
growth AS (
    SELECT
        city_name,
        week_start,
        total_bookings,
        previous_observed_week_bookings,
        CAST(
            (total_bookings - previous_observed_week_bookings) * 100.0
            / NULLIF(previous_observed_week_bookings, 0)
            AS DECIMAL(10, 2)
        ) AS wow_growth_pct
    FROM weekly_with_previous
)
SELECT
    city_name,
    week_start,
    DATEPART(ISO_WEEK, week_start) AS iso_week,
    previous_observed_week_bookings,
    total_bookings,
    wow_growth_pct
FROM growth
WHERE total_bookings >= 15
  AND wow_growth_pct > 50
ORDER BY week_start, city_name;
