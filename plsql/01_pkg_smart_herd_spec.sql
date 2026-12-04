/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga
  Student ID  : 20251SEN137
  Group       : Group I
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  File        : plsql/packages/01_pkg_smart_herd_spec.sql
  Description : Package specification grouping SmartHerd constants, functions, and procedures.
*/

CREATE OR REPLACE PACKAGE pkg_smart_herd AS
    -- Configurable business constants (avoids hardcoded magic numbers)
    c_grade_a_min_liters   CONSTANT NUMBER      := 18;
    c_grade_b_min_liters   CONSTANT NUMBER      := 12;
    c_min_vaccine_dose_ml  CONSTANT NUMBER      := 0.5;
    c_max_vaccine_dose_ml  CONSTANT NUMBER      := 25.0;
    c_default_booster_days CONSTANT PLS_INTEGER := 120;

    -- Functions
    FUNCTION fn_get_livestock_id (
        p_tag_code IN livestock.tag_code%TYPE
    ) RETURN livestock.livestock_id%TYPE;

    FUNCTION fn_total_milk_yield (
        p_livestock_id IN milk_production.livestock_id%TYPE,
        p_start_date   IN milk_production.milking_date%TYPE DEFAULT NULL,
        p_end_date     IN milk_production.milking_date%TYPE DEFAULT NULL
    ) RETURN NUMBER;

    FUNCTION fn_is_valid_dose (
        p_dose_ml IN vaccinations.dose_ml%TYPE
    ) RETURN VARCHAR2;

    FUNCTION fn_farm_herd_count (
        p_farm_id       IN farms.farm_id%TYPE,
        p_health_status IN livestock.health_status%TYPE DEFAULT NULL
    ) RETURN NUMBER;

    -- Procedures
    PROCEDURE prc_record_milk (
        p_tag_code       IN     livestock.tag_code%TYPE,
        p_milking_date   IN     milk_production.milking_date%TYPE,
        p_morning_liters IN     milk_production.morning_liters%TYPE,
        p_evening_liters IN OUT milk_production.evening_liters%TYPE,
        p_total_liters   OUT    NUMBER,
        p_status_msg     OUT    VARCHAR2
    );

    PROCEDURE prc_update_health_status (
        p_tag_code   IN     livestock.tag_code%TYPE,
        p_new_status IN OUT livestock.health_status%TYPE,
        p_old_status OUT    livestock.health_status%TYPE,
        p_audit_msg  OUT    VARCHAR2
    );

    PROCEDURE prc_record_vaccination (
        p_tag_code       IN     livestock.tag_code%TYPE,
        p_vaccine_name   IN     vaccinations.vaccine_name%TYPE,
        p_dose_ml        IN OUT vaccinations.dose_ml%TYPE,
        p_administered   IN     vaccinations.administered_by%TYPE,
        p_next_due_date  OUT    vaccinations.next_due_date%TYPE,
        p_confirmation   OUT    VARCHAR2
    );

    PROCEDURE prc_bulk_quarantine_audit (
        p_target_status IN     livestock.health_status%TYPE DEFAULT 'QUARANTINED',
        p_processed_cnt IN OUT PLS_INTEGER,
        p_summary_msg   OUT    VARCHAR2
    );
END pkg_smart_herd;
/