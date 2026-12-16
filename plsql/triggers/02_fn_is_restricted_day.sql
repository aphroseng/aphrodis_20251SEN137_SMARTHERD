/*
  Project     : SmartHerd
  Student ID  : 20251SEN137
  Group       : Group I
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Phase       : Phase VI - Advanced Programming and Auditing
  Description : Checks whether a given date (default SYSDATE) is a weekday (Mon-Fri)
                or an active public holiday falling within the upcoming month.
*/

SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;

CREATE OR REPLACE FUNCTION fn_is_restricted_day (
    p_check_date IN DATE DEFAULT SYSDATE
) RETURN VARCHAR2
IS
    v_date            DATE := TRUNC(NVL(p_check_date, SYSDATE));
    v_day_abbr        VARCHAR2(10);
    v_upcoming_start  DATE;
    v_upcoming_end    DATE;
    v_holiday_cnt     NUMBER := 0;
BEGIN
    -- 1. Check weekday (Monday - Friday) independent of NLS language
    v_day_abbr := UPPER(TO_CHAR(v_date, 'DY', 'NLS_DATE_LANGUAGE=AMERICAN'));
    IF v_day_abbr IN ('MON', 'TUE', 'WED', 'THU', 'FRI') THEN
        RETURN 'Y:WEEKDAY';
    END IF;

    -- 2. Determine boundaries of the upcoming calendar month (handles month & year rollovers)
    v_upcoming_start := TRUNC(ADD_MONTHS(v_date, 1), 'MM');
    v_upcoming_end   := LAST_DAY(ADD_MONTHS(v_date, 1));

    -- 3. Check if v_date is an active holiday in the upcoming month
    SELECT COUNT(*)
      INTO v_holiday_cnt
      FROM holidays
     WHERE is_active = 'Y'
       AND TRUNC(holiday_date) = v_date
       AND TRUNC(holiday_date) BETWEEN v_upcoming_start AND v_upcoming_end;

    IF v_holiday_cnt > 0 THEN
        RETURN 'Y:UPCOMING_HOLIDAY';
    END IF;

    RETURN 'N:ALLOWED';
EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20050, 'SmartHerd Error in fn_is_restricted_day: ' || SQLERRM);
END fn_is_restricted_day;
/

-- Quick verification check
SELECT fn_is_restricted_day(SYSDATE) AS today_check,
       fn_is_restricted_day(DATE '2026-12-05') AS saturday_check,
       fn_is_restricted_day(TRUNC(ADD_MONTHS(SYSDATE, 1), 'MM') + 4) AS upcoming_holiday_check
  FROM dual;
