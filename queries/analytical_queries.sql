/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga (20251SEN137)
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  File        : queries/analytical_queries.sql
*/

-- 0. Identify PDB in screenshot output
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       USER AS current_schema
  FROM dual;

-- 1. JOIN Query: Livestock details with farm and latest vaccination
SELECT f.farm_name,
       l.tag_code,
       l.species,
       l.breed,
       l.health_status,
       va.vaccine_name,
       va.date_given,
       va.next_due_date
  FROM farms f
  JOIN livestock l
    ON f.farm_id = l.farm_id
  LEFT JOIN vaccinations va
    ON l.livestock_id = va.livestock_id
 ORDER BY f.farm_name, l.tag_code;

-- 2. GROUP BY Query: Total and average milk production per farm
SELECT f.farm_name,
       COUNT(mp.production_id) AS milking_records,
       SUM(mp.morning_liters) AS total_morning_liters,
       SUM(mp.evening_liters) AS total_evening_liters,
       SUM(mp.morning_liters + mp.evening_liters) AS total_milk_liters,
       ROUND(AVG(mp.morning_liters + mp.evening_liters), 2) AS avg_daily_liters
  FROM farms f
  JOIN livestock l
    ON f.farm_id = l.farm_id
  JOIN milk_production mp
    ON l.livestock_id = mp.livestock_id
 GROUP BY f.farm_name
 ORDER BY total_milk_liters DESC;

-- 3. SUBQUERY: Animals producing above-average daily milk
SELECT l.tag_code,
       l.breed,
       mp.milking_date,
       (mp.morning_liters + mp.evening_liters) AS daily_liters
  FROM livestock l
  JOIN milk_production mp
    ON l.livestock_id = mp.livestock_id
 WHERE (mp.morning_liters + mp.evening_liters) > (
       SELECT AVG(morning_liters + evening_liters)
         FROM milk_production
 )
 ORDER BY daily_liters DESC;

-- 4. VIEWS Queries
SELECT * FROM vw_livestock_overview ORDER BY farm_name, tag_code;
SELECT * FROM vw_daily_milk_summary ORDER BY milking_date DESC, total_liters DESC;
SELECT * FROM vw_upcoming_health_schedule ORDER BY due_date ASC;
