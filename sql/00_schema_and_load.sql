-- Phase 3: PostgreSQL 16 Schema Definition for the cleaned Telco Customer Churn dataset.
-- Rebuilds the `customers` table in PostgreSQL (`churn_db`).
--
-- Run via `python -m src.run_sql` after starting Docker (`docker compose up -d`).

DROP TABLE IF EXISTS customers CASCADE;

CREATE TABLE customers (
    "customerID"          TEXT PRIMARY KEY,
    "gender"              TEXT NOT NULL,
    "SeniorCitizen"       TEXT NOT NULL,
    "Partner"             TEXT NOT NULL,
    "Dependents"          TEXT NOT NULL,
    "tenure"              INTEGER NOT NULL CHECK ("tenure" >= 0),
    "PhoneService"        TEXT NOT NULL,
    "MultipleLines"       TEXT NOT NULL,
    "InternetService"     TEXT NOT NULL,
    "OnlineSecurity"      TEXT NOT NULL,
    "OnlineBackup"        TEXT NOT NULL,
    "DeviceProtection"    TEXT NOT NULL,
    "TechSupport"         TEXT NOT NULL,
    "StreamingTV"         TEXT NOT NULL,
    "StreamingMovies"     TEXT NOT NULL,
    "Contract"            TEXT NOT NULL,
    "PaperlessBilling"    TEXT NOT NULL,
    "PaymentMethod"       TEXT NOT NULL,
    "MonthlyCharges"      NUMERIC(10, 2) NOT NULL CHECK ("MonthlyCharges" >= 0),
    "TotalCharges"        NUMERIC(12, 2) NOT NULL CHECK ("TotalCharges" >= 0),
    "Churn"               TEXT NOT NULL CHECK ("Churn" IN ('Yes', 'No')),
    "Churn_flag"          INTEGER NOT NULL CHECK ("Churn_flag" IN (0, 1)),
    "tenure_group"        TEXT NOT NULL,
    "charge_segment"      TEXT NOT NULL,
    "num_services"        INTEGER NOT NULL CHECK ("num_services" BETWEEN 0 AND 6),
    "has_support_bundle"  TEXT NOT NULL CHECK ("has_support_bundle" IN ('Yes', 'No'))
);

CREATE INDEX idx_customers_churn ON customers ("Churn_flag");
CREATE INDEX idx_customers_contract ON customers ("Contract");
CREATE INDEX idx_customers_tenure_group ON customers ("tenure_group");
CREATE INDEX idx_customers_internet ON customers ("InternetService");
