-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Tests: transaction atomicity — a failing procedure must leave data unchanged (SAVEPOINT + ROLLBACK)

SET SERVEROUTPUT ON
SET FEEDBACK ON

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

DECLARE
    lv_before_d NUMBER;
    lv_before_q NUMBER;
    lv_after_d  NUMBER;
    lv_after_q  NUMBER;
    lv_id       NUMBER;
    lv_grade    VARCHAR2(10);
BEGIN
    -- Count before
    SELECT COUNT(*) INTO lv_before_d FROM deliveries;
    SELECT COUNT(*) INTO lv_before_q FROM quality_tests;
    DBMS_OUTPUT.PUT_LINE('BEFORE: deliveries=' || lv_before_d || ', quality_tests=' || lv_before_q);

    -- Try an invalid delivery (pH 3.0) → procedure rolls back its own savepoint → rows unchanged
    BEGIN
        proc_record_delivery('F001','T01', 20, 3.0, 35, 1,1,1,1, 255, 'AM', lv_id, lv_grade);
    EXCEPTION WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('EXPECTED FAILURE: ' || SQLERRM);
    END;

    SELECT COUNT(*) INTO lv_after_d FROM deliveries;
    SELECT COUNT(*) INTO lv_after_q FROM quality_tests;
    DBMS_OUTPUT.PUT_LINE('AFTER : deliveries=' || lv_after_d || ', quality_tests=' || lv_after_q);
    IF lv_before_d = lv_after_d AND lv_before_q = lv_after_q THEN
        DBMS_OUTPUT.PUT_LINE('PROOF: transaction left data unchanged - ROLLBACK TO SAVEPOINT worked');
    ELSE
        DBMS_OUTPUT.PUT_LINE('WARNING: data changed unexpectedly');
    END IF;

    -- SAVEPOINT example: valid delivery, then deliberately rollback the whole transaction
    DBMS_OUTPUT.PUT_LINE('SAVEPOINT demonstration:');
    SAVEPOINT sp_demo;
    proc_record_delivery('F001','T01', 20, 6.6, 35, 1,1,1,1, 255, 'AM', lv_id, lv_grade);
    DBMS_OUTPUT.PUT_LINE('Inserted test delivery id=' || lv_id || ' - now ROLLBACK TO sp_demo');
    ROLLBACK TO SAVEPOINT sp_demo;

    SELECT COUNT(*) INTO lv_after_d FROM deliveries;
    SELECT COUNT(*) INTO lv_after_q FROM quality_tests;
    DBMS_OUTPUT.PUT_LINE('AFTER ROLLBACK TO SAVEPOINT: deliveries=' || lv_after_d || ', quality_tests=' || lv_after_q);
    DBMS_OUTPUT.PUT_LINE('EXPECTED: rows back to BEFORE values — transaction rolled back');
END;
/