-- Phase 3: Revenue at Risk & Annualized Revenue Lost (PostgreSQL 16)

-- @name: 03_revenue_at_risk_summary
SELECT
    'Churned Customers (Already Lost)' AS cohort,
    COUNT(*) AS customer_count,
    ROUND(SUM("MonthlyCharges")::numeric, 2) AS monthly_revenue,
    ROUND(SUM("MonthlyCharges" * 12)::numeric, 2) AS annualized_revenue,
    ROUND(AVG("MonthlyCharges" * "tenure")::numeric, 2) AS avg_clv_proxy,
    ROUND(SUM("MonthlyCharges" * "tenure")::numeric, 2) AS total_clv_proxy
FROM customers
WHERE "Churn_flag" = 1

UNION ALL

SELECT
    'Active Month-to-Month High-Charge (At Risk)' AS cohort,
    COUNT(*) AS customer_count,
    ROUND(SUM("MonthlyCharges")::numeric, 2) AS monthly_revenue,
    ROUND(SUM("MonthlyCharges" * 12)::numeric, 2) AS annualized_revenue,
    ROUND(AVG("MonthlyCharges" * "tenure")::numeric, 2) AS avg_clv_proxy,
    ROUND(SUM("MonthlyCharges" * "tenure")::numeric, 2) AS total_clv_proxy
FROM customers
WHERE "Churn_flag" = 0
  AND "Contract" = 'Month-to-month'
  AND "charge_segment" = 'High';

-- @name: 03_high_risk_active_customers
SELECT
    "customerID" AS customer_id,
    "tenure" AS tenure,
    "tenure_group" AS tenure_group,
    "Contract" AS contract,
    "InternetService" AS internet_service,
    "TechSupport" AS tech_support,
    "PaymentMethod" AS payment_method,
    ROUND("MonthlyCharges"::numeric, 2) AS monthly_charges,
    ROUND(("MonthlyCharges" * 12)::numeric, 2) AS annualized_revenue_at_risk,
    ROUND(("MonthlyCharges" * "tenure")::numeric, 2) AS clv_proxy
FROM customers
WHERE "Churn_flag" = 0
  AND "Contract" = 'Month-to-month'
  AND "charge_segment" = 'High'
ORDER BY "MonthlyCharges" DESC, clv_proxy DESC;
