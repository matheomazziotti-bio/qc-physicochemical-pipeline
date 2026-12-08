# Physicochemical QC Analytics & Relational Database Pipeline

A reproducible Python and SQLite pipeline for industrial Quality Control (QC) analytics, relational data modeling, and Statistical Process Control (SPC) applied to orange juice production.

## Overview
Industrial QC laboratories often rely on flat spreadsheets that introduce data redundancy, manual calculation errors, and delayed deviation detection. This project models a LIMS-inspired relational database and analytical workflow using synthetic, reproducible data (`seed=42`) benchmarked against **Japan Fruit Juice Association (JFJA)** reference specifications for two product lines:
* **`Orange_NFC`**: 100% single-strength natural orange juice.
* **`Orange_Conc_65`**: 65 °Brix orange juice concentrate (`Export-Japan-ClientA`).

## Relational Database Design (`sql/schema.sql`)
To ensure full laboratory traceability and data integrity, the SQLite database separates master catalogs from daily measurements across **5 normalized tables** with `PRIMARY KEY`, `FOREIGN KEY` (`PRAGMA foreign_keys = ON`), `CHECK` constraints, and ISO-8601 timestamps:

* **`analysts`**: QC personnel and assigned work shifts (`Morning`, `Afternoon`, `Night`).
* **`instruments`**: Analytical equipment catalog (`REF-01`, `TIT-01`, `PHM-01`) and calibration dates.
* **`specifications`**: Product-specific JFJA limits (`spec_min`, `spec_max`) for `brix`, `acidity`, and `ph`.
* **`batches`**: Production lot metadata, dates, and client export orders.
* **`qc_results`**: Central measurement log linked via 4 foreign keys.

> **Data Integrity Principle:** Derived metrics such as **Ratio (°Brix / Acidity)** are intentionally **not stored** as static values. Instead, they are computed dynamically via SQL (`GROUP BY` + `CASE WHEN`) to prevent inconsistencies when raw measurements are audited or updated.

## Key Analytical Findings
The synthetic dataset simulates 30 consecutive production days (30 batches, 90 measurements) with two realistic industrial root causes injected:

1. **Raw Material / Climate Deviation (OOS Detection via `INNER JOIN` + `WHERE`):**
   * `BATCH-2027-010` (`Orange_NFC`) recorded an Out-of-Specification (OOS) acidity of **1.02 % w/w** (USL: `0.95 % w/w`), which caused its dynamically calculated **Ratio** to drop to **11.59** (below the `12.5` JFJA minimum).
2. **Process Equipment Drift (Early OOT Detection via Shewhart SPC Chart):**
   * A progressive evaporator drift in `Orange_Conc_65` only triggered a standard OOS alert at `BATCH-2027-030` (**66.33 °Brix**, exceeding the `66.00 °Brix` USL).
   * By computing a process baseline ($\mu = 65.27$, $\pm 2\sigma$ warning limits) from the first 9 in-control batches, the Shewhart Control Chart detected the Out-of-Trend (OOT) shift at **`BATCH-2027-026`**—**4 batches earlier**, providing actionable lead time before losing the export lot.

![SPC Control Chart for Orange Concentrate 65 °Brix](reports/spc_brix_drift.png)

## Repository Structure
```text
qc-physicochemical-pipeline/
├── data/
│   └── qc_lab.db                  # Generated SQLite relational database
├── notebooks/
│   ├── 01_db_setup.ipynb          # Schema execution, master catalogs & synthetic data generator
│   └── 02_qc_sql_analysis.ipynb   # SQL OOS queries, dynamic CoA/Ratio & SPC control chart
├── reports/
│   └── spc_brix_drift.png         # Exported Shewhart Control Chart
├── sql/
│   └── schema.sql                 # Normalized 5-table SQLite schema
└── README.md

Tech Stack
Language & Analytics: Python 3.10+, pandas, numpy, matplotlib

Database & Querying: SQLite (sqlite3), SQL (CREATE TABLE, INSERT, INNER JOIN, WHERE, GROUP BY, CASE WHEN)

Environment: Jupyter Notebook, Miniconda, Git/GitHub

How to Reproduce
Clone this repository and activate your Python environment with pandas, numpy, and matplotlib.

Run notebooks/01_db_setup.ipynb to build data/qc_lab.db from sql/schema.sql and populate the 30 synthetic batches (seed=42).

Run notebooks/02_qc_sql_analysis.ipynb to execute the SQL OOS/CoA queries and regenerate the SPC control chart in reports/spc_brix_drift.png.