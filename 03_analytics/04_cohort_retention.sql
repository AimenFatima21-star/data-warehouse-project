-- ============================================================
-- CUSTOMER COHORT RETENTION ANALYSIS
-- ============================================================

WITH first_order AS (
    SELECT 
        customer_id,
        MIN(order_date) as first_order_date,
        DATE_TRUNC('month', MIN(order_date)) as cohort_month
    FROM orders
    WHERE order_status = 'completed'
    GROUP BY customer_id
),
cohort_activity AS (
    SELECT 
        fo.cohort_month,
        fo.customer_id,
        DATE_TRUNC('month', o.order_date) as activity_month,
        EXTRACT(MONTH FROM AGE(DATE_TRUNC('month', o.order_date), fo.cohort_month)) as month_number,
        SUM(o.total_amount) as monthly_spend,
        COUNT(DISTINCT o.order_id) as monthly_orders
    FROM first_order fo
    JOIN orders o ON fo.customer_id = o.customer_id
    WHERE o.order_status = 'completed'
    GROUP BY fo.cohort_month, fo.customer_id, DATE_TRUNC('month', o.order_date)
)
SELECT 
    TO_CHAR(cohort_month, 'Mon YYYY') as cohort_month_label,
    month_number as months_since_acquisition,
    COUNT(DISTINCT customer_id) as active_customers,
    ROUND(COUNT(DISTINCT customer_id) * 100.0 / FIRST_VALUE(COUNT(DISTINCT customer_id)) OVER (
        PARTITION BY cohort_month 
        ORDER BY month_number
    ), 2) as retention_pct,
    ROUND(SUM(monthly_spend), 2) as monthly_revenue,
    ROUND(AVG(monthly_spend), 2) as avg_customer_spend,
    CASE 
        WHEN month_number = 0 THEN 'Acquisition Month'
        WHEN month_number BETWEEN 1 AND 3 THEN 'Early Retention'
        WHEN month_number BETWEEN 4 AND 6 THEN 'Mid Retention'
        WHEN month_number > 6 THEN 'Long Term'
    END as retention_stage
FROM cohort_activity
WHERE cohort_month >= '2025-01-01'
GROUP BY cohort_month, month_number
ORDER BY cohort_month, month_number;