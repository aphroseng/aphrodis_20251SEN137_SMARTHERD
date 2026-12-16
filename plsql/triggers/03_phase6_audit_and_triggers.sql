/*
  Project     : SmartHerd
  Student ID  : 20251SEN137
  Group       : Group I
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Phase       : Phase VI - Advanced Programming and Auditing
  Description : Autonomous audit logger, simple DML restriction triggers, and
                compound trigger enforcing weekday & upcoming-month holiday rules.
*/

SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;

-- 1. Autonomous transaction procedure: persists audit logs even when DML is denied/rolled back
CREATE OR REPLACE PROCEDURE prc_log_phase6_audit (
    p_table_name IN phase6_audit_log.table_name%TYPE,
    p_operation  IN phase6_audit_log.operation%TYPE,
    p_status     IN phase6_audit_log.status%TYPE,
    p_details    IN phase6_audit_log.details%TYPE
)
IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    INSERT INTO phase6_audit_log (
        db_user,
        event_ts,
        table_name,
        operation,
        status,
        details
    )
    VALUES (
        USER,
        SYSTIMESTAMP,
        UPPER(TRIM(p_table_name)),
        UPPER(TRIM(p_operation)),
        UPPER(TRIM(p_status)),
        SUBSTR(p_details, 1, 400)
    );

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END prc_log_phase6_audit;
/

-- 2. Simple Trigger A: Protects LIVESTOCK against weekday or upcoming-month holiday DML
CREATE OR REPLACE TRIGGER trg_livestock_restrict_dml
BEFORE INSERT OR UPDATE OR DELETE ON livestock
FOR EACH ROW
DECLARE
    v_op     VARCHAR2(15);
    v_reason VARCHAR2(100);
BEGIN
    IF INSERTING THEN
        v_op := 'INSERT';
    ELSIF UPDATING THEN
        v_op := 'UPDATE';
    ELSE
        v_op := 'DELETE';
    END IF;

    v_reason := fn_is_restricted_day(SYSDATE);

    IF v_reason <> 'N:ALLOWED' THEN
        prc_log_phase6_audit(
            p_table_name => 'LIVESTOCK',
            p_operation  => v_op,
            p_status     => 'DENIED',
            p_details    => 'Blocked ' || v_op || ' on LIVESTOCK (' || v_reason || ')'
        );

        RAISE_APPLICATION_ERROR(
            -20060,
            'SmartHerd Security Policy: ' || v_op ||
            ' on LIVESTOCK is not allowed on weekdays (Mon-Fri) or upcoming-month holidays [' || v_reason || '].'
        );
    END IF;

    prc_log_phase6_audit(
        p_table_name => 'LIVESTOCK',
        p_operation  => v_op,
        p_status     => 'ALLOWED',
        p_details    => 'Permitted ' || v_op || ' on LIVESTOCK (' || v_reason || ')'
    );
END trg_livestock_restrict_dml;
/

-- 3. Simple Trigger B: Protects MILK_PRODUCTION against weekday or upcoming-month holiday DML
CREATE OR REPLACE TRIGGER trg_milk_prod_restrict_dml
BEFORE INSERT OR UPDATE OR DELETE ON milk_production
FOR EACH ROW
DECLARE
    v_op     VARCHAR2(15);
    v_reason VARCHAR2(100);
BEGIN
    IF INSERTING THEN
        v_op := 'INSERT';
    ELSIF UPDATING THEN
        v_op := 'UPDATE';
    ELSE
        v_op := 'DELETE';
    END IF;

    v_reason := fn_is_restricted_day(SYSDATE);

    IF v_reason <> 'N:ALLOWED' THEN
        prc_log_phase6_audit(
            p_table_name => 'MILK_PRODUCTION',
            p_operation  => v_op,
            p_status     => 'DENIED',
            p_details    => 'Blocked ' || v_op || ' on MILK_PRODUCTION (' || v_reason || ')'
        );

        RAISE_APPLICATION_ERROR(
            -20061,
            'SmartHerd Security Policy: ' || v_op ||
            ' on MILK_PRODUCTION is not allowed on weekdays (Mon-Fri) or upcoming-month holidays [' || v_reason || '].'
        );
    END IF;

    prc_log_phase6_audit(
        p_table_name => 'MILK_PRODUCTION',
        p_operation  => v_op,
        p_status     => 'ALLOWED',
        p_details    => 'Permitted ' || v_op || ' on MILK_PRODUCTION (' || v_reason || ')'
    );
END trg_milk_prod_restrict_dml;
/

-- 4. Compound Trigger: Protects VACCINATIONS across statement & row timing points
CREATE OR REPLACE TRIGGER trg_vaccinations_compound
FOR INSERT OR UPDATE OR DELETE ON vaccinations
COMPOUND TRIGGER

    TYPE t_audit_rec IS RECORD (
        op_type VARCHAR2(15),
        info    VARCHAR2(300)
    );
    TYPE t_audit_tab IS TABLE OF t_audit_rec INDEX BY PLS_INTEGER;

    g_events  t_audit_tab;
    g_op      VARCHAR2(15);
    g_reason  VARCHAR2(100);

    BEFORE STATEMENT IS
    BEGIN
        g_events.DELETE;

        IF INSERTING THEN
            g_op := 'INSERT';
        ELSIF UPDATING THEN
            g_op := 'UPDATE';
        ELSE
            g_op := 'DELETE';
        END IF;

        g_reason := fn_is_restricted_day(SYSDATE);

        IF g_reason <> 'N:ALLOWED' THEN
            prc_log_phase6_audit(
                p_table_name => 'VACCINATIONS',
                p_operation  => g_op,
                p_status     => 'DENIED',
                p_details    => 'Statement blocked on VACCINATIONS (' || g_reason || ')'
            );

            RAISE_APPLICATION_ERROR(
                -20062,
                'SmartHerd Security Policy: ' || g_op ||
                ' on VACCINATIONS is not allowed on weekdays (Mon-Fri) or upcoming-month holidays [' || g_reason || '].'
            );
        END IF;
    END BEFORE STATEMENT;

    AFTER EACH ROW IS
        v_idx PLS_INTEGER := g_events.COUNT + 1;
        v_rec_id VARCHAR2(50);
    BEGIN
        IF INSERTING THEN
            v_rec_id := TO_CHAR(:NEW.vaccination_id);
        ELSIF UPDATING THEN
            v_rec_id := TO_CHAR(:NEW.vaccination_id);
        ELSE
            v_rec_id := TO_CHAR(:OLD.vaccination_id);
        END IF;

        g_events(v_idx).op_type := g_op;
        g_events(v_idx).info    := 'Row affected on VACCINATIONS (ID=' || NVL(v_rec_id, 'N/A') || ')';
    END AFTER EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        FOR i IN 1 .. g_events.COUNT LOOP
            prc_log_phase6_audit(
                p_table_name => 'VACCINATIONS',
                p_operation  => g_events(i).op_type,
                p_status     => 'ALLOWED',
                p_details    => g_events(i).info || ' [' || g_reason || ']'
            );
        END LOOP;
    END AFTER STATEMENT;

END trg_vaccinations_compound;
/
