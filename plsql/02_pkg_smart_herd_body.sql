/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga
  Student ID  : 20251SEN137
  Group       : Group I
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  File        : plsql/packages/02_pkg_smart_herd_body.sql
  Description : Package body with private helper subprogram, bulk cursor processing, and exception handling.
*/

CREATE OR REPLACE PACKAGE BODY pkg_smart_herd AS

    -- Private helper function: hidden from external callers (not in SPEC)
    FUNCTION fn_normalize_tag (
        p_raw_tag IN livestock.tag_code%TYPE
    ) RETURN livestock.tag_code%TYPE
    IS
        v_clean_tag livestock.tag_code%TYPE;
        e_empty_tag EXCEPTION;
    BEGIN
        IF p_raw_tag IS NULL OR TRIM(p_raw_tag) IS NULL THEN
            RAISE e_empty_tag;
        END IF;

        v_clean_tag := UPPER(TRIM(p_raw_tag));
        RETURN v_clean_tag;
    EXCEPTION
        WHEN e_empty_tag THEN
            RAISE_APPLICATION_ERROR(-20001, 'SmartHerd Error: Tag code cannot be empty.');
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099, 'SmartHerd Error in fn_normalize_tag: ' || SQLERRM);
    END fn_normalize_tag;

    FUNCTION fn_get_livestock_id (
        p_tag_code IN livestock.tag_code%TYPE
    ) RETURN livestock.livestock_id%TYPE
    IS
        v_tag_clean    livestock.tag_code%TYPE;
        v_livestock_id livestock.livestock_id%TYPE;
    BEGIN
        v_tag_clean := fn_normalize_tag(p_tag_code);

        SELECT livestock_id
          INTO v_livestock_id
          FROM livestock
         WHERE tag_code = v_tag_clean;

        RETURN v_livestock_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20002, 'SmartHerd Error: Livestock not found for tag ' || p_tag_code);
        WHEN TOO_MANY_ROWS THEN
            RAISE_APPLICATION_ERROR(-20003, 'SmartHerd Error: Duplicate tag code found for ' || p_tag_code);
        WHEN OTHERS THEN
            IF SQLCODE <= -20000 THEN
                RAISE;
            END IF;
            RAISE_APPLICATION_ERROR(-20099, 'SmartHerd Error in fn_get_livestock_id: ' || SQLERRM);
    END fn_get_livestock_id;

    FUNCTION fn_total_milk_yield (
        p_livestock_id IN milk_production.livestock_id%TYPE,
        p_start_date   IN milk_production.milking_date%TYPE DEFAULT NULL,
        p_end_date     IN milk_production.milking_date%TYPE DEFAULT NULL
    ) RETURN NUMBER
    IS
        v_total_liters NUMBER := 0;
        v_start_dt     milk_production.milking_date%TYPE;
        v_end_dt       milk_production.milking_date%TYPE;
        v_dummy_id     livestock.livestock_id%TYPE;
        e_invalid_rng  EXCEPTION;
    BEGIN
        IF p_livestock_id IS NULL THEN
            RAISE_APPLICATION_ERROR(-20004, 'SmartHerd Error: livestock_id is required.');
        END IF;

        SELECT livestock_id
          INTO v_dummy_id
          FROM livestock
         WHERE livestock_id = p_livestock_id;

        v_start_dt := NVL(p_start_date, DATE '1900-01-01');
        v_end_dt   := NVL(p_end_date, TRUNC(SYSDATE));

        IF v_start_dt > v_end_dt THEN
            RAISE e_invalid_rng;
        END IF;

        SELECT NVL(SUM(NVL(morning_liters, 0) + NVL(evening_liters, 0)), 0)
          INTO v_total_liters
          FROM milk_production
         WHERE livestock_id = p_livestock_id
           AND milking_date BETWEEN v_start_dt AND v_end_dt;

        RETURN ROUND(v_total_liters, 2);
    EXCEPTION
        WHEN e_invalid_rng THEN
            RAISE_APPLICATION_ERROR(-20005, 'SmartHerd Error: Start date cannot be after end date.');
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20006, 'SmartHerd Error: No livestock exists with ID ' || p_livestock_id);
        WHEN OTHERS THEN
            IF SQLCODE <= -20000 THEN
                RAISE;
            END IF;
            RAISE_APPLICATION_ERROR(-20099, 'SmartHerd Error in fn_total_milk_yield: ' || SQLERRM);
    END fn_total_milk_yield;

    FUNCTION fn_is_valid_dose (
        p_dose_ml IN vaccinations.dose_ml%TYPE
    ) RETURN VARCHAR2
    IS
        e_null_dose EXCEPTION;
    BEGIN
        IF p_dose_ml IS NULL THEN
            RAISE e_null_dose;
        END IF;

        IF p_dose_ml < c_min_vaccine_dose_ml OR p_dose_ml > c_max_vaccine_dose_ml THEN
            RETURN 'INVALID';
        END IF;

        RETURN 'VALID';
    EXCEPTION
        WHEN e_null_dose THEN
            RAISE_APPLICATION_ERROR(-20007, 'SmartHerd Error: Vaccine dose_ml cannot be NULL.');
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099, 'SmartHerd Error in fn_is_valid_dose: ' || SQLERRM);
    END fn_is_valid_dose;

    FUNCTION fn_farm_herd_count (
        p_farm_id       IN farms.farm_id%TYPE,
        p_health_status IN livestock.health_status%TYPE DEFAULT NULL
    ) RETURN NUMBER
    IS
        v_count    NUMBER := 0;
        v_farm_chk farms.farm_id%TYPE;
        v_status   livestock.health_status%TYPE;
    BEGIN
        IF p_farm_id IS NULL THEN
            RAISE_APPLICATION_ERROR(-20008, 'SmartHerd Error: farm_id is required.');
        END IF;

        SELECT farm_id
          INTO v_farm_chk
          FROM farms
         WHERE farm_id = p_farm_id;

        v_status := UPPER(TRIM(p_health_status));

        IF v_status IS NOT NULL AND v_status NOT IN ('HEALTHY', 'SICK', 'QUARANTINED') THEN
            RAISE_APPLICATION_ERROR(-20009, 'SmartHerd Error: Invalid health_status filter ' || p_health_status);
        END IF;

        SELECT COUNT(*)
          INTO v_count
          FROM livestock
         WHERE farm_id = p_farm_id
           AND (v_status IS NULL OR health_status = v_status);

        RETURN v_count;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20010, 'SmartHerd Error: Farm not found for ID ' || p_farm_id);
        WHEN OTHERS THEN
            IF SQLCODE <= -20000 THEN
                RAISE;
            END IF;
            RAISE_APPLICATION_ERROR(-20099, 'SmartHerd Error in fn_farm_herd_count: ' || SQLERRM);
    END fn_farm_herd_count;

    PROCEDURE prc_record_milk (
        p_tag_code       IN     livestock.tag_code%TYPE,
        p_milking_date   IN     milk_production.milking_date%TYPE,
        p_morning_liters IN     milk_production.morning_liters%TYPE,
        p_evening_liters IN OUT milk_production.evening_liters%TYPE,
        p_total_liters   OUT    NUMBER,
        p_status_msg     OUT    VARCHAR2
    )
    IS
        v_livestock_id livestock.livestock_id%TYPE;
        v_tag_clean    livestock.tag_code%TYPE;
        v_morning_qty  milk_production.morning_liters%TYPE;
        v_grade        milk_production.quality_grade%TYPE;
        e_invalid_qty  EXCEPTION;
        e_future_date  EXCEPTION;
    BEGIN
        IF p_morning_liters IS NULL OR p_morning_liters < 0
           OR p_evening_liters IS NULL OR p_evening_liters < 0 THEN
            RAISE e_invalid_qty;
        END IF;

        IF p_milking_date IS NULL OR p_milking_date > TRUNC(SYSDATE) THEN
            RAISE e_future_date;
        END IF;

        v_tag_clean      := fn_normalize_tag(p_tag_code);
        v_livestock_id   := fn_get_livestock_id(v_tag_clean);
        v_morning_qty    := ROUND(p_morning_liters, 2);
        p_evening_liters := ROUND(p_evening_liters, 2);
        p_total_liters   := ROUND(v_morning_qty + p_evening_liters, 2);

        v_grade := CASE
                       WHEN p_total_liters >= c_grade_a_min_liters THEN 'A'
                       WHEN p_total_liters >= c_grade_b_min_liters THEN 'B'
                       ELSE 'C'
                   END;

        INSERT INTO milk_production (
            livestock_id, milking_date, morning_liters, evening_liters, quality_grade
        )
        VALUES (
            v_livestock_id,
            TRUNC(p_milking_date),
            v_morning_qty,
            p_evening_liters,
            v_grade
        );

        p_status_msg := 'Recorded ' || p_total_liters || 'L (Grade ' || v_grade || ') for tag ' || v_tag_clean;
    EXCEPTION
        WHEN e_invalid_qty THEN
            RAISE_APPLICATION_ERROR(-20011, 'SmartHerd Error: Morning and evening milk liters must be >= 0.');
        WHEN e_future_date THEN
            RAISE_APPLICATION_ERROR(-20012, 'SmartHerd Error: Milking date cannot be NULL or in the future.');
        WHEN DUP_VAL_ON_INDEX THEN
            RAISE_APPLICATION_ERROR(-20013, 'SmartHerd Error: Milk production already recorded for this animal and date.');
        WHEN OTHERS THEN
            IF SQLCODE <= -20000 THEN
                RAISE;
            END IF;
            RAISE_APPLICATION_ERROR(-20099, 'SmartHerd Error in prc_record_milk: ' || SQLERRM);
    END prc_record_milk;

    PROCEDURE prc_update_health_status (
        p_tag_code   IN     livestock.tag_code%TYPE,
        p_new_status IN OUT livestock.health_status%TYPE,
        p_old_status OUT    livestock.health_status%TYPE,
        p_audit_msg  OUT    VARCHAR2
    )
    IS
        v_livestock_id livestock.livestock_id%TYPE;
        v_tag_clean    livestock.tag_code%TYPE;
        e_bad_status   EXCEPTION;
    BEGIN
        p_new_status := UPPER(TRIM(p_new_status));

        IF p_new_status IS NULL OR p_new_status NOT IN ('HEALTHY', 'SICK', 'QUARANTINED') THEN
            RAISE e_bad_status;
        END IF;

        v_tag_clean    := fn_normalize_tag(p_tag_code);
        v_livestock_id := fn_get_livestock_id(v_tag_clean);

        SELECT health_status
          INTO p_old_status
          FROM livestock
         WHERE livestock_id = v_livestock_id
           FOR UPDATE;

        UPDATE livestock
           SET health_status = p_new_status
         WHERE livestock_id = v_livestock_id;

        INSERT INTO audit_log (
            table_name, record_id, old_status, new_status
        )
        VALUES (
            'LIVESTOCK',
            v_livestock_id,
            p_old_status,
            p_new_status
        );

        p_audit_msg := 'Status updated for ' || v_tag_clean || ' from ' || p_old_status || ' to ' || p_new_status;
    EXCEPTION
        WHEN e_bad_status THEN
            RAISE_APPLICATION_ERROR(-20021, 'SmartHerd Error: Health status must be HEALTHY, SICK, or QUARANTINED.');
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20022, 'SmartHerd Error: Livestock record not found during status update.');
        WHEN OTHERS THEN
            IF SQLCODE <= -20000 THEN
                RAISE;
            END IF;
            RAISE_APPLICATION_ERROR(-20099, 'SmartHerd Error in prc_update_health_status: ' || SQLERRM);
    END prc_update_health_status;

    PROCEDURE prc_record_vaccination (
        p_tag_code       IN     livestock.tag_code%TYPE,
        p_vaccine_name   IN     vaccinations.vaccine_name%TYPE,
        p_dose_ml        IN OUT vaccinations.dose_ml%TYPE,
        p_administered   IN     vaccinations.administered_by%TYPE,
        p_next_due_date  OUT    vaccinations.next_due_date%TYPE,
        p_confirmation   OUT    VARCHAR2
    )
    IS
        v_livestock_id livestock.livestock_id%TYPE;
        v_tag_clean    livestock.tag_code%TYPE;
        v_dose_check   VARCHAR2(20);
        e_bad_dose     EXCEPTION;
        e_missing_info EXCEPTION;
    BEGIN
        IF p_vaccine_name IS NULL OR TRIM(p_vaccine_name) IS NULL
           OR p_administered IS NULL OR TRIM(p_administered) IS NULL THEN
            RAISE e_missing_info;
        END IF;

        v_dose_check := fn_is_valid_dose(p_dose_ml);
        IF v_dose_check <> 'VALID' THEN
            RAISE e_bad_dose;
        END IF;

        v_tag_clean     := fn_normalize_tag(p_tag_code);
        v_livestock_id  := fn_get_livestock_id(v_tag_clean);
        p_dose_ml       := ROUND(p_dose_ml, 2);
        p_next_due_date := TRUNC(SYSDATE) + c_default_booster_days;

        INSERT INTO vaccinations (
            livestock_id, vaccine_name, dose_ml, date_given, next_due_date, administered_by
        )
        VALUES (
            v_livestock_id,
            TRIM(p_vaccine_name),
            p_dose_ml,
            TRUNC(SYSDATE),
            p_next_due_date,
            TRIM(p_administered)
        );

        p_confirmation := 'Vaccinated ' || v_tag_clean || ' with ' || TRIM(p_vaccine_name)
                          || ' (' || p_dose_ml || ' ml); next due ' || TO_CHAR(p_next_due_date, 'YYYY-MM-DD');
    EXCEPTION
        WHEN e_missing_info THEN
            RAISE_APPLICATION_ERROR(-20031, 'SmartHerd Error: Vaccine name and administered_by are required.');
        WHEN e_bad_dose THEN
            RAISE_APPLICATION_ERROR(-20032, 'SmartHerd Error: Vaccine dose_ml must be between '
                                  || c_min_vaccine_dose_ml || ' and ' || c_max_vaccine_dose_ml || ' ml.');
        WHEN OTHERS THEN
            IF SQLCODE <= -20000 THEN
                RAISE;
            END IF;
            RAISE_APPLICATION_ERROR(-20099, 'SmartHerd Error in prc_record_vaccination: ' || SQLERRM);
    END prc_record_vaccination;

    PROCEDURE prc_bulk_quarantine_audit (
        p_target_status IN     livestock.health_status%TYPE DEFAULT 'QUARANTINED',
        p_processed_cnt IN OUT PLS_INTEGER,
        p_summary_msg   OUT    VARCHAR2
    )
    IS
        CURSOR cur_flagged_herd (cp_status livestock.health_status%TYPE) IS
            SELECT livestock_id, health_status
              FROM livestock
             WHERE health_status = cp_status;

        TYPE t_id_tab     IS TABLE OF livestock.livestock_id%TYPE;
        TYPE t_status_tab IS TABLE OF livestock.health_status%TYPE;

        v_ids          t_id_tab;
        v_statuses     t_status_tab;
        v_status_clean livestock.health_status%TYPE;
        e_bad_status   EXCEPTION;
    BEGIN
        v_status_clean := UPPER(TRIM(p_target_status));
        IF v_status_clean NOT IN ('QUARANTINED', 'SICK') THEN
            RAISE e_bad_status;
        END IF;

        OPEN cur_flagged_herd(v_status_clean);
        FETCH cur_flagged_herd BULK COLLECT INTO v_ids, v_statuses;
        CLOSE cur_flagged_herd;

        p_processed_cnt := NVL(p_processed_cnt, 0) + v_ids.COUNT;

        IF v_ids.COUNT > 0 THEN
            FORALL i IN 1 .. v_ids.COUNT
                INSERT INTO audit_log (
                    table_name, record_id, old_status, new_status
                )
                VALUES (
                    'LIVESTOCK_BULK_AUDIT',
                    v_ids(i),
                    v_statuses(i),
                    v_status_clean
                );
        END IF;

        COMMIT;

        p_summary_msg := 'Bulk audit completed for ' || v_status_clean
                         || ': ' || v_ids.COUNT || ' rows audited (total counter: ' || p_processed_cnt || ').';
    EXCEPTION
        WHEN e_bad_status THEN
            IF cur_flagged_herd%ISOPEN THEN
                CLOSE cur_flagged_herd;
            END IF;
            RAISE_APPLICATION_ERROR(-20041, 'SmartHerd Error: Bulk audit status must be QUARANTINED or SICK.');
        WHEN OTHERS THEN
            IF cur_flagged_herd%ISOPEN THEN
                CLOSE cur_flagged_herd;
            END IF;
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20099, 'SmartHerd Error in prc_bulk_quarantine_audit: ' || SQLERRM);
    END prc_bulk_quarantine_audit;

END pkg_smart_herd;
/