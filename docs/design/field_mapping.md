# Field Mapping - Raw to 3NF Target

| Raw field (`milknew.csv`) | Target table.column | Type conversion needed |
|---|---|---|
| pH | QUALITY_TESTS.ph | text to NUMBER |
| Temprature | QUALITY_TESTS.temperature_c | text to NUMBER |
| Taste | QUALITY_TESTS.taste_code | text to NUMBER(1) |
| Odor | QUALITY_TESTS.odor_code | text to NUMBER(1) |
| Fat  | QUALITY_TESTS.fat_code | text to NUMBER(1) (trim space) |
| Turbidity | QUALITY_TESTS.turbidity_code | text to NUMBER(1) |
| Colour | QUALITY_TESTS.colour_value | text to NUMBER |
| Grade | QUALITY_TESTS.grade_id -> GRADES.grade_code | text to lookup FK |

| Raw field (`operational_deliveries_raw.csv`) | Target table.column | Type conversion needed |
|---|---|---|
| quality_row_id | QUALITY_TESTS.test_id | int |
| delivery_date | DELIVERIES.delivery_date | text to DATE |
| session | DELIVERIES.session | text |
| farmer_code | FARMERS.farmer_code | text |
| coop_code | COOPERATIVES.coop_id | text |
| tank_code | COOLING_TANKS.tank_id | text |
| volume_litres | DELIVERIES.volume_litres | text to NUMBER |

**Dropped fields:** none. All 8 Kaggle columns map to `QUALITY_TESTS`; all 7 operational fields map to delivery/farmer/coop/tank tables.