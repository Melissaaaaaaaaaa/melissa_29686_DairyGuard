-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Procedure: proc_generate_monthly_payouts
-- Purpose  : For a given billing month, compute per-farmer accepted litres (grade high/medium),
--            Grade A bonuses, and insert payout rows using an explicit cursor + BULK COLLECT + FORALL.
-- Parameters:
--   IN  : p_billing_month  ('YYYY-MM')
--   OUT : p_total_paid

CREATE OR REPLACE PROCEDURE proc_generate_monthly_payouts (
    p_billing_month IN  VARCHAR2,
    p_total_paid    OUT NUMBER
)
IS
    c_base_price        CONSTANT NUMBER := 350;
    c_grade_a_bonus_pct CONSTANT NUMBER := 0.15;

    -- Explicit cursor over farmers who delivered in the given month (3 columns only)
    CURSOR c_farmers IS
        SELECT f.farmer_id,
               NVL(SUM(CASE WHEN g.grade_code IN ('high','medium') THEN d.volume_litres ELSE 0 END), 0) AS accepted_litres,
               NVL(SUM(CASE WHEN g.grade_code = 'high'              THEN d.volume_litres ELSE 0 END), 0) AS grade_a_litres
          FROM farmers f
          JOIN deliveries d      ON d.farmer_id = f.farmer_id
          JOIN quality_tests qt  ON qt.delivery_id = d.delivery_id
          JOIN grades g          ON g.grade_id = qt.grade_id
         WHERE TO_CHAR(d.delivery_date, 'YYYY-MM') = p_billing_month
         GROUP BY f.farmer_id
         ORDER BY f.farmer_id;

    TYPE t_farmer_id IS TABLE OF farmer_payouts.farmer_id%TYPE;
    TYPE t_accepted  IS TABLE OF NUMBER;
    TYPE t_grade_a   IS TABLE OF NUMBER;
    TYPE t_bonus     IS TABLE OF NUMBER;
    TYPE t_net       IS TABLE OF NUMBER;

    lv_farmer_ids    t_farmer_id;
    lv_accepted      t_accepted;
    lv_grade_a       t_grade_a;
    lv_bonus         t_bonus;
    lv_net           t_net;
    lv_total_paid    NUMBER := 0;
BEGIN
    lv_farmer_ids := t_farmer_id();
    lv_accepted   := t_accepted();
    lv_grade_a    := t_grade_a();
    lv_bonus      := t_bonus();
    lv_net        := t_net();
    IF NOT REGEXP_LIKE(p_billing_month, '^[0-9]{4}-[0-9]{2}$') THEN
        RAISE_APPLICATION_ERROR(-20401, 'Billing month must be YYYY-MM.');
    END IF;

    -- Idempotent: delete existing payouts for this month
    DELETE FROM farmer_payouts WHERE billing_month = p_billing_month;
    COMMIT;

    OPEN c_farmers;
    LOOP
        FETCH c_farmers BULK COLLECT INTO lv_farmer_ids, lv_accepted, lv_grade_a LIMIT 500;
        EXIT WHEN lv_farmer_ids.COUNT = 0;

        FOR i IN 1 .. lv_farmer_ids.COUNT LOOP
            lv_bonus.EXTEND;
            lv_net.EXTEND;
            lv_bonus(i) := ROUND(lv_grade_a(i) * c_base_price * c_grade_a_bonus_pct, 2);
            lv_net(i)   := ROUND(lv_accepted(i) * c_base_price + lv_bonus(i), 2);
            lv_total_paid := lv_total_paid + lv_net(i);
        END LOOP;

        FORALL i IN 1 .. lv_farmer_ids.COUNT
            INSERT INTO farmer_payouts
                (farmer_id, billing_month, accepted_litres, grade_a_bonus, net_amount, status)
            VALUES
                (lv_farmer_ids(i), p_billing_month, lv_accepted(i),
                 lv_bonus(i), lv_net(i), 'PENDING');

        lv_farmer_ids.DELETE;
        lv_accepted.DELETE;
        lv_grade_a.DELETE;
        lv_bonus.DELETE;
        lv_net.DELETE;
    END LOOP;
    CLOSE c_farmers;

    COMMIT;
    p_total_paid := lv_total_paid;

EXCEPTION
    WHEN OTHERS THEN
        IF c_farmers%ISOPEN THEN CLOSE c_farmers; END IF;
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20499, 'proc_generate_monthly_payouts error: ' || SQLERRM);
END;
/