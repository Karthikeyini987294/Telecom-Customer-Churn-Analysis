-- Phase 3: SQL Data-Quality Validation Checks (PostgreSQL 16)
-- Verifies record counts, duplicates, nulls, invalid values, and numeric ranges.

-- @name: 00b_data_quality_checks
SELECT 'total_rows' AS check_name, COUNT(*)::bigint AS metric_value,
       CASE WHEN COUNT(*) = 7043 THEN 'PASS' ELSE 'WARN' END AS status
FROM customers

UNION ALL

SELECT 'duplicate_customer_ids', COUNT(*) - COUNT(DISTINCT "customerID"),
       CASE WHEN COUNT(*) - COUNT(DISTINCT "customerID") = 0 THEN 'PASS' ELSE 'FAIL' END
FROM customers

UNION ALL

SELECT 'null_critical_fields',
       COUNT(*) FILTER (
           WHERE "customerID" IS NULL
              OR "tenure" IS NULL
              OR "MonthlyCharges" IS NULL
              OR "TotalCharges" IS NULL
              OR "Churn_flag" IS NULL
       ),
       CASE WHEN COUNT(*) FILTER (
           WHERE "customerID" IS NULL
              OR "tenure" IS NULL
              OR "MonthlyCharges" IS NULL
              OR "TotalCharges" IS NULL
              OR "Churn_flag" IS NULL
       ) = 0 THEN 'PASS' ELSE 'FAIL' END
FROM customers

UNION ALL

SELECT 'invalid_churn_flag_mismatch',
       COUNT(*) FILTER (
           WHERE ("Churn" = 'Yes' AND "Churn_flag" <> 1)
              OR ("Churn" = 'No' AND "Churn_flag" <> 0)
       ),
       CASE WHEN COUNT(*) FILTER (
           WHERE ("Churn" = 'Yes' AND "Churn_flag" <> 1)
              OR ("Churn" = 'No' AND "Churn_flag" <> 0)
       ) = 0 THEN 'PASS' ELSE 'FAIL' END
FROM customers

UNION ALL

SELECT 'negative_tenure_or_charges',
       COUNT(*) FILTER (
           WHERE "tenure" < 0 OR "MonthlyCharges" < 0 OR "TotalCharges" < 0
       ),
       CASE WHEN COUNT(*) FILTER (
           WHERE "tenure" < 0 OR "MonthlyCharges" < 0 OR "TotalCharges" < 0
       ) = 0 THEN 'PASS' ELSE 'FAIL' END
FROM customers

UNION ALL

SELECT 'uncollapsed_service_labels',
       COUNT(*) FILTER (
           WHERE "OnlineSecurity" = 'No internet service'
              OR "TechSupport" = 'No internet service'
              OR "MultipleLines" = 'No phone service'
       ),
       CASE WHEN COUNT(*) FILTER (
           WHERE "OnlineSecurity" = 'No internet service'
              OR "TechSupport" = 'No internet service'
              OR "MultipleLines" = 'No phone service'
       ) = 0 THEN 'PASS' ELSE 'FAIL' END
FROM customers;
