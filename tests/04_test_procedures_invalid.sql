-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Tests: invalid inputs for procedures — each must raise a user-readable error

SET SERVEROUTPUT ON
SET FEEDBACK ON

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

DECLARE
    lv_id    NUMBER;
    lv_grade VARCHAR2(10);
    lv_delta NUMBER;
    lv_new   NUMBER;
BEGIN
    -- INVALID 01: pH 3.0 → e_contaminated_milk (ORA-20001)
    BEGIN
        DBMS_OUTPUT.PUT_LINE('INVALID 01: pH 3.0 - expect ORA-20001');
        proc_record_delivery('F001','T01',20, 3.0, 35, 1,1,1,1, 255, 'AM', lv_id, lv_grade);
    EXCEPTION WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('RESULT: ' || SQLERRM);
    END;

    -- INVALID 02: temperature 90 → e_contaminated_milk (ORA-20001)
    BEGIN
        DBMS_OUTPUT.PUT_LINE('INVALID 02: temp 90 - expect ORA-20001');
        proc_record_delivery('F001','T01',20, 6.6, 90, 1,1,1,1, 255, 'AM', lv_id, lv_grade);
    EXCEPTION WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('RESULT: ' || SQLERRM);
    END;

    -- INVALID 03: unknown farmer → ORA-20010
    BEGIN
        DBMS_OUTPUT.PUT_LINE('INVALID 03: unknown farmer F999 - expect ORA-20010');
        proc_record_delivery('F999','T01',20, 6.6, 35, 1,1,1,1, 255, 'AM', lv_id, lv_grade);
    EXCEPTION WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('RESULT: ' || SQLERRM);
    END;

    -- INVALID 04: volume exceeding tank available capacity → ORA-20003
    BEGIN
        DBMS_OUTPUT.PUT_LINE('INVALID 04: volume 5000 to T01 - expect ORA-20003');
        proc_record_delivery('F001','T01', 5000, 6.6, 35, 1,1,1,1, 255, 'AM', lv_id, lv_grade);
    EXCEPTION WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('RESULT: ' || SQLERRM);
    END;

    -- INVALID 05: unknown tank → ORA-20301
    BEGIN
        DBMS_OUTPUT.PUT_LINE('INVALID 05: unknown tank T999 - expect ORA-20301');
        proc_record_delivery('F001','T999', 20, 6.6, 35, 1,1,1,1, 255, 'AM', lv_id, lv_grade);
    EXCEPTION WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('RESULT: ' || SQLERRM);
    END;

    -- INVALID 06: negative delta litres in tank update
    BEGIN
        DBMS_OUTPUT.PUT_LINE('INVALID 06: negative delta - expect ORA-20020');
        lv_delta := -5;
        proc_update_tank_volume('T01', lv_delta, lv_new);
    EXCEPTION WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('RESULT: ' || SQLERRM);
    END;

    -- INVALID 07: bad billing_month format
    BEGIN
        DBMS_OUTPUT.PUT_LINE('INVALID 07: billing_month = BADFORMAT - expect ORA-20401');
        proc_generate_monthly_payouts('BADFORMAT', lv_new);
    EXCEPTION WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('RESULT: ' || SQLERRM);
    END;
END;
/