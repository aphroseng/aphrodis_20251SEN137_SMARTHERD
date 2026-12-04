/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga
  Student ID  : 20251SEN137
  Group       : Group I
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  File        : plsql/functions/02_fn_total_milk_yield.sql
  Description : Calculate total milk liters for a livestock record over a date window.
*/

CREATE OR REPLACE FUNCTION fn_total_milk_yield (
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
        RAISE_APPLICATION_ERROR(-20099, 'SmartHerd Error in fn_total_milk_yield: ' || SQLERRM);
END fn_total_milk_yield;
/
