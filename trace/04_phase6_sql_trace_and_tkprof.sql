/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga
  Student ID  : 20251SEN137
  Group       : Group I
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  Phase       : Phase VI - Advanced Programming and Auditing
  File        : queries/04_phase6_sql_trace_and_tkprof.sql
  Description : Runs two distinct transactions under SQL Trace for TKPROF comparison.
*/

SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;

-- Inspect trace file directory & current session trace file path
SELECT value AS trace_dir
  FROM v$diag_info
 WHERE name = 'Diag Trace';

SELECT value AS current_trace_file
  FROM v$diag_info
 WHERE name = 'Default Trace File';

-- Enable SQL Trace with waits & bind capture for session
ALTER SESSION SET timed_statistics = TRUE;
ALTER SESSION SET sql_trace = TRUE;

-- =========================================================================
-- TRANSACTION 1: Point Lookup + Single-Animal Milk Yield Calculation
-- =========================================================================
DECLARE
    v_id    livestock.livestock_id%TYPE;
    v_total NUMBER;
BEGIN
    v_id    := pkg_smart_herd.fn_get_livestock_id('SH-COW-001');
    v_total := pkg_smart_herd.fn_total_milk_yield(v_id);
    DBMS_OUTPUT.PUT_LINE('[TX1] Livestock ID=' || v_id || ', Total Milk=' || v_total || 'L');
END;
/

-- =========================================================================
-- TRANSACTION 2: Multi-Table Aggregation + Bulk Cursor Audit (Rolled Back)
-- =========================================================================
SAVEPOINT sp_before_tx2;

DECLARE
    v_cnt PLS_INTEGER := 0;
    v_msg VARCHAR2(400);
BEGIN
    FOR r IN (
        SELECT f.farm_name,
               COUNT(l.livestock_id) AS herd_size,
               NVL(SUM(mp.morning_liters + mp.evening_liters), 0) AS total_liters
          FROM farms f
          LEFT JOIN livestock l
            ON l.farm_id = f.farm_id
          LEFT JOIN milk_production mp
            ON mp.livestock_id = l.livestock_id
         GROUP BY f.farm_name
         ORDER BY f.farm_name
    ) LOOP
        DBMS_OUTPUT.PUT_LINE('[TX2-AGG] ' || r.farm_name || ' | Herd=' || r.herd_size || ' | Milk=' || r.total_liters);
    END LOOP;

    pkg_smart_herd.prc_bulk_quarantine_audit(
        p_target_status => 'SICK',
        p_processed_cnt => v_cnt,
        p_summary_msg   => v_msg
    );
    DBMS_OUTPUT.PUT_LINE('[TX2-BULK] ' || v_msg);
END;
/

ROLLBACK TO SAVEPOINT sp_before_tx2;

-- Stop SQL Trace
ALTER SESSION SET sql_trace = FALSE;
