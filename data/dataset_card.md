# Dataset Card — DairyGuard

## 1. Primary dataset
- **Name:** Milk Quality Prediction (`milknew.csv`)
- **Source:** https://www.kaggle.com/datasets/cpluzshrijayan/milkquality
- **Author:** Shrijayan (2022)
- **Licence:** Unknown on Kaggle; publicly shared for educational/research use; contains no PII
- **Format:** CSV — 8 columns
- **Size:** 1,059 data rows (+ 1 header row)
- **Date collected:** 2022 (Kaggle publication date)
- **What one record represents:** one laboratory quality observation of a raw milk sample: pH, temperature (°C), taste (0/1), odour (0/1), fat (0/1), turbidity (0/1), colour (240–255), and grade (`low`, `medium`, `high`).

## 2. Companion operational dataset (synthetic, anonymised)
- **Name:** `operational_deliveries_raw.csv`
- **Purpose:** provides delivery context (date, session, farmer code, cooperative code, tank code, volume) for each Kaggle quality record via `quality_row_id`.
- **Nature:** anonymised synthetic records modelled on NISR Rwanda dairy collection patterns; no real names, phone numbers, or ID numbers.
- **Size:** target 1,059 records (1:1 with Kaggle rows).

## 3. Data quality report (counts only — cleaning happens in Phase IV)
| Check | Result |
|---|---|
| Total rows (`milknew.csv`) | 1,059 |
| Missing values per column | 0 in all 8 columns |
| Exact duplicate rows | **976** (only 83 unique rows remain) |
| Unique values in `Grade` | 3 — `low`: 429, `medium`: 374, `high`: 256 |
| `Taste` code distribution | 1: 579, 0: 480 |
| `Odor` code distribution | 0: 601, 1: 458 |
| `Fat` code distribution | 1: 711, 0: 348 |
| `Turbidity` code distribution | 0: 539, 1: 520 |
| `pH` range | 3.0 – 9.5 (numeric) |
| `Temprature` range | 34 – 90 (°C, numeric) |
| `Colour` range | 240 – 255 (numeric) |
| Header spelling / spacing issues | `Temprature` misspelled (should be `Temperature`); `Fat ` has a trailing space |
| Type conversions needed in Phase IV | `pH` → NUMBER; `Temprature` → NUMBER; `Taste/Odor/Fat/Turbidity` → NUMBER(1); `Colour` → NUMBER; `Grade` → lookup table `GRADES` |

> **Not fixed in Phase II.** All issues above are reported and will be resolved in Phase IV.