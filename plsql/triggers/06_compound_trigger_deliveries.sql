-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Compound trigger on DELIVERIES — fires once per statement (before) for
-- INSERT / UPDATE / DELETE. Blocks DML on weekdays or public holidays
-- per Phase VI rule. Logs ALLOWED or DENIED attempt to AUDIT_LOG.

CREATE OR REPLACE TRIGGER trg_deliveries_block_dml
FOR INSERT OR UPDATE OR DELETE ON deliveries
COMPOUND TRIGGER

    -- Per-statement check — fires once per statement (efficient for bulk DML)
    BEFORE STATEMENT IS
        lv_eff_date  DATE;
        lv_op        VARCHAR2(20);
        lv_blocked   VARCHAR2(10);
        lv_reason    VARCHAR2(200);
    BEGIN
        -- Effective date: simulated date if set (for tests), otherwise SYSDATE
        lv_eff_date := NVL(pkg_phase6_ctx.simulated_date(), SYSDATE);

        -- Which operation?
        IF INSERTING THEN
            lv_op := 'INSERT';
        ELSIF UPDATING THEN
            lv_op := 'UPDATE';
        ELSIF DELETING THEN
            lv_op := 'DELETE';
        END IF;

        -- Check via fn_is_blocked_day
        lv_blocked := fn_is_blocked_day(lv_eff_date);

        IF lv_blocked = 'BLOCKED' THEN
            lv_reason := 'DairyGuard: ' || lv_op || ' on DELIVERIES blocked on '
                         || TO_CHAR(lv_eff_date,'YYYY-MM-DD (DY)') 
                         || ' - weekday or public holiday restriction.';
            -- Log DENIED attempt (autonomous transaction - survives rollback)
            pkg_audit_helper.log_event('DELIVERIES', lv_op, 'DENIED', lv_reason);
            -- Raise clear error
            RAISE_APPLICATION_ERROR(-20500, lv_reason);
        ELSE
            -- Allowed
            pkg_audit_helper.log_event('DELIVERIES', lv_op, 'ALLOWED',
                'Operation ' || lv_op || ' on DELIVERIES allowed on '
                || TO_CHAR(lv_eff_date,'YYYY-MM-DD (DY)'));
        END IF;
    END BEFORE STATEMENT;

END trg_deliveries_block_dml;
/