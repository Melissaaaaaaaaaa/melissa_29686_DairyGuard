-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Run as: MELISSA_ADMIN in PDB i_29686_melissa_dairyguard_db
-- Purpose: Prove each constraint type rejects invalid data.
-- All named constraints are already created in 01_create_tables.sql.

-- ============================================================
-- 1. PRIMARY KEY violation
-- ============================================================
INSERT INTO cooperatives (coop_id, coop_code, coop_name, district, sector)
VALUES (1, 'X01', 'Duplicate PK test', 'Gasabo', 'Remera');
-- Expected: ORA-00001: unique constraint (PK_COOPERATIVES) violated

-- ============================================================
-- 2. UNIQUE violation
-- ============================================================
INSERT INTO cooperatives (coop_code, coop_name, district, sector)
VALUES ('C01', 'Duplicate code test', 'Gasabo', 'Remera');
-- Expected: ORA-00001: unique constraint (UQ_COOPERATIVES_CODE) violated

-- ============================================================
-- 3. NOT NULL violation
-- ============================================================
INSERT INTO cooperatives (coop_code, district, sector)
VALUES ('X02', 'Gasabo', 'Remera');
-- Expected: ORA-01400: cannot insert NULL into COOP_NAME

-- ============================================================
-- 4. FOREIGN KEY violation
-- ============================================================
INSERT INTO farmers (farmer_code, coop_id, active)
VALUES ('F999', 9999, 'Y');
-- Expected: ORA-02291: integrity constraint (FK_FARMERS_COOP) violated - parent key not found

-- ============================================================
-- 5. CHECK violations
-- ============================================================
-- ck_farmers_active
INSERT INTO farmers (farmer_code, coop_id, active)
VALUES ('F998', 1, 'X');
-- Expected: ORA-02290: check constraint (CK_FARMERS_ACTIVE) violated

-- ck_deliveries_session
INSERT INTO deliveries (delivery_id, delivery_date, delivery_session, farmer_id, tank_id, volume_litres)
VALUES (9999, SYSDATE, 'XX', 1, 1, 10);
-- Expected: ORA-02290: check constraint (CK_DELIVERIES_SESSION) violated

-- ck_deliveries_volume
INSERT INTO deliveries (delivery_id, delivery_date, delivery_session, farmer_id, tank_id, volume_litres)
VALUES (9998, SYSDATE, 'AM', 1, 1, 200);
-- Expected: ORA-02290: check constraint (CK_DELIVERIES_VOLUME) violated

-- ck_quality_tests_ph
INSERT INTO quality_tests (test_id, delivery_id, ph, temperature_c, taste_code, odor_code, fat_code, turbidity_code, colour_value, grade_id)
VALUES (9997, 1, 20.0, 35, 1, 0, 1, 0, 254, 1);
-- Expected: ORA-02290: check constraint (CK_QUALITY_TESTS_PH) violated

-- ck_farmer_payouts_status
INSERT INTO farmer_payouts (farmer_id, billing_month, accepted_litres, net_amount, status)
VALUES (1, '2026-01', 100, 5000, 'UNKNOWN');
-- Expected: ORA-02290: check constraint (CK_FARMER_PAYOUTS_STATUS) violated

-- ============================================================
-- 6. List all constraints with status
-- ============================================================
COL constraint_name FORMAT A30
COL constraint_type FORMAT A4
COL table_name FORMAT A18
COL status FORMAT A10
COL validated FORMAT A10

SELECT constraint_name, constraint_type, table_name, status, validated
  FROM user_constraints
 ORDER BY table_name, constraint_type, constraint_name;