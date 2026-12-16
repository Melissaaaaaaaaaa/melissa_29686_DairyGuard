-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Phase VI test: demonstrate SQL injection - vulnerable proc leaks data,
-- safe proc blocks it.
-- Must run as dairy_clerk (or melissa_admin).

SET SERVEROUTPUT ON

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;
SELECT USER AS current_user FROM dual;

PROMPT ============================================================
PROMPT TEST 1: VULNERABLE proc - injection should return 50 rows
PROMPT ============================================================
DECLARE
    lv_cur    SYS_REFCURSOR;
    lv_code   farmers.farmer_code%TYPE;
    lv_coop   farmers.coop_id%TYPE;
    lv_active farmers.active%TYPE;
    lv_count  NUMBER := 0;
BEGIN
    proc_lookup_farmer_vulnerable('F001'' OR ''1''=''1', lv_cur);
    LOOP
        FETCH lv_cur INTO lv_code, lv_coop, lv_active;
        EXIT WHEN lv_cur%NOTFOUND;
        lv_count := lv_count + 1;
    END LOOP;
    CLOSE lv_cur;
    DBMS_OUTPUT.PUT_LINE('VULNERABLE proc returned ' || lv_count || ' rows (INJECTION SUCCEEDED)');
END;
/

PROMPT ============================================================
PROMPT TEST 2: SAFE proc - injection should return 0 rows
PROMPT ============================================================
DECLARE
    lv_cur    SYS_REFCURSOR;
    lv_code   farmers.farmer_code%TYPE;
    lv_coop   farmers.coop_id%TYPE;
    lv_active farmers.active%TYPE;
    lv_count  NUMBER := 0;
BEGIN
    proc_lookup_farmer_safe('F001'' OR ''1''=''1', lv_cur);
    LOOP
        FETCH lv_cur INTO lv_code, lv_coop, lv_active;
        EXIT WHEN lv_cur%NOTFOUND;
        lv_count := lv_count + 1;
    END LOOP;
    CLOSE lv_cur;
    DBMS_OUTPUT.PUT_LINE('SAFE proc returned ' || lv_count || ' rows (INJECTION BLOCKED)');
END;
/

PROMPT ============================================================
PROMPT TEST 3: SAFE proc - legitimate F001 should return 1 row
PROMPT ============================================================
DECLARE
    lv_cur    SYS_REFCURSOR;
    lv_code   farmers.farmer_code%TYPE;
    lv_coop   farmers.coop_id%TYPE;
    lv_active farmers.active%TYPE;
    lv_count  NUMBER := 0;
BEGIN
    proc_lookup_farmer_safe('F001', lv_cur);
    LOOP
        FETCH lv_cur INTO lv_code, lv_coop, lv_active;
        EXIT WHEN lv_cur%NOTFOUND;
        lv_count := lv_count + 1;
        DBMS_OUTPUT.PUT_LINE('found: ' || lv_code || ' - coop ' || lv_coop || ' - active ' || lv_active);
    END LOOP;
    CLOSE lv_cur;
    DBMS_OUTPUT.PUT_LINE('SAFE proc legitimate query returned ' || lv_count || ' rows');
END;
/