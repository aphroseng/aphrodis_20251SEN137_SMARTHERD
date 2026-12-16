/*
  Project     : SmartHerd
  name      : Aphrodis Senga
  Student ID  : 20251SEN137
  Group       : Group I
  Schema      : APHRODIS_ADMIN
  File        : plsql/05_phase6_security_and_sqli_test.sql
  Description : Implements least-privilege access control and SQL injection
                prevention using bind variables (:1) and parameterized queries.
*/

SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;

-- =========================================================================
-- 1. LEAST-PRIVILEGE ACCESS CONTROL (Privileges & Role Verification)
-- =========================================================================
-- If running as a privileged PDB user (e.g., SYSTEM or PDB ADMIN) to create a
-- restricted operational account with minimal privileges:
/*
BEGIN
    EXECUTE IMMEDIATE 'CREATE USER smartherd_clerk IDENTIFIED BY "SmartHerd#2026" QUOTA 0 ON USERS';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE <> -1920 THEN
            RAISE;
        END IF;
END;
/
GRANT CREATE SESSION TO smartherd_clerk;
GRANT SELECT ON APHRODIS_ADMIN.LIVESTOCK TO smartherd_clerk;
GRANT SELECT ON APHRODIS_ADMIN.HOLIDAYS TO smartherd_clerk;
GRANT EXECUTE ON APHRODIS_ADMIN.FN_IS_RESTRICTED_DAY TO smartherd_clerk;
GRANT EXECUTE ON APHRODIS_ADMIN.FN_SAFE_FIND_LIVESTOCK TO smartherd_clerk;
*/

-- Inspect current privileges granted on SmartHerd Phase VI objects
SELECT grantee,
       table_name,
       privilege
  FROM user_tab_privs
 WHERE table_name IN ('LIVESTOCK', 'MILK_PRODUCTION', 'VACCINATIONS', 'HOLIDAYS', 'PHASE6_AUDIT_LOG')
 ORDER BY grantee, table_name, privilege;

-- =========================================================================
-- 2. SQL INJECTION PREVENTION VIA BIND VARIABLES (:1 + USING)
-- =========================================================================
CREATE OR REPLACE FUNCTION fn_safe_find_livestock (
    p_tag_input IN VARCHAR2
) RETURN VARCHAR2
IS
    v_result VARCHAR2(250);
    v_sql    VARCHAR2(500);
BEGIN
    -- Uses bind variable :1 with USING instead of string concatenation (||)
    v_sql := 'SELECT tag_code || '' | '' || health_status
                FROM livestock
               WHERE tag_code = :1';

    EXECUTE IMMEDIATE v_sql
       INTO v_result
      USING UPPER(TRIM(p_tag_input));

    RETURN '[SAFE MATCH] ' || v_result;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN '[BLOCKED / NO MATCH] Input treated strictly as literal data, not SQL logic.';
    WHEN OTHERS THEN
        RETURN '[BLOCKED / ERROR] ' || SQLERRM;
END fn_safe_find_livestock;
/

-- =========================================================================
-- 3. SQL INJECTION ATTEMPT TESTS
-- =========================================================================
DECLARE
    v_tautology_payload VARCHAR2(120) := ''' OR ''1''=''1';
    v_union_payload     VARCHAR2(120) := 'SH-COW-001'' UNION SELECT ''HACKED'' FROM DUAL --';
BEGIN
    DBMS_OUTPUT.PUT_LINE('Test 1 (Tautology) : ' || fn_safe_find_livestock(v_tautology_payload));
    DBMS_OUTPUT.PUT_LINE('Test 2 (UNION/SQLi): ' || fn_safe_find_livestock(v_union_payload));
    DBMS_OUTPUT.PUT_LINE('Test 3 (Valid Tag) : ' || fn_safe_find_livestock('SH-COW-001'));
END;
/
