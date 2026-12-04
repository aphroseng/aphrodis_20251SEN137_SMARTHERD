/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga
  Student ID  : 20251SEN137
  Group       : Group I
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  File        : plsql/analytics/01_milk_ranking_and_trends.sql
  Description : Window function analytical queries with business questions and decisions.
*/


-- Query 1: Top-Producing Livestock Ranking per Farm (RANK & DENSE_RANK)
-- Business Question: Which animals produce the most milk within each farm,
--   and how do their rankings compare using RANK() vs DENSE_RANK()?
-- Business Decision: Prioritize top-ranked livestock for breeding selection
--   and targeted high-energy feed allocation.

WITH animal_totals AS (
    SELECT l.farm_id,
           f.farm_name,
           l.livestock_id,
           l.tag_code,
           l.breed,
           NVL(SUM(NVL(m.morning_liters, 0) + NVL(m.evening_liters, 0)), 0) AS total_milk_liters
      FROM livestock l
      JOIN farms f
        ON f.farm_id = l.farm_id
      LEFT JOIN milk_production m
        ON m.livestock_id = l.livestock_id
     GROUP BY l.farm_id, f.farm_name, l.livestock_id, l.tag_code, l.breed
)
SELECT farm_name,
       tag_code,
       breed,
       total_milk_liters,
       RANK() OVER (PARTITION BY farm_id ORDER BY total_milk_liters DESC)       AS milk_rank,
       DENSE_RANK() OVER (PARTITION BY farm_id ORDER BY total_milk_liters DESC) AS milk_dense_rank
  FROM animal_totals
 ORDER BY farm_name, milk_rank, tag_code;



-- Query 2: Day-over-Day Milk Yield Comparison (LAG)
-- Business Question: How does each animal's daily milk output compare to its
--   immediately preceding milking record, and which animals show a drop?
-- Business Decision: Flag sudden yield drops (> 25% below previous milking)
--   for early mastitis or health screening before severe illness develops.

SELECT l.tag_code,
       m.livestock_id,
       m.milking_date,
       (NVL(m.morning_liters, 0) + NVL(m.evening_liters, 0)) AS daily_liters,
       LAG(NVL(m.morning_liters, 0) + NVL(m.evening_liters, 0))
           OVER (PARTITION BY m.livestock_id ORDER BY m.milking_date) AS prev_day_liters,
       (NVL(m.morning_liters, 0) + NVL(m.evening_liters, 0))
       - LAG(NVL(m.morning_liters, 0) + NVL(m.evening_liters, 0))
           OVER (PARTITION BY m.livestock_id ORDER BY m.milking_date) AS delta_from_prev
  FROM milk_production m
  JOIN livestock l
    ON l.livestock_id = m.livestock_id
 ORDER BY l.tag_code, m.milking_date;


-- ============================================================================
-- Query 3: Cumulative Farm Milk Production (Running Total via SUM OVER)
-- Business Question: What is the cumulative milk volume accumulated per farm
--   over time across milking dates?
-- Business Decision: Coordinate milk collection tank capacity, cold-chain
--   logistics, and expected cooperative delivery schedules.
-- ============================================================================
WITH daily_farm_yield AS (
    SELECT l.farm_id,
           f.farm_name,
           m.milking_date,
           SUM(NVL(m.morning_liters, 0) + NVL(m.evening_liters, 0)) AS daily_farm_liters
      FROM milk_production m
      JOIN livestock l
        ON l.livestock_id = m.livestock_id
      JOIN farms f
        ON f.farm_id = l.farm_id
     GROUP BY l.farm_id, f.farm_name, m.milking_date
)
SELECT farm_name,
       milking_date,
       daily_farm_liters,
       SUM(daily_farm_liters)
           OVER (PARTITION BY farm_id ORDER BY milking_date
                 ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total_liters
  FROM daily_farm_yield
 ORDER BY farm_name, milking_date;



-- Query 4: Days Until Next Veterinary Visit per Animal (LEAD)
-- Business Question: How many days pass between consecutive veterinary visits
--   for each animal?
-- Business Decision: Identify herds with long gaps between checkups and
--   schedule proactive preventive care visits.

SELECT l.tag_code,
       v.livestock_id,
       v.visit_date AS current_visit_date,
       LEAD(v.visit_date)
           OVER (PARTITION BY v.livestock_id ORDER BY v.visit_date) AS next_visit_date,
       LEAD(v.visit_date)
           OVER (PARTITION BY v.livestock_id ORDER BY v.visit_date) - v.visit_date AS days_until_next_visit
  FROM vet_records v
  JOIN livestock l
    ON l.livestock_id = v.livestock_id
 ORDER BY l.tag_code, v.visit_date;