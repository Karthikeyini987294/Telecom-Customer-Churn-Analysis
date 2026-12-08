-- Phase 3: Overall Churn & Revenue KPIs (PostgreSQL 16)

-- @name: 01_churn_overview
SELECT
    COUNT(*) AS total_customers,
    SUM("Churn_flag") AS churned_customers,
    SUM(CASE WHEN "Churn_flag" = 0 THEN 1 ELSE 0 END) AS retained_customers,
    ROUND((100.0 * SUM("Churn_flag") / COUNT(*))::numeric, 2) AS overall_churn_pct,
    ROUND(SUM("MonthlyCharges")::numeric, 2) AS total_monthly_revenue,
    ROUND(SUM(CASE WHEN "Churn_flag" = 1 THEN "MonthlyCharges" ELSE 0 END)::numeric, 2) AS monthly_revenue_lost,
    ROUND(
        (100.0 * SUM(CASE WHEN "Churn_flag" = 1 THEN "MonthlyCharges" ELSE 0 END) / SUM("MonthlyCharges"))::numeric,
        2
    ) AS pct_monthly_revenue_lost
FROM customers;

-- @name: 01_churned_vs_retained
SELECT
    "Churn" AS churn,
    COUNT(*) AS customer_count,
    ROUND((100.0 * COUNT(*) / (SELECT COUNT(*) FROM customers))::numeric, 2) AS pct_of_customers,
    ROUND(AVG("tenure")::numeric, 2) AS avg_tenure_months,
    ROUND(AVG("MonthlyCharges")::numeric, 2) AS avg_monthly_charges,
    ROUND(AVG("TotalCharges")::numeric, 2) AS avg_total_charges,
    ROUND(AVG("num_services")::numeric, 2) AS avg_num_services
FROM customers
GROUP BY "Churn"
ORDER BY "Churn" DESC;
