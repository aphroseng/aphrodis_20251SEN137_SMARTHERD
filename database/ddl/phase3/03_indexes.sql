/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga (20251SEN137)
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  Tablespace  : SMARTHERD_IDX
  Script      : 03_indexes.sql
*/

-- 1. Foreign Key & Join Lookup Indexes
CREATE INDEX idx_livestock_farm_id
    ON livestock (farm_id)
    TABLESPACE smartherd_idx;

CREATE INDEX idx_vet_records_livestock_id
    ON vet_records (livestock_id)
    TABLESPACE smartherd_idx;

CREATE INDEX idx_vaccinations_livestock_id
    ON vaccinations (livestock_id)
    TABLESPACE smartherd_idx;

CREATE INDEX idx_milk_prod_livestock_id
    ON milk_production (livestock_id)
    TABLESPACE smartherd_idx;

-- 2. Operational & Reporting Filter Indexes
CREATE INDEX idx_livestock_health_status
    ON livestock (health_status)
    TABLESPACE smartherd_idx;

CREATE INDEX idx_vet_records_visit_date
    ON vet_records (visit_date)
    TABLESPACE smartherd_idx;

CREATE INDEX idx_vaccinations_next_due
    ON vaccinations (next_due_date)
    TABLESPACE smartherd_idx;

CREATE INDEX idx_milk_prod_milking_date
    ON milk_production (milking_date)
    TABLESPACE smartherd_idx;

CREATE INDEX idx_audit_log_table_record
    ON audit_log (table_name, record_id)
    TABLESPACE smartherd_idx;