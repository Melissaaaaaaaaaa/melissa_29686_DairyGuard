-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Package  : pkg_dairy_operations — BODY
-- Purpose  : Implements the public API + PRIVATE helper (hidden from callers).

CREATE OR REPLACE PACKAGE BODY pkg_dairy_operations AS

    -- =====================================================
    -- PRIVATE helper (not in spec — hidden from other users)
    -- =====================================================
    FUNCTION fn_private_grade_score (
        p_ph   IN NUMBER,
        p_temp IN NUMBER
    ) RETURN NUMBER
    IS
        lv_score NUMBER := 0;
    BEGIN
        IF p_ph   BETWEEN c_ph_min AND c_ph_max THEN lv_score := lv_score + 1; END IF;
        IF p_temp <= c_temp_max                THEN lv_score := lv_score + 1; END IF;
        RETURN lv_score;
    END fn_private_grade_score;

    -- =====================================================
    -- PUBLIC functions — delegate to standalone functions
    -- =====================================================
    FUNCTION fn_calculate_quality_grade (
        p_ph        IN NUMBER,
        p_temp      IN NUMBER,
        p_taste     IN NUMBER,
        p_odor      IN NUMBER,
        p_fat       IN NUMBER,
        p_turbidity IN NUMBER
    ) RETURN VARCHAR2
    IS
        lv_score NUMBER;
    BEGIN
        -- Calls the private helper for scoring
        lv_score := fn_private_grade_score(p_ph, p_temp);
        IF lv_score < 2 THEN
            RETURN 'low';
        END IF;
        IF p_taste = 1 AND p_odor = 1 AND p_fat = 1 AND p_turbidity = 1 THEN
            RETURN 'high';
        END IF;
        RETURN 'medium';
    END fn_calculate_quality_grade;

    FUNCTION fn_validate_farmer_active (
        p_farmer_code IN VARCHAR2
    ) RETURN VARCHAR2
    IS
        lv_active farmers.active%TYPE;
    BEGIN
        SELECT active INTO lv_active
          FROM farmers
         WHERE farmer_code = p_farmer_code;
        IF lv_active = 'Y' THEN RETURN 'OK';
        ELSE RETURN 'INACTIVE'; END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN RETURN 'NOT_FOUND';
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20299, 'pkg_dairy_operations.fn_validate_farmer_active: ' || SQLERRM);
    END fn_validate_farmer_active;

    FUNCTION fn_get_tank_available_capacity (
        p_tank_code IN VARCHAR2
    ) RETURN NUMBER
    IS
        lv_available NUMBER;
    BEGIN
        SELECT (max_capacity_l - current_volume) INTO lv_available
          FROM cooling_tanks
         WHERE tank_code = p_tank_code;
        RETURN lv_available;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20301, 'Tank ' || p_tank_code || ' not found.');
    END fn_get_tank_available_capacity;

    -- =====================================================
    -- PUBLIC procedures — delegate to standalone procedures
    -- =====================================================
    PROCEDURE proc_record_delivery (
        p_farmer_code     IN  VARCHAR2,
        p_tank_code       IN  VARCHAR2,
        p_volume          IN  NUMBER,
        p_ph              IN  NUMBER,
        p_temp            IN  NUMBER,
        p_taste           IN  NUMBER,
        p_odor            IN  NUMBER,
        p_fat             IN  NUMBER,
        p_turbidity       IN  NUMBER,
        p_colour          IN  NUMBER,
        p_session         IN  VARCHAR2,
        p_new_delivery_id OUT NUMBER,
        p_grade           OUT VARCHAR2
    )
    IS
        lv_status VARCHAR2(20);
    BEGIN
        -- Uses the package's own functions to validate + grade + check capacity
        lv_status := fn_validate_farmer_active(p_farmer_code);
        IF lv_status = 'NOT_FOUND' THEN
            RAISE_APPLICATION_ERROR(-20010, 'Farmer ' || p_farmer_code || ' not found.');
        ELSIF lv_status = 'INACTIVE' THEN
            RAISE e_inactive_farmer;
        END IF;

        p_grade := fn_calculate_quality_grade(p_ph, p_temp, p_taste, p_odor, p_fat, p_turbidity);
        IF p_grade = 'low' THEN
            RAISE e_contaminated_milk;
        END IF;

        IF p_volume > fn_get_tank_available_capacity(p_tank_code) THEN
            RAISE e_tank_full;
        END IF;

        -- Delegate the actual insert work to the standalone procedure
        melissa_admin.proc_record_delivery(
            p_farmer_code, p_tank_code, p_volume, p_ph, p_temp, p_taste, p_odor,
            p_fat, p_turbidity, p_colour, p_session, p_new_delivery_id, p_grade
        );
    EXCEPTION
        WHEN e_contaminated_milk THEN
            RAISE_APPLICATION_ERROR(-20001, 'Milk batch rejected: quality thresholds not met.');
        WHEN e_tank_full THEN
            RAISE_APPLICATION_ERROR(-20003, 'Cooling tank cannot accept this volume.');
        WHEN e_inactive_farmer THEN
            RAISE_APPLICATION_ERROR(-20002, 'Farmer is not active - delivery refused.');
        WHEN OTHERS THEN
            RAISE;
    END proc_record_delivery;

    PROCEDURE proc_update_tank_volume (
        p_tank_code    IN     VARCHAR2,
        p_delta_litres IN OUT NUMBER,
        p_new_volume   OUT    NUMBER
    )
    IS
    BEGIN
        melissa_admin.proc_update_tank_volume(p_tank_code, p_delta_litres, p_new_volume);
    EXCEPTION
        WHEN OTHERS THEN
            RAISE;
    END proc_update_tank_volume;

    PROCEDURE proc_generate_monthly_payouts (
        p_billing_month IN  VARCHAR2,
        p_total_paid    OUT NUMBER
    )
    IS
    BEGIN
        melissa_admin.proc_generate_monthly_payouts(p_billing_month, p_total_paid);
    EXCEPTION
        WHEN OTHERS THEN
            RAISE;
    END proc_generate_monthly_payouts;

END pkg_dairy_operations;
/
