/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga (20251SEN137)
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  Script      : 03_load_production_data.sql
*/

-- 1. Load FARMS from staging
INSERT INTO farms (farm_name, location, owner_name)
SELECT DISTINCT
       TRIM(s.farm_name),
       TRIM(s.location),
       TRIM(s.owner_name)
  FROM stg_farms s
 WHERE NOT EXISTS (
       SELECT 1
         FROM farms f
        WHERE f.farm_name = TRIM(s.farm_name)
 );

-- 2. Load LIVESTOCK with normalized gender ('M'/'F') and health_status
INSERT INTO livestock (farm_id, tag_code, species, breed, birth_date, gender, health_status)
SELECT f.farm_id,
       TRIM(s.tag_code),
       TRIM(s.species),
       TRIM(s.breed),
       s.birth_date,
       CASE UPPER(TRIM(s.gender))
           WHEN 'MALE'   THEN 'M'
           WHEN 'M'      THEN 'M'
           WHEN 'FEMALE' THEN 'F'
           WHEN 'F'      THEN 'F'
       END AS gender,
       CASE UPPER(TRIM(s.health_status))
           WHEN 'QUARANTINE'  THEN 'QUARANTINED'
           WHEN 'QUARANTINED' THEN 'QUARANTINED'
           WHEN 'SICK'        THEN 'SICK'
           WHEN 'DECEASED'    THEN 'DECEASED'
           WHEN 'SOLD'        THEN 'SOLD'
           ELSE 'HEALTHY'
       END AS health_status
  FROM stg_livestock s
  JOIN farms f
    ON f.farm_name = TRIM(s.farm_name)
 WHERE NOT EXISTS (
       SELECT 1
         FROM livestock l
        WHERE l.tag_code = TRIM(s.tag_code)
 );

-- 3. Load initial VET_RECORDS and VACCINATIONS
INSERT INTO vet_records (livestock_id, visit_date, diagnosis, treatment, vet_name, next_checkup)
SELECT l.livestock_id,
       TRUNC(SYSDATE) - 5,
       'Routine health check and isolation review',
       'Vitamin supplement and observation',
       'Dr. Claire Uwimana',
       TRUNC(SYSDATE) + 14
  FROM livestock l
 WHERE l.tag_code = 'SH-COW-003'
   AND NOT EXISTS (
       SELECT 1
         FROM vet_records vr
        WHERE vr.livestock_id = l.livestock_id
 );

INSERT INTO vaccinations (livestock_id, vaccine_name, dose_ml, date_given, next_due_date, administered_by)
SELECT l.livestock_id,
       'Foot and Mouth Disease (FMD) Vaccine',
       5.00,
       TRUNC(SYSDATE) - 30,
       TRUNC(SYSDATE) + 150,
       'Dr. Eric Habimana'
  FROM livestock l
 WHERE l.tag_code IN ('SH-COW-001', 'SH-COW-002', 'SH-BULL-004')
   AND NOT EXISTS (
       SELECT 1
         FROM vaccinations va
        WHERE va.livestock_id = l.livestock_id
          AND va.vaccine_name = 'Foot and Mouth Disease (FMD) Vaccine'
 );

-- 4. Load MILK_PRODUCTION from staging
INSERT INTO milk_production (livestock_id, milking_date, morning_liters, evening_liters, quality_grade)
SELECT l.livestock_id,
       s.milking_date,
       s.morning_liters,
       s.evening_liters,
       UPPER(TRIM(s.quality_grade))
  FROM stg_milk_production s
  JOIN livestock l
    ON l.tag_code = TRIM(s.tag_code)
 WHERE NOT EXISTS (
       SELECT 1
         FROM milk_production mp
        WHERE mp.livestock_id = l.livestock_id
          AND mp.milking_date = s.milking_date
 );

-- 5. Log initial load in AUDIT_LOG
INSERT INTO audit_log (table_name, record_id, old_status, new_status)
SELECT 'LIVESTOCK',
       l.livestock_id,
       NULL,
       l.health_status
  FROM livestock l
 WHERE NOT EXISTS (
       SELECT 1
         FROM audit_log a
        WHERE a.table_name = 'LIVESTOCK'
          AND a.record_id = l.livestock_id
 );

COMMIT;