# Data Dictionary — DairyGuard (Phase IV Final)

**Student:** NAHIMANA Melissa | **Student ID:** 29686 | **Group:** I | **Project:** DairyGuard

---

## 1. Table justifications

### COOPERATIVES

- **Purpose:** one row per milk collection center (MCC) / dairy cooperative.
- **Normalization (3NF):** `coop_name`, `district`, `sector`, `manager_role` depend only on `coop_id`. Removed the transitive dependency `delivery_id → coop_code → district, sector` by moving cooperative attributes into this table.
- **Keys:** surrogate `coop_id` (identity BY DEFAULT) as PK — stable, compact and invisible to users; `coop_code` is the natural business key (UNIQUE).

### GRADES

- **Purpose:** lookup table for the three milk quality grades (`high`, `medium`, `low`).
- **Normalization (3NF):** `grade_code` and `description` depend only on `grade_id`. Removed the transitive dependency `test_id → Grade text` by replacing the grade string with a lookup FK.
- **Keys:** `grade_id` surrogate PK; `grade_code` natural UNIQUE.

### FARMERS

- **Purpose:** one row per registered smallholder dairy farmer (anonymised code only).
- **Normalization (3NF):** farmer attributes depend only on `farmer_id`; cooperative affiliation via FK. Removed the transitive dependency `delivery_id → farmer_code → coop_id, active`.
- **Keys:** `farmer_id` surrogate PK; `farmer_code` natural UNIQUE.

### COOLING_TANKS

- **Purpose:** one row per bulk cooling tank located at a cooperative.
- **Normalization (3NF):** `max_capacity_l` and `target_temp_c` depend only on `tank_id`; cooperative via FK. Removed the transitive dependency `delivery_id → tank_code → max_capacity_l`.
- **Keys:** `tank_id` surrogate PK; `tank_code` natural UNIQUE.

### DELIVERIES

- **Purpose:** one row per farmer milk delivery (morning / evening session).
- **Normalization (3NF):** delivery attributes (`delivery_date`, `delivery_session`, `volume_litres`) depend only on `delivery_id`; farmer and tank referenced by FK.
- **Keys:** `delivery_id` natural PK — equals `quality_row_id` from the raw dataset (1:1 relationship).

### QUALITY_TESTS

- **Purpose:** one row per laboratory quality measurement for a delivery.
- **Normalization (3NF):** all measurements depend only on `test_id`; delivery and grade referenced by FK. Removed the partial dependency of quality metrics on a composite `(delivery_id, test_id)` key.
- **Keys:** `test_id` natural PK; `delivery_id` UNIQUE (one test per delivery).

### FARMER_PAYOUTS

- **Purpose:** monthly payout records per farmer.
- **Normalization (3NF):** payout attributes depend only on `payout_id`; farmer referenced by FK.
- **Keys:** `payout_id` surrogate PK (identity BY DEFAULT).

### AUDIT_LOG

- **Purpose:** security / compliance trail of quality rejections and manual overrides.
- **Normalization (3NF):** `event_type`, `reason`, `event_time`, `actor_role` depend only on `audit_id`; `delivery_id` FK is nullable (audit events may not always be linked to a delivery).
- **Keys:** `audit_id` surrogate PK (identity BY DEFAULT).

---

## 2. Column-level data dictionary

### COOPERATIVES

| Column       | Data type     | Null? | Constraint                                  | Why / description                             |
| ------------ | ------------- | ----- | ------------------------------------------- | --------------------------------------------- |
| coop_id      | NUMBER(10)    | No    | PK (`pk_cooperatives`), identity BY DEFAULT | Surrogate PK; stable and compact for FK joins |
| coop_code    | VARCHAR2(10)  | No    | UNIQUE (`uq_cooperatives_code`)             | Natural business key (C01–C05)                |
| coop_name    | VARCHAR2(100) | No    | UNIQUE (`uq_cooperatives_name`)             | Official cooperative name                     |
| district     | VARCHAR2(60)  | No    | NOT NULL                                    | Rwandan district location                     |
| sector       | VARCHAR2(60)  | No    | NOT NULL                                    | Rwandan sector location                       |
| manager_role | VARCHAR2(40)  | No    | DEFAULT 'MCC Manager'                       | Role name only — no PII                       |
| created_at   | DATE          | No    | DEFAULT SYSDATE                             | Row creation timestamp for audit              |

### GRADES

| Column      | Data type    | Null? | Constraint                            | Why / description                |
| ----------- | ------------ | ----- | ------------------------------------- | -------------------------------- |
| grade_id    | NUMBER(2)    | No    | PK (`pk_grades`), identity BY DEFAULT | Surrogate PK                     |
| grade_code  | VARCHAR2(10) | No    | UNIQUE (`uq_grades_code`)             | `high` / `medium` / `low`        |
| description | VARCHAR2(80) | No    | NOT NULL                              | Human-readable grade description |

### FARMERS

| Column      | Data type    | Null? | Constraint                                            | Why / description                              |
| ----------- | ------------ | ----- | ----------------------------------------------------- | ---------------------------------------------- |
| farmer_id   | NUMBER(10)   | No    | PK (`pk_farmers`), identity BY DEFAULT                | Surrogate PK                                   |
| farmer_code | VARCHAR2(10) | No    | UNIQUE (`uq_farmers_code`)                            | Anonymised business code (F001–F050)           |
| coop_id     | NUMBER(10)   | No    | FK (`fk_farmers_coop`) → cooperatives, NO ACTION      | Links the farmer to its cooperative            |
| active      | CHAR(1)      | No    | CHECK (`ck_farmers_active`) IN ('Y','N'), DEFAULT 'Y' | Membership status used in delivery eligibility |
| created_at  | DATE         | No    | DEFAULT SYSDATE                                       | Row creation timestamp                         |

### COOLING_TANKS

| Column         | Data type    | Null? | Constraint                                             | Why / description                             |
| -------------- | ------------ | ----- | ------------------------------------------------------ | --------------------------------------------- |
| tank_id        | NUMBER(10)   | No    | PK (`pk_cooling_tanks`), identity BY DEFAULT           | Surrogate PK                                  |
| tank_code      | VARCHAR2(10) | No    | UNIQUE (`uq_cooling_tanks_code`)                       | Anonymised tank code (T01–T10)                |
| coop_id        | NUMBER(10)   | No    | FK (`fk_cooling_tanks_coop`) → cooperatives, NO ACTION | Tank belongs to a cooperative                 |
| max_capacity_l | NUMBER(10)   | No    | CHECK (`ck_cooling_tanks_capacity`) > 0                | Maximum capacity in litres — must be positive |
| target_temp_c  | NUMBER(5,2)  | No    | CHECK (`ck_cooling_tanks_temp`) BETWEEN 0 AND 10       | Target cooling temperature (°C)               |

### DELIVERIES

| Column           | Data type   | Null? | Constraint                                           | Why / description                                   |
| ---------------- | ----------- | ----- | ---------------------------------------------------- | --------------------------------------------------- |
| delivery_id      | NUMBER(10)  | No    | PK (`pk_deliveries`)                                 | Natural PK — matches `quality_row_id` from raw data |
| delivery_date    | DATE        | No    | NOT NULL                                             | Date of delivery                                    |
| delivery_session | VARCHAR2(2) | No    | CHECK (`ck_deliveries_session`) IN ('AM','PM')       | Morning / evening session                           |
| farmer_id        | NUMBER(10)  | No    | FK (`fk_deliveries_farmer`) → farmers, NO ACTION     | Delivering farmer                                   |
| tank_id          | NUMBER(10)  | No    | FK (`fk_deliveries_tank`) → cooling_tanks, NO ACTION | Assigned cooling tank                               |
| volume_litres    | NUMBER(6,1) | No    | CHECK (`ck_deliveries_volume`) > 0 AND <= 100        | Batch volume — positive and realistic               |

### QUALITY_TESTS

| Column         | Data type   | Null? | Constraint                                                                                                 | Why / description                                           |
| -------------- | ----------- | ----- | ---------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------- |
| test_id        | NUMBER(10)  | No    | PK (`pk_quality_tests`)                                                                                    | Natural PK — matches `quality_row_id`                       |
| delivery_id    | NUMBER(10)  | No    | FK (`fk_quality_tests_delivery`) → deliveries, **ON DELETE CASCADE**; UNIQUE (`uq_quality_tests_delivery`) | One quality test per delivery; cascade deletes orphan tests |
| ph             | NUMBER(3,1) | No    | CHECK (`ck_quality_tests_ph`) BETWEEN 0 AND 14                                                             | pH of the milk sample                                       |
| temperature_c  | NUMBER(4,1) | No    | CHECK (`ck_quality_tests_temp`) BETWEEN 0 AND 100                                                          | Temperature in °C                                           |
| taste_code     | NUMBER(1)   | No    | CHECK (`ck_quality_tests_taste`) IN (0,1)                                                                  | 0 = bad, 1 = good                                           |
| odor_code      | NUMBER(1)   | No    | CHECK (`ck_quality_tests_odor`) IN (0,1)                                                                   | 0 = bad, 1 = good                                           |
| fat_code       | NUMBER(1)   | No    | CHECK (`ck_quality_tests_fat`) IN (0,1)                                                                    | 0 = low, 1 = high                                           |
| turbidity_code | NUMBER(1)   | No    | CHECK (`ck_quality_tests_turbidity`) IN (0,1)                                                              | 0 = low, 1 = high                                           |
| colour_value   | NUMBER(3)   | No    | CHECK (`ck_quality_tests_colour`) BETWEEN 0 AND 255                                                        | Colour scale reading (240–255 typical)                      |
| grade_id       | NUMBER(2)   | No    | FK (`fk_quality_tests_grade`) → grades, NO ACTION                                                          | Quality grade classification                                |

### FARMER_PAYOUTS

| Column          | Data type    | Null? | Constraint                                                                              | Why / description                  |
| --------------- | ------------ | ----- | --------------------------------------------------------------------------------------- | ---------------------------------- |
| payout_id       | NUMBER(10)   | No    | PK (`pk_farmer_payouts`), identity BY DEFAULT                                           | Surrogate PK                       |
| farmer_id       | NUMBER(10)   | No    | FK (`fk_farmer_payouts_farmer`) → farmers, **ON DELETE CASCADE**                        | Farmer being paid                  |
| billing_month   | VARCHAR2(7)  | No    | CHECK (`ck_farmer_payouts_month`) format 'YYYY-MM'                                      | Billing month                      |
| accepted_litres | NUMBER(10,1) | No    | DEFAULT 0                                                                               | Total accepted litres in the month |
| grade_a_bonus   | NUMBER(10,2) | No    | DEFAULT 0                                                                               | Bonus amount for Grade A milk      |
| net_amount      | NUMBER(12,2) | No    | CHECK (`ck_farmer_payouts_net`) >= 0                                                    | Net payout in RWF                  |
| status          | VARCHAR2(10) | No    | CHECK (`ck_farmer_payouts_status`) IN ('PENDING','PAID','CANCELLED'), DEFAULT 'PENDING' | Payment lifecycle status           |

### AUDIT_LOG

| Column      | Data type     | Null? | Constraint                                                        | Why / description                        |
| ----------- | ------------- | ----- | ----------------------------------------------------------------- | ---------------------------------------- |
| audit_id    | NUMBER(10)    | No    | PK (`pk_audit_log`), identity BY DEFAULT                          | Surrogate PK                             |
| delivery_id | NUMBER(10)    | Yes   | FK (`fk_audit_log_delivery`) → deliveries, **ON DELETE SET NULL** | Optional link to a delivery              |
| event_type  | VARCHAR2(30)  | No    | NOT NULL                                                          | Kind of incident (e.g. QUALITY_REJECTED) |
| reason      | VARCHAR2(200) | No    | NOT NULL                                                          | Short explanation                        |
| event_time  | TIMESTAMP     | No    | DEFAULT SYSTIMESTAMP                                              | Event timestamp                          |
| actor_role  | VARCHAR2(40)  | No    | NOT NULL                                                          | Role that triggered the event (no PII)   |

---

## 3. Referential action reference

| Rule                 | Oracle support                                                                                                                        | What happens when the parent changes                                | When and why to apply it                                                                                                                         |
| -------------------- | ------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| ON DELETE CASCADE    | Supported                                                                                                                             | Child rows are automatically deleted when the parent row is deleted | When children have no meaning without the parent (deliveries → quality_tests, farmers → farmer_payouts)                                          |
| ON DELETE SET NULL   | Supported (FK column must be nullable)                                                                                                | Child FK is set to NULL when the parent row is deleted              | When children must survive parent deletion but the link is optional (deliveries → audit_log)                                                     |
| NO ACTION / RESTRICT | NO ACTION is Oracle's default (no clause written). The RESTRICT keyword is not supported in Oracle; it exists in MySQL and PostgreSQL | Parent delete is rejected if any child row references it            | When children must always have a valid parent (farmers → cooperatives, deliveries → farmers, deliveries → cooling_tanks, quality_tests → grades) |
| ON UPDATE CASCADE    | Not supported in Oracle (available in MySQL, PostgreSQL, SQL Server)                                                                  | —                                                                   | —                                                                                                                                                |

**How DairyGuard handles key updates:** Oracle does not support ON UPDATE CASCADE. We never modify surrogate PKs after insertion. If a parent key needs to change, the correct procedure is: insert a new parent row → update child FKs → delete the old parent. Our identity PKs never change, so update-cascade is not needed.

---

## 4. Foreign-key decision table

| FK name                   | Child table    | Parent table  | Rule chosen        | Why this rule                                                                                                                   |
| ------------------------- | -------------- | ------------- | ------------------ | ------------------------------------------------------------------------------------------------------------------------------- |
| fk_farmers_coop           | FARMERS        | COOPERATIVES  | NO ACTION          | A farmer must always belong to a valid cooperative; deleting a cooperative with farmers is blocked until farmers are reassigned |
| fk_cooling_tanks_coop     | COOLING_TANKS  | COOPERATIVES  | NO ACTION          | A cooperative with tanks cannot be deleted until tanks are decommissioned                                                       |
| fk_deliveries_farmer      | DELIVERIES     | FARMERS       | NO ACTION          | Delivery history must never be lost even if a farmer record is deactivated                                                      |
| fk_deliveries_tank        | DELIVERIES     | COOLING_TANKS | NO ACTION          | Historical delivery records must remain intact even if a tank is retired                                                        |
| fk_quality_tests_delivery | QUALITY_TESTS  | DELIVERIES    | ON DELETE CASCADE  | A quality test cannot exist without its delivery — deleting a delivery should clean its test                                    |
| fk_quality_tests_grade    | QUALITY_TESTS  | GRADES        | NO ACTION          | Grades are lookup values; a grade used by any test must not be deleted                                                          |
| fk_farmer_payouts_farmer  | FARMER_PAYOUTS | FARMERS       | ON DELETE CASCADE  | Payout history is meaningless without its farmer — cascade ensures consistency                                                  |
| fk_audit_log_delivery     | AUDIT_LOG      | DELIVERIES    | ON DELETE SET NULL | Audit trail must be preserved even if a delivery is deleted; the link becomes NULL                                              |
