-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Simple trigger on FARMER_PAYOUTS - blocks DML on weekday/holiday.
-- Logs both DENIED and ALLOWED attempts.

CREATE OR REPLACE TRIGGER trg_farmer_payouts_block_dml
BEFORE INSERT OR UPDATE OR DELETE ON farmer_payouts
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
        lv_reason := 'DairyGuard: ' || lv_op || ' on FARMER_PAYOUTS blocked on '
                    || TO_CHAR(lv_eff_date,'YYYY-MM-DD (DY)')
                    || ' - weekday or public holiday restriction.';
        pkg_audit_helper.log_event('FARMER_PAYOUTS', lv_op, 'DENIED', lv_reason);
        RAISE_APPLICATION_ERROR(-20506, lv_reason);
    ELSE
        pkg_audit_helper.log_event('FARMER_PAYOUTS', lv_op, 'ALLOWED',
            'Operation ' || lv_op || ' on FARMER_PAYOUTS allowed on '
            || TO_CHAR(lv_eff_date,'YYYY-MM-DD (DY)'));
    END IF;
END trg_farmer_payouts_block_dml;
/