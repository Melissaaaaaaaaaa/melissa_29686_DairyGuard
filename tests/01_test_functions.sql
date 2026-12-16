-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Tests for functions: fn_calculate_quality_grade, fn_validate_farmer_active, fn_get_tank_available_capacity

SET SERVEROUTPUT ON
SET FEEDBACK ON

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

PROMPT ============================================================
PROMPT TEST 01 - fn_calculate_quality_grade - NORMAL (high)
PROMPT EXPECTED: high
PROMPT ============================================================
SELECT fn_calculate_quality_grade(6.6, 35, 1, 1, 1, 1) AS actual_grade FROM dual;

PROMPT TEST 02 - fn_calculate_quality_grade - NORMAL (medium)
PROMPT EXPECTED: medium
SELECT fn_calculate_quality_grade(6.6, 35, 0, 0, 0, 0) AS actual_grade FROM dual;

PROMPT TEST 03 - fn_calculate_quality_grade - EDGE (pH = 6.5, lower boundary)
PROMPT EXPECTED: medium (pH at boundary is valid; sensory all 0 ??? medium)
SELECT fn_calculate_quality_grade(6.5, 35, 0, 0, 0, 0) AS actual_grade FROM dual;

PROMPT TEST 04 - fn_calculate_quality_grade - EDGE (pH = 6.8, upper boundary)
PROMPT EXPECTED: medium
SELECT fn_calculate_quality_grade(6.8, 35, 0, 0, 0, 0) AS actual_grade FROM dual;

PROMPT TEST 05 - fn_calculate_quality_grade - EDGE (temperature = 45, boundary)
PROMPT EXPECTED: medium
SELECT fn_calculate_quality_grade(6.6, 45, 0, 0, 0, 0) AS actual_grade FROM dual;

PROMPT TEST 06 - fn_calculate_quality_grade - EDGE (temperature = 45.1, over boundary)
PROMPT EXPECTED: low
SELECT fn_calculate_quality_grade(6.6, 45.1, 1, 1, 1, 1) AS actual_grade FROM dual;

PROMPT TEST 07 - fn_calculate_quality_grade - INVALID (pH = 3, out of range)
PROMPT EXPECTED: low
SELECT fn_calculate_quality_grade(3.0, 35, 1, 1, 1, 1) AS actual_grade FROM dual;

PROMPT TEST 08 - fn_calculate_quality_grade - INVALID (temperature = 90)
PROMPT EXPECTED: low
SELECT fn_calculate_quality_grade(6.6, 90, 1, 1, 1, 1) AS actual_grade FROM dual;

PROMPT ============================================================
PROMPT TEST 09 - fn_validate_farmer_active - NORMAL (existing active farmer)
PROMPT EXPECTED: OK
PROMPT ============================================================
SELECT fn_validate_farmer_active('F001') AS actual_status FROM dual;

PROMPT TEST 10 - fn_validate_farmer_active - INVALID (unknown farmer)
PROMPT EXPECTED: NOT_FOUND
SELECT fn_validate_farmer_active('F999') AS actual_status FROM dual;

PROMPT ============================================================
PROMPT TEST 11 - fn_get_tank_available_capacity - NORMAL (T01)
PROMPT EXPECTED: positive number (max_capacity_l - current_volume)
PROMPT ============================================================
SELECT fn_get_tank_available_capacity('T01') AS available_litres FROM dual;

PROMPT TEST 12 - fn_get_tank_available_capacity - INVALID (unknown tank)
PROMPT EXPECTED: ORA-20301 tank not found
SELECT fn_get_tank_available_capacity('T999') AS available_litres FROM dual;
