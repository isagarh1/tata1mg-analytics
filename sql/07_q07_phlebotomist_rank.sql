/*
Q7 — Top three phlebotomists in each city by completed collections
DENSE_RANK retains ties at ranks 1 through 3.
*/
WITH phlebotomist_performance AS (
    SELECT
        ct.city_name,
        ph.phlebotomist_id,
        ph.phlebotomist_name,
        SUM(CASE WHEN lb.collection_status = 'Collected' THEN 1 ELSE 0 END) AS collections,
        SUM(CASE WHEN lb.collection_status = 'Missed' THEN 1 ELSE 0 END) AS missed
    FROM dbo.lab_bookings AS lb
    INNER JOIN dbo.phlebotomists AS ph
        ON lb.phlebotomist_id = ph.phlebotomist_id
    INNER JOIN dbo.cities AS ct
        ON ct.city_id = ph.city_id
    GROUP BY
        ct.city_name,
        ph.phlebotomist_id,
        ph.phlebotomist_name
),
ranked AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY city_name
            ORDER BY collections DESC
        ) AS rankings
    FROM phlebotomist_performance
)
SELECT
    city_name,
    rankings,
    phlebotomist_id,
    phlebotomist_name,
    collections,
    missed
FROM ranked
WHERE rankings <= 3
ORDER BY city_name, rankings, phlebotomist_name;
