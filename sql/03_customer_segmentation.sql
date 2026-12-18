
-- =====================================================
-- CUSTOMER CHURN & RETENTION ANALYTICS
-- 03: CUSTOMER SEGMENTATION
-- =====================================================


-- 1. Churn by contract and tenure
SELECT
    Contract,
    CASE
        WHEN tenure <= 12 THEN '0-12 Months'
        WHEN tenure <= 24 THEN '13-24 Months'
        WHEN tenure <= 48 THEN '25-48 Months'
        ELSE '49-72 Months'
    END AS tenure_group,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END)
        AS churned_customers,
    ROUND(
        SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0
        / COUNT(*), 2
    ) AS churn_rate
FROM customers
GROUP BY Contract, tenure_group
ORDER BY churn_rate DESC;


-- 2. Identify high-churn segments using a CTE
WITH segment_analysis AS (
    SELECT
        Contract,
        CASE
            WHEN tenure <= 12 THEN '0-12 Months'
            WHEN tenure <= 24 THEN '13-24 Months'
            WHEN tenure <= 48 THEN '25-48 Months'
            ELSE '49-72 Months'
        END AS tenure_group,
        COUNT(*) AS total_customers,
        SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END)
            AS churned_customers,
        ROUND(
            SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0
            / COUNT(*), 2
        ) AS churn_rate
    FROM customers
    GROUP BY Contract, tenure_group
)
SELECT *
FROM segment_analysis
WHERE churn_rate >= 30
ORDER BY churn_rate DESC;
