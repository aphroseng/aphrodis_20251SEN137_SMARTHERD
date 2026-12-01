/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga (20251SEN137)
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  Script      : 02_seed_staging_data.sql
*/

-- Staging Farms
INSERT INTO stg_farms (farm_name, location, owner_name)
VALUES ('Nyagatare Green Pastures', 'Nyagatare, Eastern Province', 'Aphrodis Senga');

INSERT INTO stg_farms (farm_name, location, owner_name)
VALUES ('Musanze Dairy Valley', 'Musanze, Northern Province', 'Jean d''Amour Mukiza');

-- Staging Livestock (includes raw values to normalize into M/F and valid health_status)
INSERT INTO stg_livestock (farm_name, tag_code, species, breed, birth_date, gender, health_status)
VALUES ('Nyagatare Green Pastures', 'SH-COW-001', 'Cattle', 'Friesian', DATE '2022-03-15', 'FEMALE', 'HEALTHY');

INSERT INTO stg_livestock (farm_name, tag_code, species, breed, birth_date, gender, health_status)
VALUES ('Nyagatare Green Pastures', 'SH-COW-002', 'Cattle', 'Jersey', DATE '2023-01-10', 'F', 'HEALTHY');

INSERT INTO stg_livestock (farm_name, tag_code, species, breed, birth_date, gender, health_status)
VALUES ('Musanze Dairy Valley', 'SH-COW-003', 'Cattle', 'Ayrshire', DATE '2021-07-22', 'FEMALE', 'QUARANTINE');

INSERT INTO stg_livestock (farm_name, tag_code, species, breed, birth_date, gender, health_status)
VALUES ('Musanze Dairy Valley', 'SH-BULL-004', 'Cattle', 'Friesian', DATE '2022-11-05', 'MALE', 'HEALTHY');

-- Staging Milk Production
INSERT INTO stg_milk_production (tag_code, milking_date, morning_liters, evening_liters, quality_grade)
VALUES ('SH-COW-001', TRUNC(SYSDATE), 12.50, 10.00, 'A');

INSERT INTO stg_milk_production (tag_code, milking_date, morning_liters, evening_liters, quality_grade)
VALUES ('SH-COW-002', TRUNC(SYSDATE), 9.00, 8.50, 'A');

INSERT INTO stg_milk_production (tag_code, milking_date, morning_liters, evening_liters, quality_grade)
VALUES ('SH-COW-003', TRUNC(SYSDATE), 6.00, 5.50, 'B');

COMMIT;