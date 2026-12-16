-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Package  : pkg_dairy_operations — SPEC
-- Purpose  : Public API for DairyGuard operations — quality, tank and payout logic.

CREATE OR REPLACE PACKAGE pkg_dairy_operations AS

    -- Constants (single source of truth for business rules)
    c_ph_min            CONSTANT NUMBER := 6.5;
    c_ph_max            CONSTANT NUMBER := 6.8;
    c_temp_max          CONSTANT NUMBER := 45;
    c_base_price        CONSTANT NUMBER := 350;
    c_grade_a_bonus_pct CONSTANT NUMBER := 0.15;

    -- User-defined exceptions
    e_contaminated_milk EXCEPTION;
    e_tank_full         EXCEPTION;
    e_inactive_farmer   EXCEPTION;

    -- Public procedures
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
    );

    PROCEDURE proc_update_tank_volume (
        p_tank_code    IN     VARCHAR2,
        p_delta_litres IN OUT NUMBER,
        p_new_volume   OUT    NUMBER
    );

    PROCEDURE proc_generate_monthly_payouts (
        p_billing_month IN  VARCHAR2,
        p_total_paid    OUT NUMBER
    );

    -- Public functions
    FUNCTION fn_calculate_quality_grade (
        p_ph        IN NUMBER,
        p_temp      IN NUMBER,
        p_taste     IN NUMBER,
        p_odor      IN NUMBER,
        p_fat       IN NUMBER,
        p_turbidity IN NUMBER
    ) RETURN VARCHAR2;

    FUNCTION fn_validate_farmer_active (
        p_farmer_code IN VARCHAR2
    ) RETURN VARCHAR2;

    FUNCTION fn_get_tank_available_capacity (
        p_tank_code IN VARCHAR2
    ) RETURN NUMBER;

END pkg_dairy_operations;
/