/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga
  Student ID  : 20251SEN137
  Group       : Group I
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  File        : database/dml/05_staging_load.sql
  Description : Create text-based staging tables and load raw data without type rejections.
*/

SET SERVEROUTPUT ON;

-- Recreate staging tables cleanly (all text columns to prevent load rejection)
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE stg_milk_production PURGE';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE stg_livestock PURGE';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE stg_farms PURGE';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

CREATE TABLE stg_farms (
    raw_farm_name  VARCHAR2(200),
    raw_location   VARCHAR2(200),
    raw_owner_name VARCHAR2(200)
);

CREATE TABLE stg_livestock (
    raw_farm_name     VARCHAR2(200),
    raw_tag_code      VARCHAR2(100),
    raw_species       VARCHAR2(100),
    raw_breed         VARCHAR2(100),
    raw_birth_date    VARCHAR2(100),
    raw_gender        VARCHAR2(50),
    raw_health_status VARCHAR2(100)
);

CREATE TABLE stg_milk_production (
    raw_tag_code       VARCHAR2(100),
    raw_milking_date   VARCHAR2(100),
    raw_morning_liters VARCHAR2(100),
    raw_evening_liters VARCHAR2(100),
    raw_quality_grade  VARCHAR2(50)
);

-- Load raw farm rows (including spaces and duplicates for cleaning demo)
INSERT ALL
    INTO stg_farms VALUES ('  SmartHerd Farm 01  ', ' Nyagatare, Eastern Province ', ' Farm Manager 1 ')
    INTO stg_farms VALUES ('SmartHerd Farm 01', 'Nyagatare, Eastern Province', 'Farm Manager 1')
    INTO stg_farms VALUES ('  SmartHerd Farm 02 ', ' Musanze, Northern Province ', ' Farm Manager 2 ')
    INTO stg_farms VALUES (' SmartHerd Farm 03', ' Huye, Southern Province ', ' Farm Manager 3 ')
    INTO stg_farms VALUES ('SmartHerd Farm 04  ', ' Rwamagana, Eastern Province ', ' Farm Manager 4 ')
SELECT * FROM dual;

-- Load raw livestock rows (including mixed gender/status casing and duplicates)
INSERT ALL
    INTO stg_livestock VALUES ('SmartHerd Farm 01', ' SH-STG-0001 ', 'Cattle', 'Friesian', '2022-03-15', 'female', 'quarantine')
    INTO stg_livestock VALUES ('SmartHerd Farm 01', 'SH-STG-0001', 'Cattle', 'Friesian', '2022-03-15', 'F', 'QUARANTINED')
    INTO stg_livestock VALUES ('SmartHerd Farm 02', ' SH-STG-0002 ', 'Cattle', 'Jersey', '2021-11-20', 'male', 'sick')
    INTO stg_livestock VALUES ('SmartHerd Farm 03', ' SH-STG-0003 ', 'Cattle', 'Ayrshire', '2023-01-10', 'f', 'healthy')
    INTO stg_livestock VALUES ('SmartHerd Farm 04', ' SH-STG-0004 ', 'Cattle', 'Friesian', '2021-07-05', 'm', 'HEALTHY')
SELECT * FROM dual;

-- Load raw milk production rows (including spaces and duplicates)
INSERT ALL
    INTO stg_milk_production VALUES (' SH-STG-0001 ', '2026-11-25', ' 8.5 ', ' 7.0 ', 'a')
    INTO stg_milk_production VALUES ('SH-STG-0001', '2026-11-25', '8.5', '7.0', 'A')
    INTO stg_milk_production VALUES (' SH-STG-0002 ', '2026-11-25', ' 6.25 ', ' 5.5 ', 'b')
    INTO stg_milk_production VALUES (' SH-STG-0003 ', '2026-11-25', ' 9.0 ', ' 8.0 ', 'A')
SELECT * FROM dual;

COMMIT;

SELECT 'STG_FARMS' AS staging_table, COUNT(*) AS raw_rows FROM stg_farms
UNION ALL
SELECT 'STG_LIVESTOCK', COUNT(*) FROM stg_livestock
UNION ALL
SELECT 'STG_MILK_PRODUCTION', COUNT(*) FROM stg_milk_production;