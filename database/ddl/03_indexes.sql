-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Run as: MELISSA_ADMIN in PDB i_29686_melissa_dairyguard_db
-- Purpose: Index every FK column + frequently searched columns + composite + function-based.
-- All indexes in DAIRYGUARD_IDX tablespace.

-- =========================
-- Foreign key indexes
-- =========================
CREATE INDEX idx_farmers_coop_id        ON farmers(coop_id)              TABLESPACE dairyguard_idx;
CREATE INDEX idx_cooling_tanks_coop_id  ON cooling_tanks(coop_id)        TABLESPACE dairyguard_idx;
CREATE INDEX idx_deliveries_farmer_id   ON deliveries(farmer_id)         TABLESPACE dairyguard_idx;
CREATE INDEX idx_deliveries_tank_id     ON deliveries(tank_id)           TABLESPACE dairyguard_idx;
CREATE INDEX idx_quality_tests_grade_id ON quality_tests(grade_id)       TABLESPACE dairyguard_idx;
CREATE INDEX idx_payouts_farmer_id      ON farmer_payouts(farmer_id)     TABLESPACE dairyguard_idx;
CREATE INDEX idx_audit_log_delivery_id  ON audit_log(delivery_id)        TABLESPACE dairyguard_idx;

-- =========================
-- Frequently searched columns
-- =========================
CREATE INDEX idx_deliveries_date        ON deliveries(delivery_date)     TABLESPACE dairyguard_idx;
CREATE INDEX idx_payouts_month          ON farmer_payouts(billing_month) TABLESPACE dairyguard_idx;
CREATE INDEX idx_audit_event_time       ON audit_log(event_time)         TABLESPACE dairyguard_idx;

-- =========================
-- Composite index
-- =========================
-- Supports: deliveries for a farmer within a date range
CREATE INDEX idx_deliveries_farmer_date ON deliveries(farmer_id, delivery_date) TABLESPACE dairyguard_idx;

-- =========================
-- Function-based index
-- =========================
-- Supports case-insensitive cooperative name lookup
CREATE INDEX idx_cooperatives_name_lower ON cooperatives(LOWER(coop_name)) TABLESPACE dairyguard_idx;