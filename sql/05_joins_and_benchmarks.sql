-- Phase 3: Multi-CTE & Join Analysis (INNER JOIN, LEFT JOIN, FULL OUTER JOIN — PostgreSQL 16)

-- @name: 05_inner_join_contract_benchmark
WITH segment_benchmark AS (
    SELECT
        "Contract" AS contract,
        "InternetService" AS internet_service,
        ROUND(AVG("MonthlyCharges")::numeric, 2) AS segment_avg_charge,
        ROUND((100.0 * SUM("Churn_flag") / COUNT(*))::numeric, 2) AS segment_churn_pct
    FROM customers
    GROUP BY "Contract", "InternetService"
)
SELECT
    c."customerID" AS customer_id,
    c."Contract" AS contract,
    c."InternetService" AS internet_service,
    c."tenure" AS tenure,
    ROUND(c."MonthlyCharges"::numeric, 2) AS monthly_charges,
    b.segment_avg_charge,
    ROUND((c."MonthlyCharges" - b.segment_avg_charge)::numeric, 2) AS charge_above_segment_avg,
    b.segment_churn_pct
FROM customers c
INNER JOIN segment_benchmark b
    ON c."Contract" = b.contract
   AND c."InternetService" = b.internet_service
WHERE c."Churn_flag" = 0
  AND c."MonthlyCharges" > b.segment_avg_charge
  AND b.segment_churn_pct >= 25.0
ORDER BY charge_above_segment_avg DESC, b.segment_churn_pct DESC;

-- @name: 05_left_join_tenure_churn_vs_active
WITH all_cohorts AS (
    SELECT
        "tenure_group" AS tenure_group,
        COUNT(*) AS total_customers,
        ROUND(SUM("MonthlyCharges")::numeric, 2) AS total_monthly_revenue
    FROM customers
    GROUP BY "tenure_group"
),
churned_cohorts AS (
    SELECT
        "tenure_group" AS tenure_group,
        COUNT(*) AS churned_customers,
        ROUND(SUM("MonthlyCharges")::numeric, 2) AS monthly_revenue_lost,
        ROUND(AVG("MonthlyCharges")::numeric, 2) AS avg_churned_charge
    FROM customers
    WHERE "Churn_flag" = 1
    GROUP BY "tenure_group"
)
SELECT
    a.tenure_group,
    a.total_customers,
    COALESCE(ch.churned_customers, 0) AS churned_customers,
    ROUND((100.0 * COALESCE(ch.churned_customers, 0) / a.total_customers)::numeric, 2) AS churn_pct,
    a.total_monthly_revenue,
    COALESCE(ch.monthly_revenue_lost, 0.00) AS monthly_revenue_lost,
    COALESCE(ch.avg_churned_charge, 0.00) AS avg_churned_charge
FROM all_cohorts a
LEFT JOIN churned_cohorts ch
    ON a.tenure_group = ch.tenure_group
ORDER BY
    CASE a.tenure_group
        WHEN '0-12' THEN 1
        WHEN '13-24' THEN 2
        WHEN '25-48' THEN 3
        WHEN '49-72' THEN 4
        ELSE 5
    END;

-- @name: 05_full_outer_join_payment_vs_contract
WITH retained_stats AS (
    SELECT
        "Contract" AS contract,
        "PaymentMethod" AS payment_method,
        COUNT(*) AS retained_count,
        ROUND(AVG("MonthlyCharges")::numeric, 2) AS retained_avg_charge
    FROM customers
    WHERE "Churn_flag" = 0
    GROUP BY "Contract", "PaymentMethod"
),
churned_stats AS (
    SELECT
        "Contract" AS contract,
        "PaymentMethod" AS payment_method,
        COUNT(*) AS churned_count,
        ROUND(AVG("MonthlyCharges")::numeric, 2) AS churned_avg_charge
    FROM customers
    WHERE "Churn_flag" = 1
    GROUP BY "Contract", "PaymentMethod"
)
SELECT
    COALESCE(r.contract, ch.contract) AS contract,
    COALESCE(r.payment_method, ch.payment_method) AS payment_method,
    COALESCE(r.retained_count, 0) AS retained_count,
    COALESCE(ch.churned_count, 0) AS churned_count,
    ROUND(
        (100.0 * COALESCE(ch.churned_count, 0)
        / NULLIF(COALESCE(r.retained_count, 0) + COALESCE(ch.churned_count, 0), 0))::numeric,
        2
    ) AS churn_pct,
    r.retained_avg_charge,
    ch.churned_avg_charge
FROM retained_stats r
FULL OUTER JOIN churned_stats ch
    ON r.contract = ch.contract
   AND r.payment_method = ch.payment_method
ORDER BY churn_pct DESC, churned_count DESC;
