/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga
  Student ID  : 20251SEN137
  Group       : Group I
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  File        : tests/01_phase5_plsql_test_suite.sql
  Description : Comprehensive test suite covering functions, procedures, package,
                edge cases, custom exceptions (-20001..-20099), and SAVEPOINT/ROLLBACK.
*/

SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;

PROMPT =========================================================================
PROMPT 1. CHECK COMPILATION STATUS AND ZERO ERRORS
PROMPT =========================================================================
SELECT object_name, object_type, status
  FROM user_objects
 WHERE object_type IN ('FUNCTION', 'PROCEDURE', 'PACKAGE', 'PACKAGE BODY')
 ORDER BY object_type, object_name;

SELECT name, type, line, position, text
  FROM user_errors
 ORDER BY name, sequence;


PROMPT =========================================================================
PROMPT 2. FUNCTION TESTS (LOOKUP, CALCULATION, VALIDATION, HERD COUNT)
PROMPT =========================================================================
DECLARE
    v_sample_tag  livestock.tag_code%TYPE;
    v_sample_id   livestock.livestock_id%TYPE;
    v_sample_farm farms.farm_id%TYPE;
    v_milk_total  NUMBER;
    v_dose_status VARCHAR2(20);
    v_herd_cnt    NUMBER;
BEGIN
    SELECT tag_code, livestock_id, farm_id
      INTO v_sample_tag, v_sample_id, v_sample_farm
      FROM livestock
     WHERE ROWNUM = 1;

    v_milk_total  := pkg_smart_herd.fn_total_milk_yield(v_sample_id);
    v_dose_status := pkg_smart_herd.fn_is_valid_dose(5);
    v_herd_cnt    := pkg_smart_herd.fn_farm_herd_count(v_sample_farm);

    DBMS_OUTPUT.PUT_LINE('[PASS] Tag=' || v_sample_tag || ' -> ID=' || v_sample_id);
    DBMS_OUTPUT.PUT_LINE('[PASS] Total Milk Yield=' || v_milk_total || 'L');
    DBMS_OUTPUT.PUT_LINE('[PASS] Dose 5ml status=' || v_dose_status);
    DBMS_OUTPUT.PUT_LINE('[PASS] Farm ' || v_sample_farm || ' herd count=' || v_herd_cnt);
END;
/


PROMPT =========================================================================
PROMPT 3. PROCEDURE AND SAVEPOINT/ROLLBACK TESTS (CLEAN NON-DESTRUCTIVE RUN)
PROMPT =========================================================================
SAVEPOINT sp_before_phase5_tests;

DECLARE
    v_sample_tag   livestock.tag_code%TYPE;
    v_evening_lit  milk_production.evening_liters%TYPE := 6.456;
    v_total_lit    NUMBER;
    v_milk_msg     VARCHAR2(400);

    v_new_status   livestock.health_status%TYPE := 'SICK';
    v_old_status   livestock.health_status%TYPE;
    v_audit_msg    VARCHAR2(400);

    v_dose_ml      vaccinations.dose_ml%TYPE := 4.256;
    v_next_due     vaccinations.next_due_date%TYPE;
    v_vax_msg      VARCHAR2(400);

    v_bulk_cnt     PLS_INTEGER := 0;
    v_bulk_msg     VARCHAR2(400);
BEGIN
    SELECT tag_code
      INTO v_sample_tag
      FROM livestock
     WHERE ROWNUM = 1;

    -- Test A: prc_record_milk (IN OUT evening liters normalized, OUT total & msg)
    pkg_smart_herd.prc_record_milk(
        p_tag_code       => v_sample_tag,
        p_milking_date   => DATE '2025-01-15',
        p_morning_liters => 8.5,
        p_evening_liters => v_evening_lit,
        p_total_liters   => v_total_lit,
        p_status_msg     => v_milk_msg
    );
    DBMS_OUTPUT.PUT_LINE('[PASS] ' || v_milk_msg || ' | Normalized evening=' || v_evening_lit);

    -- Test B: prc_update_health_status + AUDIT_LOG entry
    pkg_smart_herd.prc_update_health_status(
        p_tag_code   => v_sample_tag,
        p_new_status => v_new_status,
        p_old_status => v_old_status,
        p_audit_msg  => v_audit_msg
    );
    DBMS_OUTPUT.PUT_LINE('[PASS] ' || v_audit_msg);

    -- Test C: prc_record_vaccination + booster due date calculation
    pkg_smart_herd.prc_record_vaccination(
        p_tag_code      => v_sample_tag,
        p_vaccine_name  => 'FMD Booster Test',
        p_dose_ml       => v_dose_ml,
        p_administered  => 'Dr. A. Mugisha',
        p_next_due_date => v_next_due,
        p_confirmation  => v_vax_msg
    );
    DBMS_OUTPUT.PUT_LINE('[PASS] ' || v_vax_msg);

    -- Test D: prc_bulk_quarantine_audit (explicit cursor + BULK COLLECT + FORALL)
    pkg_smart_herd.prc_bulk_quarantine_audit(
        p_target_status => 'SICK',
        p_processed_cnt => v_bulk_cnt,
        p_summary_msg   => v_bulk_msg
    );
    DBMS_OUTPUT.PUT_LINE('[PASS] ' || v_bulk_msg);
END;
/

-- Rollback test changes back to savepoint so test rows stay clean
ROLLBACK TO SAVEPOINT sp_before_phase5_tests;
PROMPT [INFO] Rolled back test mutations to SAVEPOINT sp_before_phase5_tests.


PROMPT =========================================================================
PROMPT 4. NEGATIVE / EXCEPTION TESTS (-20001 .. -20099)
PROMPT =========================================================================
DECLARE
    v_dummy_id livestock.livestock_id%TYPE;
BEGIN
    -- Expect -20001 (blank tag)
    BEGIN
        v_dummy_id := pkg_smart_herd.fn_get_livestock_id('   ');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('[EXPECTED ERR] SQLCODE=' || SQLCODE || ' -> ' || SQLERRM);
    END;

    -- Expect -20002 (non-existent tag)
    BEGIN
        v_dummy_id := pkg_smart_herd.fn_get_livestock_id('NONEXISTENT-TAG-9999');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('[EXPECTED ERR] SQLCODE=' || SQLCODE || ' -> ' || SQLERRM);
    END;
END;
/