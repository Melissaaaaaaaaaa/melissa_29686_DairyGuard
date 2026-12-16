-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Function : fn_calculate_quality_grade
-- Purpose  : Return 'high' / 'medium' / 'low' from milk pH, temperature, taste, odour, fat, turbidity.

CREATE OR REPLACE FUNCTION fn_calculate_quality_grade (
    p_ph         IN NUMBER,
    p_temp       IN NUMBER,
    p_taste      IN NUMBER,
    p_odor       IN NUMBER,
    p_fat        IN NUMBER,
    p_turbidity  IN NUMBER
) RETURN VARCHAR2
IS
    c_ph_min   CONSTANT NUMBER := 6.5;
    c_ph_max   CONSTANT NUMBER := 6.8;
    c_temp_max CONSTANT NUMBER := 45;
    lv_grade   VARCHAR2(10);
BEGIN
    IF p_ph < c_ph_min OR p_ph > c_ph_max OR p_temp > c_temp_max THEN
        RETURN 'low';
    END IF;
    IF p_taste = 1 AND p_odor = 1 AND p_fat = 1 AND p_turbidity = 1 THEN
        lv_grade := 'high';
    ELSE
        lv_grade := 'medium';
    END IF;
    RETURN lv_grade;
EXCEPTION
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20101, 'fn_calculate_quality_grade: numeric input expected.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20199, 'fn_calculate_quality_grade error: ' || SQLERRM);
END;
/