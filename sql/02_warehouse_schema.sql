 
-- 1. DATE DIMENSION
CREATE TABLE dim_date (
    date_key INT PRIMARY KEY,
    full_date DATE NOT NULL UNIQUE,
    day_of_week VARCHAR(10),
    day_of_month INT,
    week_number INT,
    month_name VARCHAR(10),
    month_number INT,
    quarter INT,
    year INT,
    quarter_label VARCHAR(10),
    month_label VARCHAR(10),
    is_weekend BOOLEAN DEFAULT FALSE,
    is_holiday BOOLEAN DEFAULT FALSE,
    holiday_name VARCHAR(50),
    fiscal_year INT,
    fiscal_quarter INT
);

-- 2. CUSTOMER DIMENSION (SCD Type 2)
CREATE TABLE dim_customer (
    customer_key INT PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    phone VARCHAR(20),
    address VARCHAR(200),
    city VARCHAR(50),
    state VARCHAR(2),
    zip_code VARCHAR(10),
    acquisition_channel VARCHAR(50),
    acquisition_date DATE,
    customer_segment VARCHAR(20),
    lifetime_value DECIMAL(12,2),
    effective_date DATE NOT NULL,
    end_date DATE,
    current_flag BOOLEAN DEFAULT TRUE,
    etl_load_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. PRODUCT DIMENSION (SCD Type 2)
CREATE TABLE dim_product (
    product_key INT PRIMARY KEY,
    product_id VARCHAR(20) NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    description VARCHAR(500),
    category VARCHAR(50),
    subcategory VARCHAR(50),
    brand VARCHAR(50),
    supplier VARCHAR(100),
    unit_price DECIMAL(10,2),
    unit_cost DECIMAL(10,2),
    product_status VARCHAR(20),
    effective_date DATE NOT NULL,
    end_date DATE,
    current_flag BOOLEAN DEFAULT TRUE,
    etl_load_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. STORE DIMENSION
CREATE TABLE dim_store (
    store_key INT PRIMARY KEY,
    store_id VARCHAR(20) NOT NULL,
    store_name VARCHAR(100) NOT NULL,
    address VARCHAR(200),
    city VARCHAR(50),
    state VARCHAR(2),
    region VARCHAR(50),
    store_type VARCHAR(20),
    manager_name VARCHAR(100),
    open_date DATE,
    etl_load_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 5. FACT SALES TABLE
CREATE TABLE fact_sales (
    sales_key BIGSERIAL PRIMARY KEY,
    customer_key INT NOT NULL,
    product_key INT NOT NULL,
    date_key INT NOT NULL,
    store_key INT NOT NULL,
    sales_amount DECIMAL(12,2) NOT NULL CHECK (sales_amount >= 0),
    quantity_sold INT NOT NULL CHECK (quantity_sold >= 0),
    discount_amount DECIMAL(12,2) DEFAULT 0 CHECK (discount_amount >= 0),
    profit_amount DECIMAL(12,2) NOT NULL,
    cost_amount DECIMAL(12,2) NOT NULL,
    tax_amount DECIMAL(12,2) DEFAULT 0,
    order_number VARCHAR(20) NOT NULL,
    invoice_number VARCHAR(20),
    return_flag BOOLEAN DEFAULT FALSE,
    etl_load_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    etl_source_system VARCHAR(50),
    FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key),
    FOREIGN KEY (product_key) REFERENCES dim_product(product_key),
    FOREIGN KEY (date_key) REFERENCES dim_date(date_key),
    FOREIGN KEY (store_key) REFERENCES dim_store(store_key)
);

-- 6. INDEXES FOR PERFORMANCE
CREATE INDEX idx_fact_sales_customer ON fact_sales(customer_key);
CREATE INDEX idx_fact_sales_product ON fact_sales(product_key);
CREATE INDEX idx_fact_sales_date ON fact_sales(date_key);
CREATE INDEX idx_fact_sales_store ON fact_sales(store_key);
CREATE INDEX idx_fact_sales_order ON fact_sales(order_number);
CREATE INDEX idx_fact_sales_return ON fact_sales(return_flag);

-- 7. SEQUENCES FOR SURROGATE KEYS
CREATE SEQUENCE seq_dim_customer START 1;
CREATE SEQUENCE seq_dim_product START 1;