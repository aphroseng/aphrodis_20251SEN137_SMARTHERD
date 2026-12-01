/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga (20251SEN137)
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  Script      : 04_views.sql
*/

-- 1. Livestock Overview by Farm
CREATE OR REPLACE VIEW vw_livestock_overview AS
SELECT
    l.livestock_id,
    l.tag_code,
    l.species,
    l.breed,
    l.gender,
    l.health_status,
    l.birth_date,
    l.registered_at,
    f.farm_id,
    f.farm_name,
    f.location AS farm_location,
    f.owner_name
FROM livestock l
JOIN farms f
    ON l.farm_id = f.farm_id;

-- 2. Daily Milk Production Summary
CREATE OR REPLACE VIEW vw_daily_milk_summary AS
SELECT
    mp.production_id,
    mp.milking_date,
    f.farm_name,
    l.livestock_id,
    l.tag_code,
    mp.morning_liters,
    mp.evening_liters,
    (mp.morning_liters + mp.evening_liters) AS total_liters,
    mp.quality_grade
FROM milk_production mp
JOIN livestock l
    ON mp.livestock_id = l.livestock_id
JOIN farms f
    ON l.farm_id = f.farm_id;

-- 3. Upcoming Vet Checkups and Vaccinations
CREATE OR REPLACE VIEW vw_upcoming_health_schedule AS
SELECT
    l.livestock_id,
    l.tag_code,
    f.farm_name,
    'VET_CHECKUP' AS schedule_type,
    vr.diagnosis AS details,
    vr.vet_name AS provider_name,
    vr.next_checkup AS due_date
FROM vet_records vr
JOIN livestock l
    ON vr.livestock_id = l.livestock_id
JOIN farms f
    ON l.farm_id = f.farm_id
WHERE vr.next_checkup IS NOT NULL

UNION ALL

SELECT
    l.livestock_id,
    l.tag_code,
    f.farm_name,
    'VACCINATION_DUE' AS schedule_type,
    va.vaccine_name AS details,
    va.administered_by AS provider_name,
    va.next_due_date AS due_date
FROM vaccinations va
LEFT JOIN livestock l
    ON va.livestock_id = l.livestock_id
LEFT JOIN farms f
    ON l.farm_id = f.farm_id
WHERE va.next_due_date IS NOT NULL;