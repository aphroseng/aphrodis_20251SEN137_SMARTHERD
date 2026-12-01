/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga (20251SEN137)
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  Script      : 09_cascade_tests.sql
*/

SHOW CON_NAME;

-- Test 1: NO ACTION on FARMS -> LIVESTOCK
-- Deleting a farm that still has livestock MUST fail (Expected: ORA-02292)
DELETE FROM farms
 WHERE farm_name = 'Nyagatare Green Pastures';

-- Test 2: ON DELETE CASCADE (LIVESTOCK -> VET_RECORDS) & ON DELETE SET NULL (LIVESTOCK -> VACCINATIONS)
-- Insert isolated test animal with both a vet record and a vaccination record
INSERT INTO livestock (farm_id, tag_code, species, breed, gender, health_status)
SELECT farm_id, 'SH-CASCADE-TEST', 'Cattle', 'Friesian', 'F', 'HEALTHY'
  FROM farms
 WHERE farm_name = 'Nyagatare Green Pastures';

INSERT INTO vet_records (livestock_id, diagnosis, treatment, vet_name)
SELECT livestock_id, 'Cascade delete test', 'Observation', 'Dr. Test Vet'
  FROM livestock
 WHERE tag_code = 'SH-CASCADE-TEST';

INSERT INTO vaccinations (livestock_id, vaccine_name, dose_ml, administered_by)
SELECT livestock_id, 'Cascade Set-Null Vaccine', 2.50, 'Dr. Test Vet'
  FROM livestock
 WHERE tag_code = 'SH-CASCADE-TEST';

-- Delete the test animal
DELETE FROM livestock
 WHERE tag_code = 'SH-CASCADE-TEST';

-- Verify VET_RECORDS row was cascaded (0 rows expected)
SELECT COUNT(*) AS remaining_vet_records
  FROM vet_records
 WHERE diagnosis = 'Cascade delete test';

-- Verify VACCINATIONS row was retained with LIVESTOCK_ID set to NULL (1 row with NULL livestock_id expected)
SELECT vaccination_id, livestock_id, vaccine_name
  FROM vaccinations
 WHERE vaccine_name = 'Cascade Set-Null Vaccine';

-- Undo all test changes so production data remains intact
ROLLBACK;
