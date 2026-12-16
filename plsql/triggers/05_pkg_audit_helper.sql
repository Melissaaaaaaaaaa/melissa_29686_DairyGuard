-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Package : pkg_audit_helper
-- Purpose : Write audit rows that survive rollback of the outer transaction.
--           PRAGMA AUTONOMOUS_TRANSACTION - commits independently.

CREATE OR REPLACE PACKAGE pkg_audit_helper AS
    PROCEDURE log_event (
        p_table     IN VARCHAR2,
        p_operation IN VARCHAR2,
        p_result    IN VARCHAR2,
        p_reason    IN VARCHAR2
    );
END pkg_audit_helper;
/

CREATE OR REPLACE PACKAGE BODY pkg_audit_helper AS
    PROCEDURE log_event (
        p_table     IN VARCHAR2,
        p_operation IN VARCHAR2,
        p_result    IN VARCHAR2,
        p_reason    IN VARCHAR2
    ) IS
        PRAGMA AUTONOMOUS_TRANSACTION;
        lv_user VARCHAR2(100);
    BEGIN
        lv_user := SYS_CONTEXT('USERENV','SESSION_USER');

        INSERT INTO audit_log (
            event_type, reason, event_time, actor_role,
            user_name, table_name, operation, result
        ) VALUES (
            'BLOCK_RULE', p_reason, SYSTIMESTAMP, 'TRIGGER',
            lv_user, p_table, p_operation, p_result
        );
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
END pkg_audit_helper;
/