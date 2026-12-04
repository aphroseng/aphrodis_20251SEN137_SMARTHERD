/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga
  Student ID  : 20251SEN137
  Group       : Group I
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  File        : plsql/functions/04_fn_farm_herd_count.sql
  Description : Count livestock on a farm (optionally filtered by health_status).
*/

CREATE OR REPLACE FUNCTION fn_farm_herd_count (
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
/