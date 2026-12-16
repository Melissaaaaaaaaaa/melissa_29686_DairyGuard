# melissa_29686_DairyGuard

**Oracle PL/SQL Capstone Project (INSY 8311)** — Milk Collection Center quality testing, automated spoilage-prevention triggers, cold-chain tank tracking, and farmer payout system.

---

## Identity

| | |
|---|---|
| **Project Title** | DairyGuard — Milk Collection Center Quality Control and Cold-Chain Spoilage Prevention System |
| **Student** | NAHIMANA Melissa |
| **Student ID** | 29686 |
| **Group** | I |
| **Course** | INSY 8311 — Database Development with PL/SQL |
| **Instructor** | Eric Maniraguha |
| **Academic Year** | 2026–2027 |
| **Pluggable Database** | `I_29686_MELISSA_DAIRYGUARD_DB` |
| **GitHub** | https://github.com/Melissaaaaaaaaaa/melissa_29686_DairyGuard |

---

## Problem Statement

Dairy farming is a vital pillar of Rwanda's rural agricultural economy, yet Milk Collection Centers (MCCs) and smallholder cooperatives lose up to **15–20% of raw milk daily** due to post-harvest spoilage, lack of cold-chain monitoring, and milk adulteration (such as water dilution). Because many local MCCs rely on manual paper ledgers, sub-standard or high-temperature milk is frequently mixed into bulk cooling tanks — contaminating entire batches of good milk and delaying fair farmer payouts.

---

## Objectives

**Main Objective**  
Design and implement a normalized (3NF) Oracle PL/SQL database system to automate milk quality validation, cold-tank capacity management, and farmer payouts at Milk Collection Centers.

**Specific Objectives**
1. Normalize real-world dairy quality and cooperative collection records into a 3NF relational schema.
2. Enforce automated quality thresholds (temperature, pH, and lactometer density) via PL/SQL triggers to block contaminated batches from entering bulk cooling tanks.
3. Automate monthly quality-graded farmer payouts using PL/SQL packages, cursors, and functions.
4. Connect a live Power BI analytics dashboard to visualize rejected milk batches, tank utilization, and spoilage trends.

---

## Data Source

- **Primary dataset:** Kaggle — [Milk Quality Prediction](https://www.kaggle.com/datasets/cpluzshrijayan/milkquality) — `milknew.csv` — **1,059 rows, 8 columns** (pH, Temperature, Taste, Odor, Fat, Turbidity, Colour, Grade). Licence unknown on Kaggle; publicly shared for educational/research use; no PII.
- **Operational dataset:** `data/raw/operational_deliveries_raw.csv` — 1,059 anonymised synthetic delivery records (date, session, farmer code, coop code, tank code, volume) modelled on NISR Rwanda dairy statistics, linked 1:1 to the Kaggle records via `quality_row_id`.
- **Contextual statistics:** National Institute of Statistics of Rwanda (NISR) — [statistics.gov.rw](https://statistics.gov.rw/)
- **Dataset card:** [data/dataset_card.md](data/dataset_card.md) — source, licence, size, quality report (976 duplicate rows, 0 missing, grades: low 429 / medium 374 / high 256)

---

## Business Process

- **Process:** Milk Quality Assurance at the collection center
- **Actors:** Farmer · MCC · Technician · System
- **Tool:** **Lucidchart**
- **Published diagram:** [Lucidchart link](https://lucid.app/lucidchart/9fd597e7-a38b-467c-9120-c71b982d9def/edit?invitationId=inv_ce58b720-fbb9-445c-9d32-570ea1beb283)
- **BPMN file:** [docs/bpmn_process_diagram.svg](docs/bpmn_process_diagram.svg)
- **Explanation:** [docs/business_process/business_process_explanation.pdf](docs/business_process/business_process_explanation.pdf)

**Flow:** Farmer delivers → MCC receives → Technician logs batch volume + lab metrics → System validates (via PL/SQL triggers and procedures) → if valid: automate payout + audit trail; if invalid: reject + log incident → Technician documents results → MCC decides.

---

## Database Design

- **ERD:** [docs/design/erd.png](docs/design/erd.png)
- **ERD source:** [docs/design/erd_source.dbml](docs/design/erd_source.dbml)
- **Data dictionary:** [docs/design/data_dictionary.md](docs/design/data_dictionary.md)
- **Normalization (UNF → 3NF):** [docs/design/normalization.md](docs/design/normalization.md)
- **Field mapping:** [docs/design/field_mapping.md](docs/design/field_mapping.md)
- **FK decision table:** [docs/design/fk_decision_table.md](docs/design/fk_decision_table.md)

**8 tables in 3NF:**
`COOPERATIVES` · `FARMERS` · `COOLING_TANKS` · `DELIVERIES` · `QUALITY_TESTS` · `GRADES` · `FARMER_PAYOUTS` · `AUDIT_LOG`

**86 constraints** (PK, FK, UNIQUE, CHECK, NOT NULL) — all ENABLED + VALIDATED  
**12 indexes** — FK indexes, composite, function-based — in `DAIRYGUARD_IDX`  
**3 views** — reporting join (`VW_DELIVERY_QUALITY_REPORT`), GROUP BY summary (`VW_DISTRICT_QUALITY_SUMMARY`), `WITH READ ONLY` (`VW_FARMER_PAYOUT_REPORT`)

---

## How to Run

All scripts run as `melissa_admin` in the PDB — unless noted. Replace `<your_password>` with the `melissa_admin` password (per lab convention).

### Prerequisites

- Oracle Database 21c installed locally
- Oracle SQL\*Plus
- Oracle ODBC Driver 64-bit (`Oracle in OraDB21Home1`)
- Power BI Desktop (for the innovation dashboard)

### Step 1 — Create the PDB

```cmd
sqlplus / as sysdba
```

```sql
@database\setup\01_create_pdb.sql
@database\setup\02_create_user.sql
```

```cmd
sqlplus melissa_admin/<your_password>@localhost:1521/I_29686_MELISSA_DAIRYGUARD_DB
```

```sql
@database\setup\03_tablespaces.sql
@database\setup\04_archive_log.sql
@database\setup\05_verify.sql
```

Expected: PDB opened + SAVE STATE, melissa_admin created with DBA role, 3 tablespaces, verification output.

### Step 2 — Create tables, constraints, indexes, views

```sql
@database\ddl\01_create_tables.sql
@database\ddl\02_constraints.sql
@database\ddl\03_indexes.sql
@database\ddl\04_views.sql
```

Expected: 8 tables, 86 constraints ENABLED + VALIDATED, 12 indexes, 3 views.

### Step 3 — Load data

Import the two raw CSVs into staging tables first (SQL Developer's Import Data wizard, or SQL*Loader):

- data/raw/milknew.csv → STG_MILK_RAW
- data/raw/operational_deliveries_raw.csv → STG_OPERATIONAL_RAW

Then:

```sql
@database\dml\05_staging_load.sql
@database\dml\06_clean.sql
@database\dml\07_load_tables.sql
```

Expected: 1,059 deliveries, 1,059 quality tests, 50 farmers, 5 cooperatives, 10 cooling tanks, 3 grades.

### Step 4 — Load PL/SQL objects

```sql
@plsql\00_alter_tables.sql
@plsql\functions\01_fn_calculate_quality_grade.sql
@plsql\functions\02_fn_validate_farmer_active.sql
@plsql\functions\03_fn_get_tank_available_capacity.sql
@plsql\procedures\01_proc_record_delivery.sql
@plsql\procedures\02_proc_update_tank_volume.sql
@plsql\procedures\03_proc_generate_monthly_payouts.sql
@plsql\packages\01_pkg_dairy_operations_spec.sql
@plsql\packages\02_pkg_dairy_operations_body.sql
```

### Step 5 — Phase VI triggers and security

```sql
@plsql\triggers\01_create_holidays_table.sql
@plsql\triggers\02_alter_audit_log.sql
@plsql\triggers\03_pkg_phase6_ctx.sql
@plsql\triggers\04_fn_is_blocked_day.sql
@plsql\triggers\05_pkg_audit_helper.sql
@plsql\triggers\06_compound_trigger_deliveries.sql
@plsql\triggers\07_simple_triggers_quality_tests.sql
@plsql\triggers\08_simple_triggers_farmers.sql
@plsql\triggers\09_simple_triggers_cooling_tanks.sql
@plsql\triggers\10_simple_triggers_cooperatives.sql
@plsql\triggers\11_simple_triggers_grades.sql
@plsql\triggers\12_simple_triggers_farmer_payouts.sql
@plsql\triggers\13_security_setup.sql
```

Expected: 7 triggers ENABLED, dairy_clerk user created, safe/vulnerable lookup procedures.

### Step 6 — Run tests

Phase IV (database/tests/):

```sql
@database\tests\08_constraint_tests.sql
@database\tests\09_cascade_tests.sql
@database\tests\10_validation.sql
```

Phase V (tests/):

```sql
@tests\01_test_functions.sql
@tests\02_test_procedures_normal.sql
@tests\03_test_procedures_edge.sql
@tests\04_test_procedures_invalid.sql
@tests\05_test_transactions_rollback.sql
```

Phase VI (tests/) — as melissa_admin first, then as dairy_clerk:

```sql
-- As melissa_admin
@tests\01_weekday_denied.sql
@tests\02_weekend_allowed.sql
@tests\03_holiday_denied.sql
@tests\04_audit_log.sql

-- As dairy_clerk
CONNECT dairy_clerk/<your_password>@localhost:1521/I_29686_MELISSA_DAIRYGUARD_DB
@tests\05_sql_injection.sql
@tests\06_privilege_denied.sql

-- Back as melissa_admin
CONNECT melissa_admin/<your_password>@localhost:1521/I_29686_MELISSA_DAIRYGUARD_DB
```

### Step 7 — Verify

```sql
SELECT object_name, object_type, status
  FROM user_objects
 WHERE object_name IN ('FN_CALCULATE_QUALITY_GRADE','FN_VALIDATE_FARMER_ACTIVE',
                       'FN_GET_TANK_AVAILABLE_CAPACITY','PROC_RECORD_DELIVERY',
                       'PROC_UPDATE_TANK_VOLUME','PROC_GENERATE_MONTHLY_PAYOUTS',
                       'PKG_DAIRY_OPERATIONS')
 ORDER BY object_type, object_name;
-- Expected: 8 rows, all VALID

SELECT trigger_name, status
  FROM user_triggers
 WHERE trigger_name LIKE 'TRG_%_BLOCK_DML'
 ORDER BY trigger_name;
-- Expected: 7 rows, all ENABLED

SELECT COUNT(*) FROM deliveries;     -- 1,059
SELECT COUNT(*) FROM quality_tests;  -- 1,059
SELECT COUNT(*) FROM farmers;        -- 50
```

### Step 8 — Power BI Dashboard

Create the System DSN DairyGuard_PDB in ODBC Data Sources (64-bit) — driver Oracle in OraDB21Home1, TNS Service localhost:1521/I_29686_MELISSA_DAIRYGUARD_DB, User melissa_admin

Open innovation/DairyGuard_Dashboard.pbix in Power BI Desktop

Home → Refresh to pull live data from the PDB

Full steps in [innovation/README.md](innovation/README.md).

---

## PL/SQL, Triggers, Security and Auditing

### Functions

- fn_calculate_quality_grade(p_ph, p_temp, p_taste, p_odor, p_fat, p_turbidity) — returns high / medium / low
- fn_validate_farmer_active(p_farmer_code) — returns OK / INACTIVE / NOT_FOUND
- fn_get_tank_available_capacity(p_tank_code) — returns available litres in the tank

### Procedures

- proc_record_delivery — IN + OUT — validates farmer, grades milk, checks tank capacity, inserts delivery + quality_test atomically (SAVEPOINT + ROLLBACK on error)
- proc_update_tank_volume — IN + IN OUT + OUT — updates tank volume capped at max capacity
- proc_generate_monthly_payouts — IN + OUT — explicit cursor + BULK COLLECT + FORALL, computes earnings + Grade A bonuses

### Package

- pkg_dairy_operations — public API + private helper fn_private_grade_score
- Custom exceptions: e_contaminated_milk, e_tank_full, e_inactive_farmer

### Window-function analytics

- RANK() — top farmers by total litres
- SUM() OVER — running total per month
- LAG() OVER — previous vs current temperature per farmer

### Triggers — Phase VI rule

- Rule: Employees cannot INSERT, UPDATE or DELETE on weekdays (Mon–Fri) or on public holidays. Weekends (not holidays) are allowed.
- fn_is_blocked_day(p_date) — returns BLOCKED or ALLOWED
- Compound trigger TRG_DELIVERIES_BLOCK_DML — fires once per statement (O(1)), handles INSERT / UPDATE / DELETE in one object
- 6 simple row-level triggers on QUALITY_TESTS, FARMERS, COOLING_TANKS, COOPERATIVES, GRADES, FARMER_PAYOUTS
- HOLIDAYS table — 21 Rwandan public holidays (2026–2027 + 1 test holiday)
- Clear error message — e.g. ORA-20500: DairyGuard: INSERT on DELIVERIES blocked on 2026-12-16 (WED) — weekday or public holiday restriction.

### Auditing

- pkg_audit_helper.log_event uses PRAGMA AUTONOMOUS_TRANSACTION — the audit row survives the outer rollback of a denied DML
- Every DENIED and ALLOWED attempt is logged to AUDIT_LOG — user_name, event_time, table_name, operation, result
- After 6 denied DML attempts, all 6 appear in AUDIT_LOG

### Security

- Access control: dairy_clerk — low-privilege user with SELECT on tables/views and EXECUTE on safe lookup only. Direct DML → ORA-01031: insufficient privileges, blocked at the privilege layer before triggers
- SQL injection: proc_lookup_farmer_safe uses bind variable :1 → injection payload returns 0 rows. proc_lookup_farmer_vulnerable (concatenation) leaks 50 rows — proves the vulnerability
- PL/SQL remains the sole rule authority — the Power BI dashboard is read-only; even a DML attempt through it would trigger the Phase VI triggers

---

## Innovation

Tool: Microsoft Power BI Desktop connected to Oracle PDB via Oracle ODBC 64-bit

DSN: DairyGuard_PDB

Dashboard — 4 KPI cards + 4 charts:

| Visual | Value |
|---|---|
| Total Deliveries | 1.059K |
| Total Litres | 18.67K |
| Rejected Litres | 7.50K |
| Active Farmers | 50 |
| Bar — deliveries by grade | low 429 · medium 374 · high 256 |
| Line — monthly delivery trend | Jan–Dec 2026 |
| Bar — district quality | Gasabo, Nyarugenge, Rwamagana, Bugesera, Kicukiro |
| Table — top 10 farmers by litres | F001 412.50, F004 406, F015 405.30, … |

Documentation: [innovation/README.md](innovation/README.md)

Dashboard file: [innovation/DairyGuard_Dashboard.pbix](innovation/DairyGuard_Dashboard.pbix)

Screenshots: [innovation/screenshots/](innovation/screenshots/)

---

## Data Pipeline, Challenges and Future Work

Data pipeline diagram: [docs/pipeline/data_pipeline.png](docs/pipeline/data_pipeline.png)

8 stages:

1. Data source — Kaggle 1,059 rows
2. Quality check & design — 976 duplicates, UNF → 3NF, ERD, data dictionary
3. Database (PDB) — I_29686_MELISSA_DAIRYGUARD_DB, melissa_admin, 3 tablespaces
4. Cleaning & loading — TRIM, CAST, 1,059 deliveries + 1,059 quality_tests
5. Business logic — 3 functions, 3 procedures, 1 package, cursor + FORALL, 3 window analytics
6. Rules, security, auditing — 7 triggers, AUDIT_LOG, dairy_clerk
7. Innovation — Power BI dashboard
8. Final results — KPIs + charts

### Challenges faced

- 976 duplicate rows in the Kaggle dataset — reported (not fixed) per Phase II rule; cleaned in Phase IV
- Type conversions — pH, temp, volume text → NUMBER, delivery_date text → DATE
- Audit row surviving rollback — required PRAGMA AUTONOMOUS_TRANSACTION
- Testing date-dependent rules on a weekday — used pkg_phase6_ctx to simulate Saturday / holiday
- Oracle ODBC 64-bit — 32-bit ODBC conflicts with 64-bit Power BI Desktop — installed Oracle 21c ODBC 64-bit + DSN
- PDB local user setup — creating dairy_clerk + synonyms for cross-schema access

### Future work

- DBMS_SCHEDULER yearly job — auto-insert next-year holidays into HOLIDAYS
- dairy_manager role — split duties (holidays + audit read only)
- Index on volume_litres — if query logs show frequent filtering on that column (TKPROF: 2 vs 6 block reads — see [docs/Phase VI Report — DairyGuard.pdf](docs/Phase VI Report — DairyGuard.pdf))
- Per-day audit summary view — for the manager dashboard
- Power BI drill-through — individual farmer delivery history
- Proactive alerting — a trigger on AUDIT_LOG raises an alert when DENIED DML exceeds a threshold per hour

---

## Repository Structure

```text
melissa_29686_DairyGuard/
├── README.md
├── data/
│   ├── raw/milknew.csv
│   ├── raw/operational_deliveries_raw.csv
│   └── dataset_card.md
├── database/
│   ├── setup/       01_create_pdb.sql … 05_verify.sql
│   ├── ddl/         01_create_tables.sql … 04_views.sql
│   ├── dml/         05_staging_load.sql … 07_load_tables.sql
│   └── tests/       08_constraint_tests.sql … 10_validation.sql
├── plsql/
│   ├── README.md
│   ├── 00_alter_tables.sql
│   ├── functions/   3 SQL files
│   ├── procedures/  3 SQL files
│   ├── packages/    2 SQL files (spec + body)
│   ├── analytics/   3 SQL files
│   └── triggers/    13 SQL files (Phase VI)
├── queries/         test_queries.sql, audit_log_queries.sql
├── tests/           Phase V tests (01–05) + Phase VI tests (01–06) + test_results.md
├── trace/           T1_tkprof.txt, T2_tkprof.txt, T1_raw.trc, T2_raw.trc
├── innovation/
│   ├── README.md
│   ├── DairyGuard_Dashboard.pbix
│   └── screenshots/
├── docs/
│   ├── research/         research_log.md
│   ├── proposal/         Phase 0 proposal
│   ├── business_process/ Phase I BPMN + explanation
│   ├── design/           erd.png, erd_source.dbml, data_dictionary.md, normalization.md, field_mapping.md, fk_decision_table.md
│   ├── pipeline/         data_pipeline.png
│   ├── presentation/     final presentation .pptx
│   ├── phase6_report.pdf
│   └── bpmn_process_diagram.svg
└── screenshots/
    ├── Phase 3/   (3 PNGs)
    ├── Phase 4/   (17 PNGs)
    ├── Phase 5/   (11 PNGs)
    └── Phase 6/   (18 PNGs)
```

---

## References (APA)

Food and Agriculture Organization [FAO]. (2023). Dairy market review: Emerging trends and outlook in East Africa. FAO. https://openknowledge.fao.org/server/api/core/bitstreams/68f7f25d-b3cb-418e-b04d-5708e5bcea1e/content

Kanyamibwa, S., & Habimana, J. (2022). Assessment of post-harvest milk losses and quality control along the dairy value chain in Rwanda. Rwanda Journal of Agricultural Sciences, 3(1), 45–58.

National Institute of Statistics of Rwanda [NISR]. (2024). Seasonal agricultural survey and livestock production report. NISR. https://statistics.gov.rw/statistical-publications/agriculture-environment/seasonal-agricultural-survey-2024-annual-report-2024

Ndambi, O. A., Pelster, D. E., Owino, J. O., de Buisonjé, F., & Vellinga, T. (2021). Quality-based milk payment systems and dairy value chain efficiency in East Africa. Journal of Dairy Science, 104(5), 6112–6125.

Oracle Corporation. (2024). Oracle Database PL/SQL language reference (21c). https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/

Patel, A. (2022). Milk quality prediction dataset [Data set]. Kaggle. https://www.kaggle.com/datasets/cpluzshrijayan/milkquality

SNV Netherlands Development Organisation. (2022). Rwanda Dairy Competitiveness Program (RDCP): Digital Milk Collection Center Pilot. https://www.snv.org/
