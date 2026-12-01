/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga (20251SEN137)
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  Script      : 10_validation.sql
*/

-- 1. Confirm current PDB and Schema
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       USER AS schema_name
  FROM dual;

-- 2. Verify all 6 tables and their tablespaces
SELECT table_name, tablespace_name, status
  FROM user_tables
 WHERE table_name IN ('FARMS', 'LIVESTOCK', 'VET_RECORDS', 'VACCINATIONS', 'MILK_PRODUCTION', 'AUDIT_LOG')
 ORDER BY table_name;

-- 3. Verify all constraints and delete rules
SELECT table_name, constraint_name, constraint_type, delete_rule, status
  FROM user_constraints
 WHERE table_name IN ('FARMS', 'LIVESTOCK', 'VET_RECORDS', 'VACCINATIONS', 'MILK_PRODUCTION', 'AUDIT_LOG')
 ORDER BY table_name, constraint_type, constraint_name;

-- 4. Verify indexes and tablespace placement (SMARTHERD_IDX)
SELECT index_name, table_name, tablespace_name, status
  FROM user_indexes
 WHERE table_name IN ('FARMS', 'LIVESTOCK', 'VET_RECORDS', 'VACCINATIONS', 'MILK_PRODUCTION', 'AUDIT_LOG')
 ORDER BY table_name, index_name;

-- 5. Verify row counts across all 6 tables
SELECT 'FARMS' AS table_name, COUNT(*) AS row_count FROM farms
UNION ALL
SELECT 'LIVESTOCK', COUNT(*) FROM livestock
UNION ALL
SELECT 'VET_RECORDS', COUNT(*) FROM vet_records
UNION ALL
SELECT 'VACCINATIONS', COUNT(*) FROM vaccinations
UNION ALL
SELECT 'MILK_PRODUCTION', COUNT(*) FROM milk_production
UNION ALL
SELECT 'AUDIT_LOG', COUNT(*) FROM audit_log;
