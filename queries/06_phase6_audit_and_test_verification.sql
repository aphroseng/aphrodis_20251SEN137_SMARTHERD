/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga
  Student ID  : 20251SEN137
  Group       : Group I
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  Phase       : Phase VI - Advanced Programming and Auditing
  File        : queries/06_phase6_audit_and_test_verification.sql
  Description : Queries PHASE6_AUDIT_LOG and runs verification tests for weekday,
                weekend, and upcoming-month holiday rules.
*/

SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;

-- 1. Verify function behavior across weekday, weekend, and upcoming-month holiday
SELECT DATE '2026-12-04' AS test_date,
       TO_CHAR(DATE '2026-12-04', 'DAY') AS day_name,
       fn_is_restricted_day(DATE '2026-12-04') AS rule_result
  FROM dual
UNION ALL
SELECT DATE '2026-12-05',
       TO_CHAR(DATE '2026-12-05', 'DAY'),
       fn_is_restricted_day(DATE '2026-12-05')
  FROM dual
UNION ALL
SELECT TRUNC(ADD_MONTHS(SYSDATE, 1), 'MM') + 4,
       TO_CHAR(TRUNC(ADD_MONTHS(SYSDATE, 1), 'MM') + 4, 'DAY'),
       fn_is_restricted_day(TRUNC(ADD_MONTHS(SYSDATE, 1), 'MM') + 4)
  FROM dual;

-- 2. Test DML denial on current weekday (INSERT, UPDATE, DELETE on LIVESTOCK)
BEGIN
    INSERT INTO livestock (farm_id, tag_code, species, breed, birth_date, health_status)
    VALUES (1, 'SH-TEST-WKDAY', 'CATTLE', 'Friesian', DATE '2023-05-10', 'HEALTHY');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[DENIED INSERT] ' || SQLERRM);
END;
/

BEGIN
    UPDATE livestock
       SET health_status = 'QUARANTINED'
     WHERE tag_code = 'SH-COW-001';
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[DENIED UPDATE] ' || SQLERRM);
END;
/

BEGIN
    DELETE FROM livestock
     WHERE tag_code = 'SH-COW-001';
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[DENIED DELETE] ' || SQLERRM);
END;
/

-- 3. Audit log review (shows user, timestamp, table, operation, status, details)
SELECT audit_id,
       db_user,
       TO_CHAR(event_ts, 'YYYY-MM-DD HH24:MI:SS') AS event_time,
       table_name,
       operation,
       status,
       details
  FROM phase6_audit_log
 ORDER BY audit_id DESC;
