-- Phase 3: Advanced SQL (CTEs, Window Functions, Retention Curve, Risk Scoring — PostgreSQL 16)

-- @name: 04_top_quartile_risky_active
WITH active_quartiles AS (
    SELECT
        "customerID" AS customer_id,
        "Contract" AS contract,
        "InternetService" AS internet_service,
        "TechSupport" AS tech_support,
        "PaymentMethod" AS payment_method,
        "tenure" AS tenure,
        "MonthlyCharges" AS monthly_charges,
        ROUND(("MonthlyCharges" * 12)::numeric, 2) AS annualized_revenue,
        NTILE(4) OVER (ORDER BY "MonthlyCharges") AS charge_quartile
    FROM customers
    WHERE "Churn_flag" = 0
)
SELECT
    customer_id,
    contract,
    internet_service,
    tech_support,
    payment_method,
    tenure,
    ROUND(monthly_charges::numeric, 2) AS monthly_charges,
    annualized_revenue,
    charge_quartile
FROM active_quartiles
WHERE charge_quartile = 4
  AND (
      contract = 'Month-to-month'
      OR internet_service = 'Fiber optic'
      OR payment_method = 'Electronic check'
  )
ORDER BY monthly_charges DESC;

-- @name: 04_segment_churn_ranking
WITH segment_stats AS (
    SELECT
        "Contract" AS contract,
        "InternetService" AS internet_service,
        COUNT(*) AS customer_count,
        SUM("Churn_flag") AS churned_count,
        ROUND((100.0 * SUM("Churn_flag") / COUNT(*))::numeric, 2) AS churn_pct,
        ROUND(SUM(CASE WHEN "Churn_flag" = 1 THEN "MonthlyCharges" ELSE 0 END)::numeric, 2) AS monthly_revenue_lost
    FROM customers
    GROUP BY "Contract", "InternetService"
    HAVING COUNT(*) >= 50
)
SELECT
    RANK() OVER (ORDER BY churn_pct DESC) AS churn_rank,
    DENSE_RANK() OVER (ORDER BY churn_pct DESC) AS churn_dense_rank,
    contract,
    internet_service,
    customer_count,
    churned_count,
    churn_pct,
    monthly_revenue_lost
FROM segment_stats
ORDER BY churn_rank, monthly_revenue_lost DESC;

-- @name: 04_running_churn_by_tenure
WITH tenure_churn AS (
    SELECT
        "tenure" AS tenure,
        COUNT(*) AS total_at_tenure,
        SUM("Churn_flag") AS churned_at_tenure
    FROM customers
    GROUP BY "tenure"
)
SELECT
    tenure,
    total_at_tenure,
    churned_at_tenure,
    SUM(churned_at_tenure) OVER (ORDER BY tenure ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_churned,
    ROUND(
        (100.0 * SUM(churned_at_tenure) OVER (ORDER BY tenure ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
        / (SELECT SUM("Churn_flag") FROM customers))::numeric,
        2
    ) AS cumulative_pct_of_all_churn
FROM tenure_churn
ORDER BY tenure;

-- @name: 04_retention_curve_by_bucket
SELECT
    "tenure_group" AS tenure_group,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN "Churn_flag" = 0 THEN 1 ELSE 0 END) AS active_customers,
    SUM("Churn_flag") AS churned_customers,
    ROUND((100.0 * SUM(CASE WHEN "Churn_flag" = 0 THEN 1 ELSE 0 END) / COUNT(*))::numeric, 2) AS retention_pct,
    ROUND((100.0 * SUM("Churn_flag") / COUNT(*))::numeric, 2) AS churn_pct
FROM customers
GROUP BY "tenure_group"
ORDER BY
    CASE "tenure_group"
        WHEN '0-12' THEN 1
        WHEN '13-24' THEN 2
        WHEN '25-48' THEN 3
        WHEN '49-72' THEN 4
        ELSE 5
    END;

-- @name: 04_risk_score_churn_rate
WITH scored_customers AS (
    SELECT
        "customerID" AS customer_id,
        "Churn_flag" AS churn_flag,
        "MonthlyCharges" AS monthly_charges,
        (CASE WHEN "Contract" = 'Month-to-month' THEN 1 ELSE 0 END)
        + (CASE WHEN "InternetService" = 'Fiber optic' THEN 1 ELSE 0 END)
        + (CASE WHEN "TechSupport" = 'No' THEN 1 ELSE 0 END)
        + (CASE WHEN "PaymentMethod" = 'Electronic check' THEN 1 ELSE 0 END)
        + (CASE WHEN "tenure" < 12 THEN 1 ELSE 0 END) AS risk_score
    FROM customers
)
SELECT
    risk_score,
    COUNT(*) AS customer_count,
    SUM(churn_flag) AS churned_count,
    ROUND((100.0 * SUM(churn_flag) / COUNT(*))::numeric, 2) AS churn_pct,
    ROUND(AVG(monthly_charges)::numeric, 2) AS avg_monthly_charges,
    ROUND(SUM(CASE WHEN churn_flag = 1 THEN monthly_charges ELSE 0 END)::numeric, 2) AS monthly_revenue_lost
FROM scored_customers
GROUP BY risk_score
ORDER BY risk_score;
