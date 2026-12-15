-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Run as: MELISSA_ADMIN in PDB i_29686_melissa_dairyguard_db
-- Purpose: Re-run constraint violation tests on loaded data to prove each constraint type rejects invalid data.

SET FEEDBACK ON

PROMPT ============================================================
PROMPT 1. PRIMARY KEY violation (update X02's PK to X01's PK)
PROMPT ============================================================
INSERT INTO cooperatives (coop_code, coop_name, district, sector)
VALUES ('ZZ1', 'PK test 1', 'Gasabo', 'Remera');
INSERT INTO cooperatives (coop_code, coop_name, district, sector)
VALUES ('ZZ2', 'PK test 2', 'Gasabo', 'Remera');

UPDATE cooperatives
   SET coop_id = (SELECT coop_id FROM cooperatives WHERE coop_code = 'ZZ1')
 WHERE coop_code = 'ZZ2';
-- Expected: ORA-00001: unique constraint (PK_COOPERATIVES) violated

DELETE FROM cooperatives WHERE coop_code IN ('ZZ1','ZZ2');
COMMIT;

PROMPT ============================================================
PROMPT 2. UNIQUE violation (duplicate coop_code)
PROMPT ============================================================
INSERT INTO cooperatives (coop_code, coop_name, district, sector)
VALUES ('C01', 'Duplicate C01', 'Gasabo', 'Remera');
-- Expected: ORA-00001: unique constraint (UQ_COOPERATIVES_CODE) violated

PROMPT ============================================================
PROMPT 3. NOT NULL violation (coop_name missing)
PROMPT ============================================================
INSERT INTO cooperatives (coop_code, district, sector)
VALUES ('ZZ3', 'Gasabo', 'Remera');
-- Expected: ORA-01400: cannot insert NULL into COOP_NAME

PROMPT ============================================================
PROMPT 4. FOREIGN KEY violation (farmer with unknown coop)
PROMPT ============================================================
INSERT INTO farmers (farmer_code, coop_id, active)
VALUES ('F9999', 9999, 'Y');
-- Expected: ORA-02291: integrity constraint (FK_FARMERS_COOP) violated

PROMPT ============================================================
PROMPT 5. CHECK violations
PROMPT ============================================================
INSERT INTO farmers (farmer_code, coop_id, active)
VALUES ('F9998', 1, 'X');
-- Expected: ORA-02290: check constraint (CK_FARMERS_ACTIVE) violated

INSERT INTO deliveries (delivery_id, delivery_date, delivery_session, farmer_id, tank_id, volume_litres)
VALUES (999999, SYSDATE, 'XX', 1, 1, 10);
-- Expected: ORA-02290: CK_DELIVERIES_SESSION violated

INSERT INTO deliveries (delivery_id, delivery_date, delivery_session, farmer_id, tank_id, volume_litres)
VALUES (999998, SYSDATE, 'AM', 1, 1, 200);
-- Expected: ORA-02290: CK_DELIVERIES_VOLUME violated

INSERT INTO quality_tests (test_id, delivery_id, ph, temperature_c, taste_code, odor_code, fat_code, turbidity_code, colour_value, grade_id)
VALUES (999997, 1, 20.0, 35, 1, 0, 1, 0, 254, 1);
-- Expected: ORA-02290: CK_QUALITY_TESTS_PH violated

INSERT INTO farmer_payouts (farmer_id, billing_month, accepted_litres, net_amount, status)
VALUES (1, '2026-01', 100, 5000, 'UNKNOWN');
-- Expected: ORA-02290: CK_FARMER_PAYOUTS_STATUS violated

PROMPT ============================================================
PROMPT 6. Constraint status after tests
PROMPT ============================================================
SELECT status, validated, COUNT(*) AS constraint_count
  FROM user_constraints
 WHERE constraint_type IN ('P','R','U','C')
 GROUP BY status, validated;