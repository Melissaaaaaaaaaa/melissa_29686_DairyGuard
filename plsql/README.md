# Phase V — PL/SQL Development: Design and Testing Answers

**Name:** NAHIMANA Melissa | **Student ID:** 29686 | **Group:** I | **Project:** DairyGuard

---

## Design Questions

### 1. Which business problem does each procedure and function solve, and why should that logic live in the database rather than in the application?

- **`fn_calculate_quality_grade`** — classifies a milk batch as high (Grade A), medium (Grade B) or low (Rejected) from pH, temperature, taste, odour, fat and turbidity. The rule comes from milk-quality standards and must be applied identically at every milk collection centre. Living in the database means every client — SQL Developer, a future Power BI dashboard, a future web form — gets the same decision, and no client can bypass it.
- **`fn_validate_farmer_active`** — checks whether a farmer is registered and active. Living in the database prevents any application from recording a delivery for a non-existent or inactive farmer.
- **`fn_get_tank_available_capacity`** — returns how many litres a cooling tank can still accept. Enforcing this at the database layer prevents overfilling regardless of which tool calls the procedure.
- **`proc_record_delivery`** — records a delivery and its quality test atomically: validates the farmer, computes the grade, checks tank capacity, inserts both rows. This is the core quality-control process of DairyGuard; keeping it in PL/SQL makes the rule impossible to bypass by a direct INSERT.
- **`proc_update_tank_volume`** — updates a tank's current stored litres, capped by its maximum capacity, so tank inventory stays consistent whenever a delivery is recorded.
- **`proc_generate_monthly_payouts`** — generates one payout row per farmer per billing month, based on accepted litres and Grade A bonuses. The payout rule is a core business rule and must not be duplicated on every client machine.
- **`pkg_dairy_operations`** — groups the quality, tank and payout logic into one cohesive API: exposes the public subprograms, declares custom exceptions, and keeps the internal scoring helper private.

**Why in the database:** business rules applied at the data layer are reusable, consistent, and cannot be circumvented by any application. They also execute close to the data, so they are faster and transactional.

### 2. How will your code keep working if the data type or size of a column changes later?

The code anchors all variables to column definitions with `%TYPE` and `%ROWTYPE` instead of hard-coded types:

- `lv_active farmers.active%TYPE;`
- `lv_available NUMBER;` (computed, not anchored)
- `lr_delivery deliveries%ROWTYPE;`

If a column's type or size changes later, the PL/SQL code picks up the new type automatically without editing.

### 3. Which values in your code might change in the future, and how will you avoid writing them directly into the code?

Business thresholds are declared once as **package-level constants** in `pkg_dairy_operations`:

```sql
c_ph_min            CONSTANT NUMBER := 6.5;
c_ph_max            CONSTANT NUMBER := 6.8;
c_temp_max          CONSTANT NUMBER := 45;
c_base_price        CONSTANT NUMBER := 350;
c_grade_a_bonus_pct CONSTANT NUMBER := 0.15;
```

Changing a rule — a different pH limit, a new price per litre, a different bonus percentage — means editing one constant; every subprogram uses the new value automatically.

### 4. Which Oracle errors can each subprogram raise, and how will you turn them into messages a user can understand?

Every subprogram has an `EXCEPTION` block. Predefined errors are caught and re-raised with readable messages, and business-rule errors use **user-defined exceptions** declared in `pkg_dairy_operations`:

| User-defined exception | When raised                                   | Message seen by the user                          |
| ---------------------- | --------------------------------------------- | ------------------------------------------------- |
| `e_contaminated_milk`  | pH outside 6.5–6.8 OR temperature above 45 °C | `Milk batch rejected: quality thresholds not met` |
| `e_tank_full`          | Volume would exceed tank capacity             | `Cooling tank cannot accept this volume`          |
| `e_inactive_farmer`    | Farmer not found or `active = 'N'`            | `Farmer is not active — delivery refused`         |

Predefined errors handled in every subprogram: `NO_DATA_FOUND`, `TOO_MANY_ROWS`, `VALUE_ERROR`, `DUP_VAL_ON_INDEX`, `ZERO_DIVIDE`. All are re-raised with `RAISE_APPLICATION_ERROR(-20xxx, 'readable message')`, so the user sees a clear sentence instead of a raw ORA code.

### 5. Where should each COMMIT happen: inside the procedure or in the program that calls it? Why?

- **`proc_record_delivery`** and **`proc_update_tank_volume`** — **no COMMIT inside**. They are designed to be called inside a larger transaction (for example, a batch intake routine). The caller decides when to commit. Inside, the procedure places a **SAVEPOINT** at the start and issues **ROLLBACK TO SAVEPOINT** on any error, so a failed procedure leaves the caller's transaction unchanged.
- **`proc_generate_monthly_payouts`** — this is a **standalone month-end batch operation**. It issues **COMMIT** at the end of its FORALL batch, because the batch is meant to succeed or fail as one unit and the caller is not running a larger transaction around it.

The principle: **COMMIT belongs to the transaction owner**. The intake procedures participate in the caller's transaction; the batch payout procedure owns its own transaction.

### 6. What does each window-function result tell you about your business, and what decision could someone make from it?

1. **Farmers ranked by total litres** (`RANK() OVER (ORDER BY SUM(volume_litres) DESC)`) — identifies the highest delivering farmers. _Decision:_ award Grade A bonuses or prioritise those farmers for tank allocation.
2. **Running total of monthly litres** (`SUM(SUM(volume_litres)) OVER (ORDER BY month)`) — shows the cumulative yield trend across the year. _Decision:_ adjust cooperative collection targets or cooling-tank capacity planning.
3. **Previous vs current delivery temperature** (`LAG(temperature_c) OVER (PARTITION BY farmer_id ORDER BY delivery_date)`) — shows sudden temperature jumps per farmer between deliveries. _Decision:_ flag cold-chain failures, schedule a tank inspection, or follow up with that farmer.

### 7. How will you prove that every object you created compiled without errors?

After running every script, run:

```sql
SELECT object_name, object_type, status
  FROM user_objects
 WHERE object_type IN ('PROCEDURE','FUNCTION','PACKAGE','PACKAGE BODY')
 ORDER BY object_type, object_name;
```

Every row must show `STATUS = VALID`. Also:

```sql
SELECT name, type, line, text
  FROM user_errors
 WHERE name IN ('FN_CALCULATE_QUALITY_GRADE','FN_VALIDATE_FARMER_ACTIVE',
                'FN_GET_TANK_AVAILABLE_CAPACITY','PROC_RECORD_DELIVERY',
                'PROC_UPDATE_TANK_VOLUME','PROC_GENERATE_MONTHLY_PAYOUTS',
                'PKG_DAIRY_OPERATIONS')
 ORDER BY name, sequence;
```

This must return **0 rows**.

### 8. What naming convention will you use for procedures, functions, packages, cursors, exceptions, parameters and variables, and why does a convention matter?

| Object          | Prefix  | Example                              |
| --------------- | ------- | ------------------------------------ |
| Procedure       | `proc_` | `proc_record_delivery`               |
| Function        | `fn_`   | `fn_calculate_quality_grade`         |
| Package         | `pkg_`  | `pkg_dairy_operations`               |
| Cursor          | `c_`    | `c_farmers`                          |
| Exception       | `e_`    | `e_contaminated_milk`                |
| Parameter       | `p_`    | `p_farmer_code`, `p_new_delivery_id` |
| Local variable  | `lv_`   | `lv_grade`                           |
| Record variable | `lr_`   | `lr_delivery`                        |
| Constant        | `c_`    | `c_temp_max`                         |

**Why a convention matters:** a consistent prefix makes the kind of every identifier obvious at a glance, prevents column-vs-variable name collisions (`p_volume` vs `volume_litres`), makes code searchable, and helps any new team member read the code without extra context.

---

## Testing Questions

### 1. Which normal inputs should succeed, and do they?

Normal inputs: an active farmer, a tank with available capacity, and milk with pH 6.6 and temperature 35 °C. The test file `tests/02_test_procedures_normal.sql` shows all normal cases returning the expected result and the transaction committed.

### 2. Which edge cases sit on the boundaries of your business rules, and how does your code behave there?

Edge cases tested in `tests/03_test_procedures_edge.sql`:

- pH exactly 6.5 and exactly 6.8 (boundary of valid range) — accepted
- Temperature exactly 45 °C — accepted; 45.1 °C — rejected
- Volume = 0 — rejected by CHECK constraint
- Volume = max_capacity_l − current_volume — accepted; one litre more — `e_tank_full`
- `p_billing_month = '2026-01'` (a month with no deliveries) — `proc_generate_monthly_payouts` returns `total_paid = 0`

### 3. Which invalid inputs must be rejected, and what error does each one raise?

Invalid inputs tested in `tests/04_test_procedures_invalid.sql`:

- pH 3.0 — `e_contaminated_milk` (`ORA-20001`)
- Temperature 90 °C — `e_contaminated_milk` (`ORA-20001`)
- Inactive farmer (`active = 'N'`) — `e_inactive_farmer` (`ORA-20002`)
- Volume exceeding available tank capacity — `e_tank_full` (`ORA-20003`)
- Non-existent `tank_code` — `NO_DATA_FOUND` re-raised with a readable message (`ORA-20301`)

### 4. How will you record each test so that a reader can compare the expected result with the actual result?

Each test file carries a comment banner per case:

```sql
-- TEST 01: Normal delivery, pH 6.6, temp 35, volume 20
-- EXPECTED: grade = high, delivery row created, tank volume increased by 20
-- ACTUAL  : (printed below by DBMS_OUTPUT)
```

And `tests/test_results.md` summarises expected vs actual for every test.

### 5. How can you prove that a transaction which fails part-way leaves your data unchanged?

`tests/05_test_transactions_rollback.sql` demonstrates:

1. Count rows in `deliveries` and `quality_tests` before the call.
2. Call `proc_record_delivery` with invalid data (pH 3.0) — expect `e_contaminated_milk`.
3. Count the same rows again — **unchanged** — proving the transaction was atomic.

It also includes a `SAVEPOINT` example where part of a transaction succeeds and is later rolled back to the savepoint.
