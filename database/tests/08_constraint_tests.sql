/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga (20251SEN137)
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  Script      : 08_constraint_tests.sql
*/

SHOW CON_NAME;

-- Test 1: UNIQUE constraint violation on FARMS.FARM_NAME (Expected: ORA-00001)
INSERT INTO farms (farm_name, location, owner_name)
VALUES ('Nyagatare Green Pastures', 'Kigali', 'Test Owner');

-- Test 2: UNIQUE constraint violation on LIVESTOCK.TAG_CODE (Expected: ORA-00001)
INSERT INTO livestock (farm_id, tag_code, species, gender)
VALUES (1, 'SH-COW-001', 'Cattle', 'F');

-- Test 3: FOREIGN KEY violation on LIVESTOCK.FARM_ID (Expected: ORA-02291)
INSERT INTO livestock (farm_id, tag_code, species, gender)
VALUES (99999, 'SH-TEST-999', 'Cattle', 'M');

-- Test 4: CHECK constraint violation on LIVESTOCK.GENDER (Expected: ORA-02290)
INSERT INTO livestock (farm_id, tag_code, species, gender)
VALUES (1, 'SH-TEST-998', 'Cattle', 'UNKNOWN');

-- Test 5: CHECK constraint violation on LIVESTOCK.HEALTH_STATUS (Expected: ORA-02290)
INSERT INTO livestock (farm_id, tag_code, species, gender, health_status)
VALUES (1, 'SH-TEST-997', 'Cattle', 'F', 'INVALID_STATUS');

-- Test 6: CHECK constraint violation on VACCINATIONS.DOSE_ML <= 0 (Expected: ORA-02290)
INSERT INTO vaccinations (livestock_id, vaccine_name, dose_ml, administered_by)
VALUES (1, 'Test Vaccine', 0, 'Dr. Test');

-- Test 7: CHECK constraint violation on MILK_PRODUCTION.QUALITY_GRADE (Expected: ORA-02290)
INSERT INTO milk_production (livestock_id, milking_date, morning_liters, evening_liters, quality_grade)
VALUES (1, TRUNC(SYSDATE) + 10, 5.0, 5.0, 'Z');

-- Test 8: NOT NULL constraint violation on FARMS.OWNER_NAME (Expected: ORA-01400)
INSERT INTO farms (farm_name, location, owner_name)
VALUES ('Null Owner Farm', 'Huye', NULL);

ROLLBACK;
