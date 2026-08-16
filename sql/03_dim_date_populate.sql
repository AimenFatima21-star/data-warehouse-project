 
INSERT INTO dim_date (
    date_key,
    full_date,
    day_of_week,
    day_of_month,
    week_number,
    month_name,
    month_number,
    quarter,
    year,
    quarter_label,
    month_label,
    is_weekend,
    is_holiday,
    fiscal_year,
    fiscal_quarter
)
SELECT 
    TO_CHAR(d, 'YYYYMMDD')::INT as date_key,
    d as full_date,
    TO_CHAR(d, 'Day') as day_of_week,
    EXTRACT(DAY FROM d) as day_of_month,
    EXTRACT(WEEK FROM d) as week_number,
    TO_CHAR(d, 'Month') as month_name,
    EXTRACT(MONTH FROM d) as month_number,
    EXTRACT(QUARTER FROM d) as quarter,
    EXTRACT(YEAR FROM d) as year,
    'Q' || EXTRACT(QUARTER FROM d) as quarter_label,
    TO_CHAR(d, 'Mon YYYY') as month_label,
    CASE WHEN EXTRACT(DOW FROM d) IN (0, 6) THEN TRUE ELSE FALSE END as is_weekend,
    FALSE as is_holiday,
    CASE 
        WHEN EXTRACT(MONTH FROM d) >= 4 THEN EXTRACT(YEAR FROM d)
        ELSE EXTRACT(YEAR FROM d) - 1
    END as fiscal_year,
    CASE 
        WHEN EXTRACT(MONTH FROM d) BETWEEN 1 AND 3 THEN 4
        WHEN EXTRACT(MONTH FROM d) BETWEEN 4 AND 6 THEN 1
        WHEN EXTRACT(MONTH FROM d) BETWEEN 7 AND 9 THEN 2
        ELSE 3
    END as fiscal_quarter
FROM generate_series('2015-01-01'::DATE, '2030-12-31'::DATE, '1 day') AS d;

-- Verify
SELECT 'Date dimension populated!' as status, COUNT(*) as total_dates FROM dim_date;