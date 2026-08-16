-- ============================================================
-- DAILY SALES DASHBOARD
-- ============================================================

WITH daily_metrics AS (
    SELECT 
        d.full_date,
        d.day_of_week,
        d.month_name,
        d.quarter_label,
        d.year,
        SUM(f.sales_amount) as daily_sales,
        COUNT(DISTINCT f.order_number) as daily_orders,
        COUNT(DISTINCT f.customer_key) as daily_customers,
        SUM(f.quantity_sold) as daily_units
    FROM fact_sales f
    JOIN dim_date d ON f.date_key = d.date_key
    GROUP BY d.full_date, d.day_of_week, d.month_name, d.quarter_label, d.year
)
SELECT 
    full_date,
    TO_CHAR(full_date, 'Day') as day_name,
    ROUND(daily_sales, 2) as daily_sales,
    daily_orders,
    daily_customers,
    ROUND(AVG(daily_sales) OVER (
        ORDER BY full_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ), 2) as rolling_7day_avg,
    ROUND(LAG(daily_sales, 7) OVER (ORDER BY full_date), 2) as sales_7d_ago,
    ROUND((daily_sales - LAG(daily_sales, 7) OVER (ORDER BY full_date)) / NULLIF(LAG(daily_sales, 7) OVER (ORDER BY full_date), 0) * 100, 2) as wow_growth_pct,
    RANK() OVER (ORDER BY daily_sales DESC) as daily_rank,
    CASE 
        WHEN daily_sales > AVG(daily_sales) OVER (ORDER BY full_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) * 1.2 THEN 'EXCELLENT'
        WHEN daily_sales > AVG(daily_sales) OVER (ORDER BY full_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) THEN 'ABOVE AVERAGE'
        WHEN daily_sales > AVG(daily_sales) OVER (ORDER BY full_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) * 0.8 THEN 'AVERAGE'
        ELSE 'BELOW AVERAGE'
    END as performance_rating
FROM daily_metrics
WHERE full_date >= CURRENT_DATE - INTERVAL '30 days'
ORDER BY full_date DESC;