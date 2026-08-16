-- ============================================================
-- PRODUCT RETURN RATE ANALYSIS
-- ============================================================

WITH product_returns AS (
    SELECT 
        p.product_id,
        p.product_name,
        c.category_name as category,
        COUNT(DISTINCT o.order_id) as total_orders,
        COUNT(DISTINCT r.return_id) as return_count,
        COALESCE(COUNT(DISTINCT r.return_id) * 100.0 / NULLIF(COUNT(DISTINCT o.order_id), 0), 0) as return_rate,
        SUM(o.total_amount) as total_revenue,
        SUM(COALESCE(r.refund_amount, 0)) as total_refunds
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    JOIN orders o ON oi.order_id = o.order_id
    LEFT JOIN order_returns r ON oi.order_item_id = r.order_item_id
    LEFT JOIN categories c ON p.category_id = c.category_id
    WHERE o.order_status IN ('completed', 'returned')
    GROUP BY p.product_id, p.product_name, c.category_name
)
SELECT 
    product_id,
    product_name,
    category,
    ROUND(return_rate, 2) as return_rate_pct,
    total_orders,
    return_count,
    ROUND(total_revenue, 2) as total_revenue,
    ROUND(total_refunds, 2) as total_refunds,
    RANK() OVER (PARTITION BY category ORDER BY return_rate DESC) as category_return_rank,
    CASE 
        WHEN return_rate > 20 THEN 'CRITICAL'
        WHEN return_rate > 10 THEN 'HIGH'
        WHEN return_rate > 5 THEN 'MODERATE'
        ELSE 'LOW'
    END as return_severity
FROM product_returns
WHERE return_rate > 0
ORDER BY return_rate DESC;