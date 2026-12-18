-- =====================================================
-- CUSTOMER CHURN & RETENTION ANALYTICS
-- 01: DATA VALIDATION
-- Database: customer_churn_db
-- Table: customers
-- =====================================================

-- 1. Total number of customers
SELECT COUNT(*) AS total_customers
FROM customers;


-- 2. Check unique customer IDs
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customerID) AS unique_customers
FROM customers;


-- 3. Check churn distribution
SELECT
    Churn,
    COUNT(*) AS customer_count,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM customers),
        2
    ) AS percentage
FROM customers
GROUP BY Churn
ORDER BY Churn;


-- 4. Check missing values
SELECT
    COUNT(*) FILTER (WHERE customerID IS NULL) AS missing_customer_ids,
    COUNT(*) FILTER (WHERE MonthlyCharges IS NULL) AS missing_monthly_charges,
    COUNT(*) FILTER (WHERE TotalCharges IS NULL) AS missing_total_charges,
    COUNT(*) FILTER (WHERE Churn IS NULL) AS missing_churn_values
FROM customers;


-- 5. Inspect sample records
SELECT *
FROM customers
LIMIT 10;