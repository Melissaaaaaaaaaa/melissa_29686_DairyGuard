-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Phase VI test: low-privilege user dairy_clerk is blocked from direct DML.
-- MUST be run while connected as dairy_clerk.

SET FEEDBACK ON

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;
SELECT USER AS current_user FROM dual;

PROMPT ============================================================
PROMPT TEST 1: dairy_clerk can SELECT farmers - expect 50
PROMPT ============================================================
SELECT COUNT(*) AS farmer_count FROM farmers;

PROMPT ============================================================
PROMPT TEST 2: dairy_clerk cannot INSERT into DELIVERIES - expect ORA-01031
PROMPT ============================================================
INSERT INTO deliveries (delivery_id, delivery_date, delivery_session, farmer_id, tank_id, volume_litres)
VALUES (9999, SYSDATE, 'AM', 3, 1, 10);

PROMPT ============================================================
PROMPT TEST 3: dairy_clerk cannot UPDATE farmers - expect ORA-01031
PROMPT ============================================================
UPDATE farmers SET active = 'N' WHERE farmer_code = 'F001';

PROMPT ============================================================
PROMPT TEST 4: dairy_clerk cannot DELETE from QUALITY_TESTS - expect ORA-01031
PROMPT ============================================================
DELETE FROM quality_tests WHERE test_id = 1;