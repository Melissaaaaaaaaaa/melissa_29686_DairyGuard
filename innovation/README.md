# Innovation — Power BI Analytics Dashboard

**Project:** DairyGuard — Milk Collection Center Quality Control and Cold-Chain Spoilage Prevention System
**Student:** NAHIMANA Melissa | **Student ID:** 29686 | **Group:** I

---

## What this innovation does

A live **Microsoft Power BI Desktop** analytics dashboard connected directly to the DairyGuard Oracle Pluggable Database (`I_29686_MELISSA_DAIRYGUARD_DB`). It gives MCC managers and cooperative leaders real-time insight into:

- **Milk quality distribution** — how many deliveries are graded high / medium / low
- **Cold-chain spoilage trends** — monthly delivery volume and pattern shifts
- **District-level performance** — total litres delivered per district
- **Farmer performance** — top 10 delivering farmers by total litres
- **KPI cards** — total deliveries (1,059), total litres (~18,672), rejected litres (~7,502), active farmers (50)

The dashboard is **read-only** — it reads from the PDB but never modifies data. All business rules (quality grading, tank capacity, weekday/holiday restrictions, payouts) remain enforced **in PL/SQL** at the database layer. Even if a user attempted a DML through Power BI, the Phase VI triggers would still block them on weekdays or holidays.

---

## Tool & versions

| Component | Version |
|---|---|
| Microsoft Power BI Desktop | (latest free version) |
| Oracle Database | 21c Enterprise Edition |
| Oracle ODBC Driver | Oracle in OraDB21Home1 (64-bit) |
| Windows ODBC Data Source Administrator | 64-bit |

---

## How to connect Power BI to the Oracle PDB

### Prerequisites

1. **Oracle ODBC driver 64-bit** installed — `Oracle in OraDB21Home1` (comes with the Oracle 21c Enterprise Edition)
2. **Windows ODBC Data Source (64-bit)** at `C:\Windows\System32\odbcad32.exe`
3. Power BI Desktop installed

### Step 1 — Create the System DSN

1. Open **ODBC Data Sources (64-bit)**
2. **System DSN** tab → **Add**
3. Select **Oracle in OraDB21Home1** → **Finish**
4. Fill:
   - **Data Source Name:** `DairyGuard_PDB`
   - **TNS Service Name:** `localhost:1521/I_29686_MELISSA_DAIRYGUARD_DB`
   - **User ID:** `melissa_admin`
5. **Test Connection** → password: `<your_password>` (the PDB admin password — `melissa` per course lab convention)
6. **Connection successful** → **OK**

### Step 2 — Connect from Power BI Desktop

1. Open **Power BI Desktop**
2. **Home → Get Data → More... → Other → ODBC**
3. **Data Source Name (DSN):** `DairyGuard_PDB`
4. Click **OK**
5. On the credentials prompt → **Connect**
6. In the **Navigator** → expand **`MELISSA_ADMIN`** → select:
   - `DELIVERIES`, `QUALITY_TESTS`, `FARMERS`, `COOPERATIVES`, `COOLING_TANKS`, `GRADES`, `FARMER_PAYOUTS`, `AUDIT_LOG`
   - `VW_DELIVERY_QUALITY_REPORT`, `VW_DISTRICT_QUALITY_SUMMARY`, `VW_FARMER_PAYOUT_REPORT`
7. Click **Load**

### Step 3 — Refresh / re-query

- The dashboard is saved as `DairyGuard_Dashboard.pbix` — open it in Power BI Desktop
- Click **Home → Refresh** — pulls the latest data from the Oracle PDB

---

## Files in this folder

| File | What |
|---|---|
| `DairyGuard_Dashboard.pbix` | The Power BI dashboard file (4 KPI cards + 4 charts) |
| `screenshots/01_kpi_cards.png` | Screenshot — the 4 KPI cards |
| `screenshots/02_full_dashboard.png` | Screenshot — full dashboard (KPIs + charts + table) |
| `README.md` | This file |

---

## Security

- **Password handling** — the connection password is NOT stored in the `.pbix` file in plain text — Power BI stores credentials in the Windows Credential Manager. The README uses `<your_password>` placeholder — no secrets committed to Git.
- **Read-only** — the dashboard reads from tables and views. It does NOT write to the database. All DML is blocked at the PL/SQL layer (Phase VI triggers + access privileges).
- **Role of the PL/SQL layer** — the Phase VI weekday/holiday trigger (`TRG_DELIVERIES_BLOCK_DML`) and other triggers stay active regardless of the client. Power BI cannot bypass them.
- **Access privilege** — the connection uses `melissa_admin` — but if a low-privilege account were needed, `dairy_clerk` only has `SELECT` on the relevant tables/views, so Power BI would still be able to read the data without write capability.

---

## Screenshot descriptions

**`screenshots/01_kpi_cards.png`** — The 4 KPI cards at the top of the dashboard:
- Total Deliveries = 1.059K
- Total Litres = 18.67K
- Rejected Litres = 7.50K
- Active Farmers = 50

**`screenshots/02_full_dashboard.png`** — The full dashboard with:
- The 4 KPI cards
- Bar chart: Deliveries by Grade (low 429, medium 374, high 256)
- Line chart: Monthly Delivery Trend (Jan–Dec 2026)
- Bar chart: District Quality — Total Litres per district (Gasabo, Nyarugenge, Rwamagana, Bugesera, Kicukiro)
- Table: Top 10 Farmers by Litres (F001, F004, F015, ...)

---

## Verification

- The connection was tested via ODBC 64-bit — Test Connection: **Connection successful**
- The dashboard refreshes live against the PDB — the numbers match the Phase IV loaded data (1,059 deliveries, 50 farmers, etc.)
- The Phase VI weekday/holiday rule is enforced on the database side — attempting a DML via Power BI would raise `ORA-20500` and the attempt would be logged to `AUDIT_LOG` — the dashboard cannot circumvent the PL/SQL rules