-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Purpose: Session-level simulated date override for weekend/holiday tests.
--          Normal operation uses SYSDATE; tests can set a simulated date.

CREATE OR REPLACE PACKAGE pkg_phase6_ctx AS
    PROCEDURE set_simulated_date (p_date IN DATE);
    PROCEDURE clear_simulated_date;
    FUNCTION  simulated_date RETURN DATE;
END pkg_phase6_ctx;
/

CREATE OR REPLACE PACKAGE BODY pkg_phase6_ctx AS
    g_simulated_date DATE := NULL;

    PROCEDURE set_simulated_date (p_date IN DATE) IS
    BEGIN
        g_simulated_date := p_date;
    END set_simulated_date;

    PROCEDURE clear_simulated_date IS
    BEGIN
        g_simulated_date := NULL;
    END clear_simulated_date;

    FUNCTION simulated_date RETURN DATE IS
    BEGIN
        RETURN g_simulated_date;
    END simulated_date;
END pkg_phase6_ctx;
/