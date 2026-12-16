-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Simple trigger on COOLING_TANKS - blocks DML on weekday/holiday.
-- Logs both DENIED and ALLOWED attempts.

CREATE OR REPLACE TRIGGER trg_cooling_tanks_block_dml
BEFORE INSERT OR UPDATE OR DELETE ON cooling_tanks
FOR EACH ROW
DECLARE
    lv_eff_date  DATE;
    lv_op        VARCHAR2(20);
    lv_blocked   VARCHAR2(10);
    lv_reason    VARCHAR2(200);
BEGIN
    lv_eff_date := NVL(pkg_phase6_ctx.simulated_date(), SYSDATE);
    IF INSERTING THEN lv_op := 'INSERT';
    ELSIF UPDATING THEN lv_op := 'UPDATE';
    ELSIF DELETING THEN lv_op := 'DELETE';
    END IF;

    lv_blocked := fn_is_blocked_day(lv_eff_date);
    IF lv_blocked = 'BLOCKED' THEN
        lv_reason := 'DairyGuard: ' || lv_op || ' on COOLING_TANKS blocked on '
                    || TO_CHAR(lv_eff_date,'YYYY-MM-DD (DY)')
                    || ' - weekday or public holiday restriction.';
        pkg_audit_helper.log_event('COOLING_TANKS', lv_op, 'DENIED', lv_reason);
        RAISE_APPLICATION_ERROR(-20503, lv_reason);
    ELSE
        pkg_audit_helper.log_event('COOLING_TANKS', lv_op, 'ALLOWED',
            'Operation ' || lv_op || ' on COOLING_TANKS allowed on '
            || TO_CHAR(lv_eff_date,'YYYY-MM-DD (DY)'));
    END IF;
END trg_cooling_tanks_block_dml;
/