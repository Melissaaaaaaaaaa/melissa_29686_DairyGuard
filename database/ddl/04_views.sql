-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Run as: MELISSA_ADMIN in PDB i_29686_melissa_dairyguard_db
-- Purpose: 3 views — reporting join, summary GROUP BY, protected read-only view.

-- =========================
-- 1. Reporting view (multi-table join)
-- =========================
CREATE OR REPLACE VIEW vw_delivery_quality_report AS
SELECT
    d.delivery_id,
    d.delivery_date,
    d.delivery_session,
    f.farmer_code,
    co.coop_name,
    co.district,
    ct.tank_code,
    d.volume_litres,
    qt.ph,
    qt.temperature_c,
    qt.taste_code,
    qt.odor_code,
    qt.fat_code,
    qt.turbidity_code,
    qt.colour_value,
    g.grade_code,
    g.description AS grade_description
  FROM deliveries       d
  JOIN farmers          f  ON f.farmer_id = d.farmer_id
  JOIN cooperatives     co ON co.coop_id  = f.coop_id
  JOIN cooling_tanks    ct ON ct.tank_id  = d.tank_id
  JOIN quality_tests    qt ON qt.delivery_id = d.delivery_id
  JOIN grades           g  ON g.grade_id  = qt.grade_id;

-- =========================
-- 2. Summary view (GROUP BY)
-- =========================
CREATE OR REPLACE VIEW vw_district_quality_summary AS
SELECT
    co.district,
    g.grade_code,
    COUNT(*)                        AS delivery_count,
    ROUND(SUM(d.volume_litres), 1)  AS total_litres,
    ROUND(AVG(qt.ph), 2)            AS avg_ph,
    ROUND(AVG(qt.temperature_c), 2) AS avg_temp
  FROM deliveries       d
  JOIN farmers          f  ON f.farmer_id = d.farmer_id
  JOIN cooperatives     co ON co.coop_id  = f.coop_id
  JOIN quality_tests    qt ON qt.delivery_id = d.delivery_id
  JOIN grades           g  ON g.grade_id  = qt.grade_id
 GROUP BY co.district, g.grade_code;

-- =========================
-- 3. Protected view — WITH READ ONLY
-- =========================
CREATE OR REPLACE VIEW vw_farmer_payout_report AS
SELECT
    f.farmer_code,
    co.coop_name,
    fp.billing_month,
    fp.accepted_litres,
    fp.grade_a_bonus,
    fp.net_amount,
    fp.status
  FROM farmer_payouts fp
  JOIN farmers      f  ON f.farmer_id = fp.farmer_id
  JOIN cooperatives co ON co.coop_id  = f.coop_id
WITH READ ONLY;