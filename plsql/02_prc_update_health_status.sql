/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga
  Student ID  : 20251SEN137
  Group       : Group I
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  File        : plsql/procedures/02_prc_update_health_status.sql
  Description : Update livestock health_status and write transition entry to AUDIT_LOG.
*/

CREATE OR REPLACE PROCEDURE prc_update_health_status (
    p_tag_code   IN     livestock.tag_code%TYPE,
    p_new_status IN OUT livestock.health_status%TYPE,
    p_old_status OUT    livestock.health_status%TYPE,
    p_audit_msg  OUT    VARCHAR2
)
IS
    v_livestock_id livestock.livestock_id%TYPE;
    e_bad_status   EXCEPTION;
BEGIN
    p_new_status := UPPER(TRIM(p_new_status));

    IF p_new_status IS NULL OR p_new_status NOT IN ('HEALTHY', 'SICK', 'QUARANTINED') THEN
        RAISE e_bad_status;
    END IF;

    v_livestock_id := fn_get_livestock_id(p_tag_code);

    SELECT health_status
      INTO p_old_status
      FROM livestock
     WHERE livestock_id = v_livestock_id
       FOR UPDATE;

    UPDATE livestock
       SET health_status = p_new_status
     WHERE livestock_id = v_livestock_id;

    INSERT INTO audit_log (
        table_name, record_id, old_status, new_status
    )
    VALUES (
        'LIVESTOCK',
        v_livestock_id,
        p_old_status,
        p_new_status
    );

    p_audit_msg := 'Status updated for ' || UPPER(TRIM(p_tag_code)) || ' from ' || p_old_status || ' to ' || p_new_status;
EXCEPTION
    WHEN e_bad_status THEN
        RAISE_APPLICATION_ERROR(-20021, 'SmartHerd Error: Health status must be HEALTHY, SICK, or QUARANTINED.');
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20022, 'SmartHerd Error: Livestock record not found during status update.');
    WHEN OTHERS THEN
        IF SQLCODE <= -20000 THEN
            RAISE;
        END IF;
        RAISE_APPLICATION_ERROR(-20099, 'SmartHerd Error in prc_update_health_status: ' || SQLERRM);
END prc_update_health_status;
/