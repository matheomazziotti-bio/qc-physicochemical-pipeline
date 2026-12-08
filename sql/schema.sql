-- Enable foreign key enforcement in SQLite (put this at the top of schema.sql)
PRAGMA foreign_keys = ON;

-- 1. QC Analysts catalog
CREATE TABLE analysts (
    analyst_id TEXT PRIMARY KEY,
    full_name TEXT NOT NULL,
    shift TEXT NOT NULL CHECK (shift IN ('Morning', 'Afternoon', 'Night'))
);

-- 2. Analytical instruments catalog
CREATE TABLE instruments (
    instrument_id TEXT PRIMARY KEY,
    instrument_type TEXT NOT NULL,
    model TEXT NOT NULL,
    last_calibration_date TEXT NOT NULL  -- ISO-8601 format: 'YYYY-MM-DD'
);

-- 3. Product specifications (based on JFJA reference ranges)
CREATE TABLE specifications (
    spec_id TEXT PRIMARY KEY,
    product_type TEXT NOT NULL CHECK (product_type IN ('Orange_NFC', 'Orange_Conc_65')),
    parameter_name TEXT NOT NULL CHECK (parameter_name IN ('brix', 'acidity', 'ph')),
    unit TEXT NOT NULL,
    spec_min REAL NOT NULL,
    spec_max REAL NOT NULL,
    CHECK (spec_max > spec_min)
);

-- 4. Production batches
CREATE TABLE batches (
    batch_id TEXT PRIMARY KEY,
    product_type TEXT NOT NULL CHECK (product_type IN ('Orange_NFC', 'Orange_Conc_65')),
    production_date TEXT NOT NULL,       -- ISO-8601 format: 'YYYY-MM-DD'
    client_order TEXT                    -- Optional: e.g., 'Export-Japan-ClientA'
);

-- 5. Daily QC measurements (central fact/event table)
CREATE TABLE qc_results (
    result_id INTEGER PRIMARY KEY AUTOINCREMENT,
    batch_id TEXT NOT NULL,
    spec_id TEXT NOT NULL,
    instrument_id TEXT NOT NULL,
    analyst_id TEXT NOT NULL,
    analysis_timestamp TEXT NOT NULL,  -- ISO-8601: 'YYYY-MM-DD HH:MM:SS'
    measured_value REAL NOT NULL,

    -- Foreign key constraints ensuring full lab traceability
    FOREIGN KEY (batch_id) REFERENCES batches(batch_id),
    FOREIGN KEY (spec_id) REFERENCES specifications(spec_id),
    FOREIGN KEY (instrument_id) REFERENCES instruments(instrument_id),
    FOREIGN KEY (analyst_id) REFERENCES analysts(analyst_id)
);