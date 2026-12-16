/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga (20251SEN137)
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  Tablespace  : SMARTHERD_DATA
  Script      : 01_create_tables.sql
*/

-- 1. FARMS


DROP TABLE audit_log PURGE;
DROP TABLE milk_production PURGE;
DROP TABLE vaccinations PURGE;
DROP TABLE vet_records PURGE;
DROP TABLE livestock PURGE;
DROP TABLE farms PURGE;
CREATE TABLE farms (
    farm_id     NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    farm_name   VARCHAR2(120) NOT NULL,
    location    VARCHAR2(150) NOT NULL,
    owner_name  VARCHAR2(120) NOT NULL,
    created_at  TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
) TABLESPACE smartherd_data;

-- 2. LIVESTOCK
CREATE TABLE livestock (
    livestock_id  NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    farm_id       NUMBER(10) NOT NULL,
    tag_code      VARCHAR2(40) NOT NULL,
    species       VARCHAR2(50) NOT NULL,
    breed         VARCHAR2(60),
    birth_date    DATE,
    gender        VARCHAR2(10) NOT NULL,
    health_status VARCHAR2(30) DEFAULT 'HEALTHY' NOT NULL,
    registered_at TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
) TABLESPACE smartherd_data;

-- 3. VET_RECORDS
CREATE TABLE vet_records (
    record_id    NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    livestock_id NUMBER(10) NOT NULL,
    visit_date   DATE DEFAULT SYSDATE NOT NULL,
    diagnosis    VARCHAR2(250) NOT NULL,
    treatment    VARCHAR2(250),
    vet_name     VARCHAR2(120) NOT NULL,
    next_checkup DATE
) TABLESPACE smartherd_data;

-- 4. VACCINATIONS
CREATE TABLE vaccinations (
    vaccination_id  NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    livestock_id    NUMBER(10),
    vaccine_name    VARCHAR2(120) NOT NULL,
    dose_ml         NUMBER(8,2) NOT NULL,
    date_given      DATE DEFAULT SYSDATE NOT NULL,
    next_due_date   DATE,
    administered_by VARCHAR2(120) NOT NULL
) TABLESPACE smartherd_data;

-- 5. MILK_PRODUCTION
CREATE TABLE milk_production (
    production_id  NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    livestock_id   NUMBER(10) NOT NULL,
    milking_date   DATE DEFAULT SYSDATE NOT NULL,
    morning_liters NUMBER(8,2) DEFAULT 0 NOT NULL,
    evening_liters NUMBER(8,2) DEFAULT 0 NOT NULL,
    quality_grade  VARCHAR2(10) DEFAULT 'A' NOT NULL
) TABLESPACE smartherd_data;

-- 6. AUDIT_LOG
CREATE TABLE audit_log (
    audit_id   NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    table_name VARCHAR2(60) NOT NULL,
    record_id  NUMBER(10) NOT NULL,
    old_status VARCHAR2(60),
    new_status VARCHAR2(60),
    changed_by VARCHAR2(100) DEFAULT USER NOT NULL,
    changed_at TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
) TABLESPACE smartherd_data;










SELECT table_name, tablespace_name
  FROM user_tables
 ORDER BY table_name;