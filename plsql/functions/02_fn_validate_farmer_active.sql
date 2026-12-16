-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Function : fn_validate_farmer_active
-- Purpose  : Return 'OK' / 'INACTIVE' / 'NOT_FOUND' for a farmer_code.

CREATE OR REPLACE FUNCTION fn_validate_farmer_active (
    p_farmer_code IN VARCHAR2
) RETURN VARCHAR2
IS
    lv_active farmers.active%TYPE;
BEGIN
    SELECT active INTO lv_active
      FROM farmers
     WHERE farmer_code = p_farmer_code;
    IF lv_active = 'Y' THEN
        RETURN 'OK';
    ELSE
        RETURN 'INACTIVE';
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'NOT_FOUND';
    WHEN TOO_MANY_ROWS THEN
        RAISE_APPLICATION_ERROR(-20201, 'fn_validate_farmer_active: duplicate farmer_code ' || p_farmer_code);
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20299, 'fn_validate_farmer_active error: ' || SQLERRM);
END;
/