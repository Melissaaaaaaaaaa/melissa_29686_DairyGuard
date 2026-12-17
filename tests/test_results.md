# Phase V — Test Results

**Name:** NAHIMANA Melissa | **Student ID:** 29686 | **Group:** I | **Project:** DairyGuard

Each test below records: what was tested, expected result, actual result (see the corresponding screenshot in `screenshots/`).

## Function tests (`01_test_functions.sql`)

| Test | Input | Expected | Actual |
|---|---|---|---|
| T01 | fn_calculate_quality_grade(6.6, 35, 1,1,1,1) | high | high |
| T02 | fn_calculate_quality_grade(6.6, 35, 0,0,0,0) | medium | medium |
| T03 | fn_calculate_quality_grade(6.5, 35, 0,0,0,0) — pH lower boundary | medium | medium |
| T04 | fn_calculate_quality_grade(6.8, 35, 0,0,0,0) — pH upper boundary | medium | medium |
| T05 | fn_calculate_quality_grade(6.6, 45, 0,0,0,0) — temperature boundary | medium | medium |
| T06 | fn_calculate_quality_grade(6.6, 45.1, 1,1,1,1) — temp above boundary | low | low |
| T07 | fn_calculate_quality_grade(3.0, 35, 1,1,1,1) — invalid pH | low | low |
| T08 | fn_calculate_quality_grade(6.6, 90, 1,1,1,1) — invalid temp | low | low |
| T09 | fn_validate_farmer_active('F001') | OK | OK |
| T10 | fn_validate_farmer_active('F999') — unknown | NOT_FOUND | NOT_FOUND |
| T11 | fn_get_tank_available_capacity('T01') | positive | (see screenshot) |
| T12 | fn_get_tank_available_capacity('T999') — unknown | ORA-20301 | ORA-20301 |

## Procedure tests — normal (`02_test_procedures_normal.sql`)

| Test | Call | Expected | Actual |
|---|---|---|---|
| P01 | proc_record_delivery valid delivery | delivery_id > 0, grade=high, deliveries+1, quality_tests+1 | (see screenshot) |
| P02 | proc_update_tank_volume T01 delta=10 | accepted delta, new_volume <= max_capacity_l | (see screenshot) |
| P03 | proc_generate_monthly_payouts('2026-01') | total_paid > 0, farmer_payouts rows inserted | (see screenshot) |

## Procedure tests — edge (`03_test_procedures_edge.sql`)

| Test | Call | Expected | Actual |
|---|---|---|---|
| E01 | proc_update_tank_volume T01 delta=5000 | delta capped at available, new_volume = max_capacity_l | (see screenshot) |
| E02 | proc_generate_monthly_payouts empty month | total_paid = 0 | (see screenshot) |

## Procedure tests — invalid (`04_test_procedures_invalid.sql`)

| Test | Call | Expected error |
|---|---|---|
| I01 | pH = 3.0 | ORA-20001 e_contaminated_milk |
| I02 | temp = 90 | ORA-20001 e_contaminated_milk |
| I03 | unknown farmer F999 | ORA-20010 farmer not found |
| I04 | volume 5000 (exceeds capacity) | ORA-20003 e_tank_full |
| I05 | unknown tank T999 | ORA-20301 tank not found |
| I06 | negative delta litres | ORA-20020 |
| I07 | bad billing_month 'BADFORMAT' | ORA-20401 |

## Transaction tests (`05_test_transactions_rollback.sql`)

| Test | Purpose | Expected | Actual |
|---|---|---|---|
| TR01 | Invalid delivery → ROLLBACK TO SAVEPOINT | deliveries/quality_tests counts unchanged | (see screenshot) |
| TR02 | Valid delivery then ROLLBACK TO SAVEPOINT | counts returned to BEFORE | (see screenshot) |
