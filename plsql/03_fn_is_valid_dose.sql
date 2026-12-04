/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga
  Student ID  : 20251SEN137
  Group       : Group I
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  File        : plsql/functions/03_fn_is_valid_dose.sql
  Description : Validate whether a vaccine dose_ml is within safe veterinary bounds.
*/

CREATE OR REPLACE FUNCTION fn_is_valid_dose (
    p_dose_ml IN vaccinations.dose_ml%TYPE
) RETURN VARCHAR2
IS
    c_min_dose CONSTANT NUMBER := 0.5;
    c_max_dose CONSTANT NUMBER := 25.0;
    e_null_dose EXCEPTION;
BEGIN
    IF p_dose_ml IS NULL THEN
        RAISE e_null_dose;
    END IF;

    IF p_dose_ml < c_min_dose OR p_dose_ml > c_max_dose THEN
        RETURN 'INVALID';
    END IF;

    RETURN 'VALID';
EXCEPTION
    WHEN e_null_dose THEN
        RAISE_APPLICATION_ERROR(-20007, 'SmartHerd Error: Vaccine dose_ml cannot be NULL.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'SmartHerd Error in fn_is_valid_dose: ' || SQLERRM);
END fn_is_valid_dose;
/