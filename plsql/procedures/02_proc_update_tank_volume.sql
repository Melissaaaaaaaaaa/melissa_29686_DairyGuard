-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Procedure: proc_update_tank_volume
-- Purpose  : Update tank current_volume by delta_litres, capped by max capacity.
-- Parameters:
--   IN     : p_tank_code
--   IN OUT : p_delta_litres   (requested litres in, actual accepted out)
--   OUT    : p_new_volume     (final current_volume)

CREATE OR REPLACE PROCEDURE proc_update_tank_volume (
    p_tank_code    IN     VARCHAR2,
    p_delta_litres IN OUT NUMBER,
    p_new_volume   OUT    NUMBER
)
IS
    lv_max        cooling_tanks.max_capacity_l%TYPE;
    lv_current    cooling_tanks.current_volume%TYPE;
    lv_available  NUMBER;
BEGIN
    SAVEPOINT sp_update_tank;

    SELECT max_capacity_l, current_volume
      INTO lv_max, lv_current
      FROM cooling_tanks
     WHERE tank_code = p_tank_code
       FOR UPDATE;

    lv_available := lv_max - lv_current;

    IF p_delta_litres < 0 THEN
        RAISE_APPLICATION_ERROR(-20020, 'delta_litres must be positive.');
    END IF;

    IF p_delta_litres > lv_available THEN
        -- Cap at available capacity
        p_delta_litres := lv_available;
        p_new_volume   := lv_max;
    ELSE
        p_new_volume   := lv_current + p_delta_litres;
    END IF;

    UPDATE cooling_tanks
       SET current_volume = p_new_volume
     WHERE tank_code = p_tank_code;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO SAVEPOINT sp_update_tank;
        RAISE_APPLICATION_ERROR(-20301, 'Tank ' || p_tank_code || ' not found.');
    WHEN OTHERS THEN
        ROLLBACK TO SAVEPOINT sp_update_tank;
        RAISE;
END;
/