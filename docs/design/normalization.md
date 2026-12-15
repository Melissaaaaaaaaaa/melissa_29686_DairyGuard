# Normalization — DairyGuard (UNF → 1NF → 2NF → 3NF)

Using real rows from `data/raw/milknew.csv` and the linked `data/raw/operational_deliveries_raw.csv`.

> **Note on duplicates:** `milknew.csv` contains 976 exact duplicate rows (83 unique). Per Phase II rules, duplicates are reported in `dataset_card.md` and are **not removed** here. Normalization examples below use real rows from the file as-is.

## UNF (Unnormalised Form)
One wide row mixes delivery context and quality measurements together; cooperative/tank/farmer attributes repeat for every delivery (repeating group).

| quality_row_id | delivery_date | session | farmer_code | coop_code | tank_code | volume_litres | pH | Temprature | Taste | Odor | Fat | Turbidity | Colour | Grade |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 2026-01-02 | AM | F001 | C01 | T01 | 19.6 | 6.6 | 35 | 1 | 0 | 1 | 0 | 254 | high |
| 2 | 2026-01-02 | PM | F002 | C01 | T02 | 10.4 | 6.6 | 36 | 0 | 1 | 0 | 1 | 253 | high |
| 3 | 2026-01-03 | AM | F003 | C01 | T01 | 14.1 | 8.5 | 70 | 1 | 1 | 1 | 1 | 246 | low |
| 4 | 2026-01-03 | PM | F004 | C01 | T02 | 13.3 | 9.5 | 34 | 1 | 1 | 0 | 1 | 255 | low |

**Dependency removed (UNF → 1NF):** the repeating group of cooperative/tank/farmer attributes attached to every delivery row.

## 1NF
Remove the repeating group; every column holds a single atomic value. Key: `quality_row_id` (1:1 with delivery). Split into `DELIVERIES` (context) and `QUALITY_TESTS` (measurements) conceptually; 1NF keeps them atomic and single-valued.

| delivery_id | delivery_date | session | farmer_code | coop_code | tank_code | volume_litres |
|---|---|---|---|---|---|---|
| 1 | 2026-01-02 | AM | F001 | C01 | T01 | 19.6 |
| 2 | 2026-01-02 | PM | F002 | C01 | T02 | 10.4 |
| 3 | 2026-01-03 | AM | F003 | C01 | T01 | 14.1 |
| 4 | 2026-01-03 | PM | F004 | C01 | T02 | 13.3 |

| test_id | delivery_id | pH | Temprature | Taste | Odor | Fat | Turbidity | Colour | Grade |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | 6.6 | 35 | 1 | 0 | 1 | 0 | 254 | high |
| 2 | 2 | 6.6 | 36 | 0 | 1 | 0 | 1 | 253 | high |
| 3 | 3 | 8.5 | 70 | 1 | 1 | 1 | 1 | 246 | low |
| 4 | 4 | 9.5 | 34 | 1 | 1 | 0 | 1 | 255 | low |

**Dependency removed (1NF → 2NF):** none remaining — every non-key column depends on the whole primary key of its table (`delivery_id` for `DELIVERIES`, `test_id` for `QUALITY_TESTS`).

## 2NF
Remove partial dependencies (columns that depend on only part of a composite key). In our split, no partial dependency remains once `QUALITY_TESTS` is keyed by `test_id` and `DELIVERIES` by `delivery_id`.

*(If you keep a composite key `(delivery_id, test_id)` in the combined table, `pH/Temprature/Taste/Odor/Fat/Turbidity/Colour/Grade` depend only on `test_id`, so they move to `QUALITY_TESTS`.)*

**Dependency removed (2NF):** partial dependency of quality metrics on the delivery key.

## 3NF
Remove transitive dependencies:
- `farmer_code` → `farmer_id`, farmer details (`active`, `coop`) → `FARMERS`
- `coop_code` → `coop_id`, cooperative details (district, sector, manager) → `COOPERATIVES`
- `tank_code` → `tank_id`, tank capacity/temp → `COOLING_TANKS`
- `Grade` text → `GRADES.grade_id` lookup

| coop_id | coop_name | district | sector |
|---|---|---|---|
| C01 | Kigali Dairy Coop | Gasabo | Remera |
| C02 | Bugesera Dairy Coop | Bugesera | Nyamata |

| farmer_id | farmer_code | coop_id | active |
|---|---|---|---|
| 1 | F001 | C01 | Y |
| 2 | F002 | C01 | Y |
| 3 | F003 | C01 | Y |
| 4 | F004 | C01 | Y |

| tank_id | coop_id | max_capacity_l | target_temp_c |
|---|---|---|---|
| T01 | C01 | 2000 | 4 |
| T02 | C01 | 1500 | 4 |

| grade_id | grade_code | description |
|---|---|---|
| 1 | high | Grade A — accepted |
| 2 | medium | Grade B — accepted |
| 3 | low | Rejected |

**Dependency removed (3NF):** transitive dependencies of cooperative, farmer, tank, and grade attributes on the delivery/test key.

## Final 3NF entity set
`COOPERATIVES`, `FARMERS`, `COOLING_TANKS`, `DELIVERIES`, `QUALITY_TESTS`, `GRADES`, `FARMER_PAYOUTS`, `AUDIT_LOG` (8 tables; ≥5 required).