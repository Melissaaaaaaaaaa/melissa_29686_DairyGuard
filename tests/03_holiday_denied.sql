-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Phase VI test: INSERT on a public holiday should be DENIED.
-- Simulated Saturday holiday 2027-01-02.

SET SERVEROUTPUT ON
SET FEEDBACK ON

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

-- Simulate a holiday (Saturday 2027-01-02 = Day after New Year)
EXEC pkg_phase6_ctx.set_simulated_date(DATE '2027-01-02');
SELECT TO_CHAR(pkg_phase6_ctx.simulated_date(),'YYYY-MM-DD (DY)') AS simulated_day FROM dual;

PROMPT ============================================================
PROMPT TEST: INSERT into DELIVERIES on simulated holiday - expect BLOCKED
PROMPT ============================================================
INSERT INTO deliveries (delivery_id, delivery_date, delivery_session, farmer_id, tank_id, volume_litres)
VALUES (9998, SYSDATE, 'AM', 3, 1, 10);

-- Verify no row 9998
SELECT COUNT(*) AS cnt FROM deliveries WHERE delivery_id = 9998;

-- Clear simulated date
EXEC pkg_phase6_ctx.clear_simulated_date;