
-- =====================================================
-- CUSTOMER CHURN & RETENTION ANALYTICS
-- 04: ADVANCED SQL ANALYSIS
-- Techniques: CTEs, RANK, DENSE_RANK,
-- ROW_NUMBER, PARTITION BY, window aggregates
-- =====================================================


-- 1. Rank customer segments by churn rate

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
SELECT
    *,
    RANK() OVER (ORDER BY churn_rate DESC) AS churn_rank
FROM segment_analysis
ORDER BY churn_rank;


-- 2. Compare ranking functions

WITH segment_analysis AS (
    SELECT
        Contract,
        CASE
            WHEN tenure <= 12 THEN '0-12 Months'
            WHEN tenure <= 24 THEN '13-24 Months'
            WHEN tenure <= 48 THEN '25-48 Months'
            ELSE '49-72 Months'
        END AS tenure_group,
        ROUND(
            SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0
            / COUNT(*), 2
        ) AS churn_rate
    FROM customers
    GROUP BY Contract, tenure_group
)
SELECT
    Contract,
    tenure_group,
    churn_rate,
    RANK() OVER (
        ORDER BY churn_rate DESC
    ) AS rank_position,
    DENSE_RANK() OVER (
        ORDER BY churn_rate DESC
    ) AS dense_rank_position,
    ROW_NUMBER() OVER (
        ORDER BY churn_rate DESC, Contract, tenure_group
    ) AS row_position
FROM segment_analysis
ORDER BY churn_rate DESC, Contract, tenure_group;


-- 3. Rank tenure groups within each contract type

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
        ROUND(
            SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0
            / COUNT(*), 2
        ) AS churn_rate
    FROM customers
    GROUP BY Contract, tenure_group
)
SELECT
    Contract,
    tenure_group,
    total_customers,
    churn_rate,
    RANK() OVER (
        PARTITION BY Contract
        ORDER BY churn_rate DESC
    ) AS rank_within_contract
FROM segment_analysis
ORDER BY Contract, rank_within_contract;


-- 4. Compare each tenure group's churn rate
-- against the average of its contract's tenure groups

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
        ROUND(
            SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0
            / COUNT(*), 2
        ) AS churn_rate
    FROM customers
    GROUP BY Contract, tenure_group
)
SELECT
    Contract,
    tenure_group,
    total_customers,
    churn_rate,
    ROUND(
        AVG(churn_rate) OVER (PARTITION BY Contract), 2
    ) AS contract_average_churn,
    ROUND(
        churn_rate - AVG(churn_rate) OVER (PARTITION BY Contract), 2
    ) AS difference_from_average
FROM segment_analysis
ORDER BY Contract, churn_rate DESC;
