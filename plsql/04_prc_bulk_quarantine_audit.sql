/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga
  Student ID  : 20251SEN137
  Group       : Group I
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  File        : plsql/procedures/04_prc_bulk_quarantine_audit.sql
  Description : Audit QUARANTINED or SICK livestock in bulk using explicit cursor, BULK COLLECT, and FORALL.
*/

CREATE OR REPLACE PROCEDURE prc_bulk_quarantine_audit (
    p_target_status  IN     livestock.health_status%TYPE DEFAULT 'QUARANTINED',
    p_processed_cnt  IN OUT PLS_INTEGER,
    p_summary_msg    OUT    VARCHAR2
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
/