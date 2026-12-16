/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga (20251SEN137)
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  Script      : 02_constraints.sql
*/

-- 1. PRIMARY KEYS (pk_<table>)
ALTER TABLE farms ADD CONSTRAINT pk_farms PRIMARY KEY (farm_id);
ALTER TABLE livestock ADD CONSTRAINT pk_livestock PRIMARY KEY (livestock_id);
ALTER TABLE vet_records ADD CONSTRAINT pk_vet_records PRIMARY KEY (record_id);
ALTER TABLE vaccinations ADD CONSTRAINT pk_vaccinations PRIMARY KEY (vaccination_id);
ALTER TABLE milk_production ADD CONSTRAINT pk_milk_production PRIMARY KEY (production_id);
ALTER TABLE audit_log ADD CONSTRAINT pk_audit_log PRIMARY KEY (audit_id);

-- 2. UNIQUE CONSTRAINTS (uq_<table>_<column(s)>)
ALTER TABLE farms ADD CONSTRAINT uq_farms_farm_name UNIQUE (farm_name);
ALTER TABLE livestock ADD CONSTRAINT uq_livestock_tag_code UNIQUE (tag_code);
ALTER TABLE milk_production ADD CONSTRAINT uq_milk_prod_animal_date
    UNIQUE (livestock_id, milking_date);

-- 3. FOREIGN KEYS & DELETE RULES (fk_<child>_<parent>)
-- FARMS -> LIVESTOCK: NO ACTION (default in Oracle when ON DELETE is omitted)
ALTER TABLE livestock ADD CONSTRAINT fk_livestock_farms
    FOREIGN KEY (farm_id) REFERENCES farms (farm_id);

-- LIVESTOCK -> VET_RECORDS: ON DELETE CASCADE
ALTER TABLE vet_records ADD CONSTRAINT fk_vet_records_livestock
    FOREIGN KEY (livestock_id) REFERENCES livestock (livestock_id)
    ON DELETE CASCADE;

-- LIVESTOCK -> VACCINATIONS: ON DELETE SET NULL
ALTER TABLE vaccinations ADD CONSTRAINT fk_vaccinations_livestock
    FOREIGN KEY (livestock_id) REFERENCES livestock (livestock_id)
    ON DELETE SET NULL;

-- LIVESTOCK -> MILK_PRODUCTION: NO ACTION
ALTER TABLE milk_production ADD CONSTRAINT fk_milk_prod_livestock
    FOREIGN KEY (livestock_id) REFERENCES livestock (livestock_id);

-- 4. CHECK CONSTRAINTS (ck_<table>_<rule>)
ALTER TABLE livestock ADD CONSTRAINT ck_livestock_gender
    CHECK (gender IN ('M', 'F'));

ALTER TABLE livestock ADD CONSTRAINT ck_livestock_health_status
    CHECK (health_status IN ('HEALTHY', 'SICK', 'QUARANTINED', 'DECEASED', 'SOLD'));

ALTER TABLE vet_records ADD CONSTRAINT ck_vet_records_next_checkup
    CHECK (next_checkup IS NULL OR next_checkup >= visit_date);

ALTER TABLE vaccinations ADD CONSTRAINT ck_vaccinations_dose_ml
    CHECK (dose_ml > 0);

ALTER TABLE vaccinations ADD CONSTRAINT ck_vaccinations_next_due
    CHECK (next_due_date IS NULL OR next_due_date >= date_given);

ALTER TABLE milk_production ADD CONSTRAINT ck_milk_prod_morning_liters
    CHECK (morning_liters >= 0);

ALTER TABLE milk_production ADD CONSTRAINT ck_milk_prod_evening_liters
    CHECK (evening_liters >= 0);

ALTER TABLE milk_production ADD CONSTRAINT ck_milk_prod_quality_grade
    CHECK (quality_grade IN ('A', 'B', 'C'));