
-- =====================================================
-- CUSTOMER CHURN & RETENTION ANALYTICS
-- 05: REVENUE ANALYSIS
-- =====================================================

-- 1. Overall monthly charges associated with churn

SELECT
    ROUND(SUM(MonthlyCharges), 2) AS total_monthly_revenue,

    ROUND(
        SUM(MonthlyCharges) FILTER (WHERE Churn = 'No'), 2
    ) AS retained_monthly_revenue,

    ROUND(
        SUM(MonthlyCharges) FILTER (WHERE Churn = 'Yes'), 2
    ) AS churned_monthly_revenue,

    ROUND(
        SUM(MonthlyCharges) FILTER (WHERE Churn = 'Yes') * 100.0
        / SUM(MonthlyCharges), 2
    ) AS churned_revenue_percentage

FROM customers;


-- 2. Revenue associated with churn by contract

SELECT
    Contract,
    COUNT(*) AS total_customers,

    COUNT(*) FILTER (WHERE Churn = 'Yes')
        AS churned_customers,

    ROUND(
        SUM(MonthlyCharges) FILTER (WHERE Churn = 'Yes'), 2
    ) AS churned_monthly_charges,

    ROUND(
        SUM(MonthlyCharges) FILTER (WHERE Churn = 'Yes') * 100.0
        / SUM(MonthlyCharges), 2
    ) AS churned_charge_percentage

FROM customers
GROUP BY Contract
ORDER BY churned_monthly_charges DESC;
