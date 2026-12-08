-- Phase 3: Segment-Level Churn & Revenue Lost Analysis (PostgreSQL 16)

-- @name: 02_segment_analysis
WITH segment_metrics AS (
    SELECT 'Contract' AS dimension, "Contract" AS segment,
           COUNT(*) AS customer_count,
           SUM("Churn_flag") AS churned_count,
           ROUND((100.0 * SUM("Churn_flag") / COUNT(*))::numeric, 2) AS churn_pct,
           ROUND(SUM(CASE WHEN "Churn_flag" = 1 THEN "MonthlyCharges" ELSE 0 END)::numeric, 2) AS monthly_revenue_lost
    FROM customers GROUP BY "Contract"

    UNION ALL

    SELECT 'tenure_group', "tenure_group",
           COUNT(*), SUM("Churn_flag"),
           ROUND((100.0 * SUM("Churn_flag") / COUNT(*))::numeric, 2),
           ROUND(SUM(CASE WHEN "Churn_flag" = 1 THEN "MonthlyCharges" ELSE 0 END)::numeric, 2)
    FROM customers GROUP BY "tenure_group"

    UNION ALL

    SELECT 'InternetService', "InternetService",
           COUNT(*), SUM("Churn_flag"),
           ROUND((100.0 * SUM("Churn_flag") / COUNT(*))::numeric, 2),
           ROUND(SUM(CASE WHEN "Churn_flag" = 1 THEN "MonthlyCharges" ELSE 0 END)::numeric, 2)
    FROM customers GROUP BY "InternetService"

    UNION ALL

    SELECT 'PaymentMethod', "PaymentMethod",
           COUNT(*), SUM("Churn_flag"),
           ROUND((100.0 * SUM("Churn_flag") / COUNT(*))::numeric, 2),
           ROUND(SUM(CASE WHEN "Churn_flag" = 1 THEN "MonthlyCharges" ELSE 0 END)::numeric, 2)
    FROM customers GROUP BY "PaymentMethod"

    UNION ALL

    SELECT 'TechSupport', "TechSupport",
           COUNT(*), SUM("Churn_flag"),
           ROUND((100.0 * SUM("Churn_flag") / COUNT(*))::numeric, 2),
           ROUND(SUM(CASE WHEN "Churn_flag" = 1 THEN "MonthlyCharges" ELSE 0 END)::numeric, 2)
    FROM customers GROUP BY "TechSupport"

    UNION ALL

    SELECT 'OnlineSecurity', "OnlineSecurity",
           COUNT(*), SUM("Churn_flag"),
           ROUND((100.0 * SUM("Churn_flag") / COUNT(*))::numeric, 2),
           ROUND(SUM(CASE WHEN "Churn_flag" = 1 THEN "MonthlyCharges" ELSE 0 END)::numeric, 2)
    FROM customers GROUP BY "OnlineSecurity"

    UNION ALL

    SELECT 'PaperlessBilling', "PaperlessBilling",
           COUNT(*), SUM("Churn_flag"),
           ROUND((100.0 * SUM("Churn_flag") / COUNT(*))::numeric, 2),
           ROUND(SUM(CASE WHEN "Churn_flag" = 1 THEN "MonthlyCharges" ELSE 0 END)::numeric, 2)
    FROM customers GROUP BY "PaperlessBilling"

    UNION ALL

    SELECT 'SeniorCitizen', "SeniorCitizen",
           COUNT(*), SUM("Churn_flag"),
           ROUND((100.0 * SUM("Churn_flag") / COUNT(*))::numeric, 2),
           ROUND(SUM(CASE WHEN "Churn_flag" = 1 THEN "MonthlyCharges" ELSE 0 END)::numeric, 2)
    FROM customers GROUP BY "SeniorCitizen"

    UNION ALL

    SELECT 'Partner', "Partner",
           COUNT(*), SUM("Churn_flag"),
           ROUND((100.0 * SUM("Churn_flag") / COUNT(*))::numeric, 2),
           ROUND(SUM(CASE WHEN "Churn_flag" = 1 THEN "MonthlyCharges" ELSE 0 END)::numeric, 2)
    FROM customers GROUP BY "Partner"

    UNION ALL

    SELECT 'Dependents', "Dependents",
           COUNT(*), SUM("Churn_flag"),
           ROUND((100.0 * SUM("Churn_flag") / COUNT(*))::numeric, 2),
           ROUND(SUM(CASE WHEN "Churn_flag" = 1 THEN "MonthlyCharges" ELSE 0 END)::numeric, 2)
    FROM customers GROUP BY "Dependents"
)
SELECT *
FROM segment_metrics
ORDER BY dimension, churn_pct DESC;

-- @name: 02_combined_segment_ranking
SELECT
    "Contract" AS contract,
    "InternetService" AS internet_service,
    "TechSupport" AS tech_support,
    COUNT(*) AS customer_count,
    SUM("Churn_flag") AS churned_count,
    ROUND((100.0 * SUM("Churn_flag") / COUNT(*))::numeric, 2) AS churn_pct,
    ROUND(AVG("MonthlyCharges")::numeric, 2) AS avg_monthly_charges,
    ROUND(SUM(CASE WHEN "Churn_flag" = 1 THEN "MonthlyCharges" ELSE 0 END)::numeric, 2) AS monthly_revenue_lost
FROM customers
GROUP BY "Contract", "InternetService", "TechSupport"
HAVING COUNT(*) >= 50
ORDER BY churn_pct DESC, monthly_revenue_lost DESC;
