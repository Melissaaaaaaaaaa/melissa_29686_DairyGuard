-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Phase VI test: INSERT on a weekend should be ALLOWED.
-- Uses pkg_phase6_ctx to simulate Saturday 2026-12-19.
-- NOTE: farmer_id 3 is the min valid farmer in the FARMERS table.

SET SERVEROUTPUT ON
SET FEEDBACK ON

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

-- Simulate Saturday
EXEC pkg_phase6_ctx.set_simulated_date(DATE '2026-12-19');
SELECT TO_CHAR(pkg_phase6_ctx.simulated_date(),'YYYY-MM-DD (DY)') AS simulated_day FROM dual;

PROMPT ============================================================
PROMPT TEST: INSERT into DELIVERIES on simulated Saturday - expect ALLOWED
PROMPT ============================================================
INSERT INTO deliveries (delivery_id, delivery_date, delivery_session, farmer_id, tank_id, volume_litres)
VALUES (9999, SYSDATE, 'AM', 3, 1, 10);

-- Verify the row was inserted
SELECT delivery_id, volume_litres
  FROM deliveries
WHERE delivery_id = 9999;

-- Cleanup
DELETE FROM deliveries WHERE delivery_id = 9999;

-- Clear simulated date
EXEC pkg_phase6_ctx.clear_simulated_date;