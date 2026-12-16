-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Procedure: proc_record_delivery
-- Purpose  : Validate farmer, grade milk, check tank capacity, insert delivery + quality_test atomically.
-- Parameters:
--   IN     : p_farmer_code, p_tank_code, p_volume, p_ph, p_temp, p_taste, p_odor,
--            p_fat, p_turbidity, p_colour, p_session
--   OUT    : p_new_delivery_id, p_grade

CREATE OR REPLACE PROCEDURE proc_record_delivery (
    p_farmer_code     IN  VARCHAR2,
    p_tank_code       IN  VARCHAR2,
    p_volume          IN  NUMBER,
    p_ph              IN  NUMBER,
    p_temp            IN  NUMBER,
    p_taste           IN  NUMBER,
    p_odor            IN  NUMBER,
    p_fat             IN  NUMBER,
    p_turbidity       IN  NUMBER,
    p_colour          IN  NUMBER,
    p_session         IN  VARCHAR2,
    p_new_delivery_id OUT NUMBER,
    p_grade           OUT VARCHAR2
)
IS
    lv_farmer_status  VARCHAR2(20);
    lv_grade          VARCHAR2(10);
    lv_grade_id       grades.grade_id%TYPE;
    lv_farmer_id      farmers.farmer_id%TYPE;
    lv_tank_id        cooling_tanks.tank_id%TYPE;
    lv_available      NUMBER;
    lv_next_delivery  NUMBER;
BEGIN
    SAVEPOINT sp_record_delivery;

    -- 1) Validate farmer active
    lv_farmer_status := fn_validate_farmer_active(p_farmer_code);
    IF lv_farmer_status = 'NOT_FOUND' THEN
        RAISE_APPLICATION_ERROR(-20010, 'Farmer code ' || p_farmer_code || ' not found.');
    ELSIF lv_farmer_status = 'INACTIVE' THEN
        RAISE_APPLICATION_ERROR(-20002, 'Farmer is not active - delivery refused.');
    END IF;

    -- 2) Calculate grade
    lv_grade := fn_calculate_quality_grade(p_ph, p_temp, p_taste, p_odor, p_fat, p_turbidity);
    IF lv_grade = 'low' THEN
        RAISE_APPLICATION_ERROR(-20001, 'Milk batch rejected: quality thresholds not met.');
    END IF;

    -- 3) Check tank capacity
    lv_available := fn_get_tank_available_capacity(p_tank_code);
    IF p_volume > lv_available THEN
        RAISE_APPLICATION_ERROR(-20003, 'Cooling tank cannot accept this volume.');
    END IF;

    -- 4) Lookup IDs
    SELECT farmer_id INTO lv_farmer_id FROM farmers WHERE farmer_code = p_farmer_code;
    SELECT tank_id   INTO lv_tank_id   FROM cooling_tanks WHERE tank_code = p_tank_code;
    SELECT grade_id  INTO lv_grade_id  FROM grades WHERE grade_code = lv_grade;

    -- 5) Generate next delivery_id
    SELECT NVL(MAX(delivery_id), 0) + 1 INTO lv_next_delivery FROM deliveries;

    -- 6) Insert delivery
    INSERT INTO deliveries (delivery_id, delivery_date, delivery_session, farmer_id, tank_id, volume_litres)
    VALUES (lv_next_delivery, SYSDATE, p_session, lv_farmer_id, lv_tank_id, p_volume);

    -- 7) Insert quality test (same id = test_id)
    INSERT INTO quality_tests (test_id, delivery_id, ph, temperature_c,
                               taste_code, odor_code, fat_code, turbidity_code,
                               colour_value, grade_id)
    VALUES (lv_next_delivery, lv_next_delivery, p_ph, p_temp,
            p_taste, p_odor, p_fat, p_turbidity,
            p_colour, lv_grade_id);

    -- 8) Update tank current_volume
    UPDATE cooling_tanks
       SET current_volume = current_volume + p_volume
     WHERE tank_code = p_tank_code;

    p_new_delivery_id := lv_next_delivery;
    p_grade           := lv_grade;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO SAVEPOINT sp_record_delivery;
        RAISE;
END;
/