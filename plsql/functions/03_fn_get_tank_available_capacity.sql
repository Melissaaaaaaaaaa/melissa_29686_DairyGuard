-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Function : fn_get_tank_available_capacity
-- Purpose  : Return available litres in a cooling tank (max_capacity_l - current_volume).

CREATE OR REPLACE FUNCTION fn_get_tank_available_capacity (
    p_tank_code IN VARCHAR2
) RETURN NUMBER
IS
    lv_available NUMBER;
BEGIN
    SELECT (max_capacity_l - current_volume) INTO lv_available
      FROM cooling_tanks
     WHERE tank_code = p_tank_code;
    RETURN lv_available;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20301, 'fn_get_tank_available_capacity: tank_code ' || p_tank_code || ' not found.');
    WHEN TOO_MANY_ROWS THEN
        RAISE_APPLICATION_ERROR(-20302, 'fn_get_tank_available_capacity: duplicate tank_code ' || p_tank_code);
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20399, 'fn_get_tank_available_capacity error: ' || SQLERRM);
END;
/