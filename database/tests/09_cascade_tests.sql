-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Run as: MELISSA_ADMIN in PDB i_29686_melissa_dairyguard_db
-- Purpose: Demonstrate all three referential delete rules (CASCADE, SET NULL, NO ACTION).

SET FEEDBACK ON

PROMPT ============================================================
PROMPT SETUP: create a temporary audit_log row for delivery_id = 1
PROMPT ============================================================
INSERT INTO audit_log (delivery_id, event_type, reason, actor_role)
VALUES (1, 'TEST', 'Cascade test - pre-delete', 'TEST_ROLE');
COMMIT;

PROMPT BEFORE DELETE - delivery 1 and its children:
SELECT 'deliveries'    AS tbl, COUNT(*) AS cnt FROM deliveries    WHERE delivery_id = 1
UNION ALL
SELECT 'quality_tests',         COUNT(*) FROM quality_tests       WHERE delivery_id = 1
UNION ALL
SELECT 'audit_log',             COUNT(*) FROM audit_log           WHERE delivery_id = 1;

PROMPT ============================================================
PROMPT TEST 1: ON DELETE CASCADE (deliveries -> quality_tests)
PROMPT ============================================================
-- Deleting delivery 1 should cascade-delete its quality_test.
DELETE FROM deliveries WHERE delivery_id = 1;
COMMIT;

PROMPT AFTER DELETE - verify quality_tests and audit_log changes:
SELECT 'deliveries'    AS tbl, COUNT(*) AS cnt FROM deliveries    WHERE delivery_id = 1
UNION ALL
SELECT 'quality_tests',         COUNT(*) FROM quality_tests       WHERE delivery_id = 1
UNION ALL
SELECT 'audit_log',             COUNT(*) FROM audit_log           WHERE delivery_id = 1;
-- Expected: deliveries = 0, quality_tests = 0 (CASCADE), audit_log = 1 but its delivery_id is now NULL (SET NULL)

PROMPT ============================================================
PROMPT TEST 2: ON DELETE SET NULL (deliveries -> audit_log)
PROMPT ============================================================
-- Verify the audit_log row survives with delivery_id = NULL
SELECT audit_id, delivery_id, event_type, reason
  FROM audit_log
 WHERE event_type = 'TEST';
-- Expected: delivery_id is NULL

PROMPT ============================================================
PROMPT TEST 3: NO ACTION (cooperatives -> farmers)
PROMPT ============================================================
-- Cooperatives has farmers referencing it. Deleting it must be rejected.
DELETE FROM cooperatives WHERE coop_code = 'C01';
-- Expected: ORA-02292: integrity constraint (FK_FARMERS_COOP) violated - child record found

PROMPT ============================================================
PROMPT CLEAN UP TEST DATA (restore delivery 1 and its quality test + audit log)
PROMPT ============================================================
DELETE FROM audit_log WHERE event_type = 'TEST';
COMMIT;

-- Restore delivery 1 and quality test 1 from staging
INSERT INTO deliveries (delivery_id, delivery_date, delivery_session, farmer_id, tank_id, volume_litres)
SELECT TO_NUMBER(s.quality_row_id),
       TO_DATE(s.delivery_date, 'YYYY-MM-DD'),
       s.delivery_session,
       f.farmer_id,
       t.tank_id,
       TO_NUMBER(s.volume_litres)
  FROM stg_operational_raw s
  JOIN farmers       f ON f.farmer_code = s.farmer_code
  JOIN cooling_tanks t ON t.tank_code   = s.tank_code
 WHERE s.quality_row_id = '1';

INSERT INTO quality_tests (test_id, delivery_id, ph, temperature_c,
                           taste_code, odor_code, fat_code, turbidity_code,
                           colour_value, grade_id)
SELECT TO_NUMBER(o.quality_row_id),
       TO_NUMBER(o.quality_row_id),
       TO_NUMBER(m.ph),
       TO_NUMBER(m.temprature),
       TO_NUMBER(m.taste),
       TO_NUMBER(m.odor),
       TO_NUMBER(m.fat),
       TO_NUMBER(m.turbidity),
       TO_NUMBER(m.colour),
       g.grade_id
  FROM stg_milk_raw        m
  JOIN stg_operational_raw o ON TO_NUMBER(o.quality_row_id) = m.stg_id
  JOIN grades              g ON g.grade_code = m.grade
 WHERE o.quality_row_id = '1';
COMMIT;

PROMPT AFTER CLEANUP - delivery 1 and quality_test 1 restored:
SELECT 'deliveries'    AS tbl, COUNT(*) AS cnt FROM deliveries    WHERE delivery_id = 1
UNION ALL
SELECT 'quality_tests',         COUNT(*) FROM quality_tests       WHERE delivery_id = 1;
-- Expected: 1 and 1 again