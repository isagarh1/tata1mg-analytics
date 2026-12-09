# Final Validation Checklist

## SQL

-   [ ] Ten final SQL Server scripts are saved, one per question.
-   [ ] Each script runs from a clean session against the intended
    database.
-   [ ] Query output row counts and key totals are saved.
-   [ ] SQL result definitions match the dashboard DAX definitions.
-   [x] Q3 strict threshold standardized to >3,600 seconds; CSV
    baseline is 796 / 8,621 = 9.23% overall and 204 / 723 = 28.22%
    for Pune.
-   [ ] Execute Q3 script in SQL Server and confirm the same counts.
-   [ ] Q5 city-week spike condition (\>50% WoW and ≥15 bookings)
    verified.
-   [ ] Q7 dense ranking retains ties.

## Data

-   [ ] SQL Server row counts match the source CSV profiles.
-   [ ] Primary-key uniqueness and foreign-key integrity rechecked after
    import.
-   [ ] 124 zero-value order rows reviewed and treatment documented.
-   [ ] Null handling for delivered timestamps and substitution
    references documented.

## Power BI

-   [ ] PBIX opens and refreshes.
-   [ ] Date relationships use date-only keys and are active as
    intended.
-   [ ] City slicer filters the customer and phlebotomist branches
    correctly.
-   [ ] Pune hourly visual remains fixed to Pune.
-   [ ] Q5 chart is labelled as a weekly trend unless qualifying spikes
    are visibly marked.
-   [ ] Q7 is described as SQL-only, not as a dashboard visual.
-   [ ] Refreshed Page 3 displays 9.23% overall and 28.22% for Pune.
-   [ ] All displayed KPIs reconcile to SQL outputs.
-   [ ] Replace the pre-fix Page 3 screenshot with a refreshed screenshot
    after confirming the corrected measure.

## GitHub

-   [ ] README and business problem statement are complete.
-   [ ] Data dictionary and quality report are included.
-   [ ] SQL scripts are included and tested.
-   [ ] Screenshots are included.
-   [ ] PBIX refresh instructions are documented.
-   [ ] No credentials, private data, or unapproved source data are
    committed.
-   [ ] Simulated-data and non-affiliation disclaimer is visible.
