-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Tests: normal inputs for procedures

SET SERVEROUTPUT ON
SET FEEDBACK ON

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

DECLARE
    lv_new_id   NUMBER;
    lv_grade    VARCHAR2(10);
    lv_delta    NUMBER;
    lv_new_vol  NUMBER;
    lv_total    NUMBER;

    PROCEDURE show_counts(p_label VARCHAR2) IS
        lv_d NUMBER;
        lv_q NUMBER;
    BEGIN
        SELECT COUNT(*) INTO lv_d FROM deliveries;
        SELECT COUNT(*) INTO lv_q FROM quality_tests;
        DBMS_OUTPUT.PUT_LINE(p_label || ' - deliveries=' || lv_d || ', quality_tests=' || lv_q);
    END;
BEGIN
    -- TEST 01: Normal delivery via proc_record_delivery
    DBMS_OUTPUT.PUT_LINE('TEST 01: Normal delivery - active farmer, valid quality, tank has capacity');
    show_counts('BEFORE TEST 01');
    proc_record_delivery(
        p_farmer_code     => 'F001',
        p_tank_code       => 'T01',
        p_volume          => 20,
        p_ph              => 6.6,
        p_temp            => 35,
        p_taste           => 1,
        p_odor            => 1,
        p_fat             => 1,
        p_turbidity       => 1,
        p_colour          => 255,
        p_session         => 'AM',
        p_new_delivery_id => lv_new_id,
        p_grade           => lv_grade
    );
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('TEST 01 RESULT: new delivery_id=' || lv_new_id || ', grade=' || lv_grade);
    show_counts('AFTER  TEST 01');
    DBMS_OUTPUT.PUT_LINE('EXPECTED: delivery_id > 0, grade=high, deliveries+1, quality_tests+1');

    -- TEST 02: Normal tank update via proc_update_tank_volume
    DBMS_OUTPUT.PUT_LINE('TEST 02: Normal tank volume update - delta=10 on T01');
    lv_delta := 10;
    proc_update_tank_volume(
        p_tank_code    => 'T01',
        p_delta_litres => lv_delta,
        p_new_volume   => lv_new_vol
    );
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('TEST 02 RESULT: accepted_delta=' || lv_delta || ', new_volume=' || lv_new_vol);
    DBMS_OUTPUT.PUT_LINE('EXPECTED: delta accepted (or capped), new_volume <= 2000');

    -- TEST 03: Normal monthly payout generation for 2026-01
    DBMS_OUTPUT.PUT_LINE('TEST 03: Monthly payouts for 2026-01');
    proc_generate_monthly_payouts(
        p_billing_month => '2026-01',
        p_total_paid    => lv_total
    );
    DBMS_OUTPUT.PUT_LINE('TEST 03 RESULT: total_paid=' || lv_total);
    DBMS_OUTPUT.PUT_LINE('EXPECTED: total_paid > 0, farmer_payouts rows inserted for 2026-01');

    -- Cleanup: remove test delivery and its test; restore tank current_volume to 0
    DELETE FROM quality_tests WHERE delivery_id = lv_new_id;
    DELETE FROM deliveries    WHERE delivery_id = lv_new_id;
    UPDATE cooling_tanks SET current_volume = 0 WHERE tank_code = 'T01';
    DELETE FROM farmer_payouts WHERE billing_month = '2026-01';
    COMMIT;

    DBMS_OUTPUT.PUT_LINE('Cleanup complete - test data removed, tank current_volume reset to 0');
END;
/