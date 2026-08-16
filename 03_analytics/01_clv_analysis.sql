 -- ============================================================
-- CUSTOMER LIFETIME VALUE (CLV) ANALYSIS
-- ============================================================

WITH customer_metrics AS (
    SELECT 
        c.customer_id,
        c.first_name || ' ' || c.last_name as customer_name,
        ca.acquisition_channel,
        ca.acquisition_date,
        COUNT(DISTINCT o.order_id) as order_count,
        SUM(o.total_amount) as lifetime_spend,
        AVG(o.total_amount) as avg_order_value,
        MIN(o.order_date) as first_order_date,
        MAX(o.order_date) as last_order_date,
        EXTRACT(DAY FROM (MAX(o.order_date) - MIN(o.order_date))) as customer_lifetime_days
    FROM customers c
    JOIN customer_acquisition ca ON c.customer_id = ca.customer_id
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'completed'
    GROUP BY c.customer_id, c.first_name, c.last_name, ca.acquisition_channel, ca.acquisition_date
)
SELECT 
    acquisition_channel,
    COUNT(customer_id) as customer_count,
    ROUND(AVG(lifetime_spend), 2) as avg_clv,
    ROUND(SUM(lifetime_spend), 2) as total_channel_value,
    ROUND(AVG(order_count), 1) as avg_orders_per_customer,
    ROUND(AVG(avg_order_value), 2) as avg_order_value,
    CASE 
        WHEN AVG(lifetime_spend) > 5000 THEN 'High Value Channel'
        WHEN AVG(lifetime_spend) > 2500 THEN 'Mid Value Channel'
        ELSE 'Standard Channel'
    END as channel_tier
FROM customer_metrics
GROUP BY acquisition_channel
ORDER BY avg_clv DESC;