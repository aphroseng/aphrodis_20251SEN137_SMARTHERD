/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga
  Student ID  : 20251SEN137
  Group       : Group I
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  File        : plsql/procedures/01_prc_record_milk.sql
  Description : Validate and record daily milk production, returning total liters and status.
*/

CREATE OR REPLACE PROCEDURE prc_record_milk (
    p_tag_code       IN     livestock.tag_code%TYPE,
    p_milking_date   IN     milk_production.milking_date%TYPE,
    p_morning_liters IN     milk_production.morning_liters%TYPE,
    p_evening_liters IN OUT milk_production.evening_liters%TYPE,
    p_total_liters   OUT    NUMBER,
    p_status_msg     OUT    VARCHAR2
)
IS
    v_livestock_id livestock.livestock_id%TYPE;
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

    v_livestock_id   := fn_get_livestock_id(p_tag_code);
    v_morning_qty    := ROUND(p_morning_liters, 2);
    p_evening_liters := ROUND(p_evening_liters, 2);
    p_total_liters   := ROUND(v_morning_qty + p_evening_liters, 2);

    v_grade := CASE
                   WHEN p_total_liters >= 18 THEN 'A'
                   WHEN p_total_liters >= 12 THEN 'B'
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

    p_status_msg := 'Recorded ' || p_total_liters || 'L (Grade ' || v_grade || ') for tag ' || UPPER(TRIM(p_tag_code));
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
/