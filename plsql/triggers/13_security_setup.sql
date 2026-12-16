-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Purpose: Create low-privilege local user dairy_clerk + safe/vulnerable lookup procedures.

-- 1) Low-privilege LOCAL user dairy_clerk (no c## prefix — created inside the PDB)
CREATE USER dairy_clerk IDENTIFIED BY clerk;

GRANT CREATE SESSION TO dairy_clerk;

-- Read-only privileges — NO INSERT/UPDATE/DELETE grants
GRANT SELECT ON vw_delivery_quality_report TO dairy_clerk;
GRANT SELECT ON farmers TO dairy_clerk;
GRANT SELECT ON deliveries TO dairy_clerk;
GRANT SELECT ON quality_tests TO dairy_clerk;
GRANT SELECT ON farmer_payouts TO dairy_clerk;

-- 2) Vulnerable lookup procedure (concatenation — SQL injection risk)
CREATE OR REPLACE PROCEDURE proc_lookup_farmer_vulnerable (
    p_code IN VARCHAR2,
    p_result OUT SYS_REFCURSOR
)
IS
    lv_sql VARCHAR2(4000);
BEGIN
    lv_sql := 'SELECT farmer_code, coop_id, active FROM farmers WHERE farmer_code = ''' || p_code || '''';
    OPEN p_result FOR lv_sql;
END proc_lookup_farmer_vulnerable;
/

-- 3) Safe lookup procedure (bind variable — SQL injection safe)
CREATE OR REPLACE PROCEDURE proc_lookup_farmer_safe (
    p_code IN VARCHAR2,
    p_result OUT SYS_REFCURSOR
)
IS
BEGIN
    OPEN p_result FOR
        'SELECT farmer_code, coop_id, active FROM farmers WHERE farmer_code = :1'
        USING p_code;
END proc_lookup_farmer_safe;
/

-- 4) Grant EXECUTE to dairy_clerk
GRANT EXECUTE ON proc_lookup_farmer_vulnerable TO dairy_clerk;
GRANT EXECUTE ON proc_lookup_farmer_safe TO dairy_clerk;