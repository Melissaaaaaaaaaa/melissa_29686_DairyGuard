-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Phase VI test: INSERT / UPDATE / DELETE on a weekday should be DENIED.

SET SERVEROUTPUT ON
SET FEEDBACK ON

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

-- Clear any simulated date (use real SYSDATE — which is a weekday)
EXEC pkg_phase6_ctx.clear_simulated_date;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD (DY)') AS today FROM dual;

PROMPT ============================================================
PROMPT TEST 1: INSERT into DELIVERIES on a weekday - expect BLOCKED
PROMPT ============================================================
INSERT INTO deliveries (delivery_id, delivery_date, delivery_session, farmer_id, tank_id, volume_litres)
VALUES (9999, SYSDATE, 'AM', 1, 1, 10);

PROMPT ============================================================
PROMPT TEST 2: UPDATE DELIVERIES on a weekday - expect BLOCKED
PROMPT ============================================================
UPDATE deliveries SET volume_litres = 15 WHERE delivery_id = 1;

PROMPT ============================================================
PROMPT TEST 3: DELETE from DELIVERIES on a weekday - expect BLOCKED
PROMPT ============================================================
DELETE FROM deliveries WHERE delivery_id = 1;

PROMPT ============================================================
PROMPT TEST 4: INSERT into FARMERS on a weekday - expect BLOCKED
PROMPT ============================================================
INSERT INTO farmers (farmer_code, coop_id, active) VALUES ('F_T1', 1, 'Y');

PROMPT ============================================================
PROMPT TEST 5: UPDATE QUALITY_TESTS on a weekday - expect BLOCKED
PROMPT ============================================================
UPDATE quality_tests SET ph = 6.5 WHERE test_id = 1;