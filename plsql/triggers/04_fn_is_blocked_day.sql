-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Function : fn_is_blocked_day
-- Purpose  : Return 'BLOCKED' if the given date is a weekday (Mon-Fri) OR
--            a date present in the HOLIDAYS table.
--            Return 'ALLOWED' otherwise (weekend, not a holiday).

CREATE OR REPLACE FUNCTION fn_is_blocked_day (p_date IN DATE) RETURN VARCHAR2
IS
    lv_day_name   VARCHAR2(12);
    lv_hol_count  NUMBER;
BEGIN
    IF p_date IS NULL THEN
        RETURN 'BLOCKED';
    END IF;

    -- 1) Weekday (Mon-Fri) = blocked
    lv_day_name := TO_CHAR(p_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');
    IF lv_day_name IN ('MON','TUE','WED','THU','FRI') THEN
        RETURN 'BLOCKED';
    END IF;

    -- 2) Any date present in HOLIDAYS = blocked
    SELECT COUNT(*)
      INTO lv_hol_count
      FROM holidays
     WHERE TRUNC(holiday_date) = TRUNC(p_date);

    IF lv_hol_count > 0 THEN
        RETURN 'BLOCKED';
    END IF;

    -- 3) Weekend and not a holiday = allowed
    RETURN 'ALLOWED';

EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20600, 'fn_is_blocked_day error: ' || SQLERRM);
END;
/