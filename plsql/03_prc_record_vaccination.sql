/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga
  Student ID  : 20251SEN137
  Group       : Group I
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  File        : plsql/procedures/03_prc_record_vaccination.sql
  Description : Validate dose and record livestock vaccination, returning booster due date.
*/

CREATE OR REPLACE PROCEDURE prc_record_vaccination (
    p_tag_code       IN     livestock.tag_code%TYPE,
    p_vaccine_name   IN     vaccinations.vaccine_name%TYPE,
    p_dose_ml        IN OUT vaccinations.dose_ml%TYPE,
    p_administered   IN     vaccinations.administered_by%TYPE,
    p_next_due_date  OUT    vaccinations.next_due_date%TYPE,
    p_confirmation   OUT    VARCHAR2
)
IS
    v_livestock_id livestock.livestock_id%TYPE;
    v_dose_check   VARCHAR2(20);
    c_booster_days CONSTANT PLS_INTEGER := 120;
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

    v_livestock_id  := fn_get_livestock_id(p_tag_code);
    p_dose_ml       := ROUND(p_dose_ml, 2);
    p_next_due_date := TRUNC(SYSDATE) + c_booster_days;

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

    p_confirmation := 'Vaccinated ' || UPPER(TRIM(p_tag_code)) || ' with ' || TRIM(p_vaccine_name)
                      || ' (' || p_dose_ml || ' ml); next due ' || TO_CHAR(p_next_due_date, 'YYYY-MM-DD');
EXCEPTION
    WHEN e_missing_info THEN
        RAISE_APPLICATION_ERROR(-20031, 'SmartHerd Error: Vaccine name and administered_by are required.');
    WHEN e_bad_dose THEN
        RAISE_APPLICATION_ERROR(-20032, 'SmartHerd Error: Vaccine dose_ml must be between 0.5 and 25.0 ml.');
    WHEN OTHERS THEN
        IF SQLCODE <= -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(-20099, 'SmartHerd Error in prc_record_vaccination: ' || SQLERRM);
END prc_record_vaccination;
/