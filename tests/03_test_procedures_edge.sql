-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Tests: edge-case inputs for procedures

SET SERVEROUTPUT ON
SET FEEDBACK ON

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

DECLARE
    lv_delta   NUMBER;
    lv_new_vol NUMBER;
    lv_total   NUMBER;
BEGIN
    -- EDGE 01: proc_update_tank_volume with delta exceeding available capacity
    DBMS_OUTPUT.PUT_LINE('EDGE 01: request 5000L to T01 (more than available)');
    lv_delta := 5000;
    proc_update_tank_volume('T01', lv_delta, lv_new_vol);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('RESULT: accepted_delta=' || lv_delta || ', new_volume=' || lv_new_vol);
    DBMS_OUTPUT.PUT_LINE('EXPECTED: delta capped at available, new_volume = max_capacity_l');

    -- EDGE 02: generate payouts for a month with no deliveries
    DBMS_OUTPUT.PUT_LINE('EDGE 02: monthly payouts for a month with no deliveries (2026-01) - after cleanup');
    DELETE FROM farmer_payouts WHERE billing_month = '2026-01';
    COMMIT;
    proc_generate_monthly_payouts('2026-01', lv_total);
    DBMS_OUTPUT.PUT_LINE('RESULT: total_paid=' || lv_total);
    DBMS_OUTPUT.PUT_LINE('EXPECTED: total_paid = 0 (or a positive value if 2026-01 has deliveries in the data)');

    -- Reset tank current_volume back to 0
    UPDATE cooling_tanks SET current_volume = 0 WHERE tank_code = 'T01';
    DELETE FROM farmer_payouts WHERE billing_month = '2026-01';
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Cleanup complete');
END;
/