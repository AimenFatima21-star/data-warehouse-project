-- Show you understand 3NF normalization
CREATE TABLE customers (...);
CREATE TABLE orders (...);
 

-- 1. CUSTOMERS TABLE
CREATE TABLE customers (
    customer_id VARCHAR(20) PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20),
    date_of_birth DATE,
    gender VARCHAR(10),
    created_date DATE DEFAULT CURRENT_DATE,
    last_modified TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. CUSTOMER ADDRESSES
CREATE TABLE customer_addresses (
    address_id INT PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL,
    address_type VARCHAR(10) CHECK (address_type IN ('billing', 'shipping')),
    address_line VARCHAR(200),
    city VARCHAR(50),
    state VARCHAR(2),
    zip_code VARCHAR(10),
    country VARCHAR(50) DEFAULT 'USA',
    is_primary BOOLEAN DEFAULT FALSE,
    created_date DATE DEFAULT CURRENT_DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- 3. CUSTOMER ACQUISITION
CREATE TABLE customer_acquisition (
    acquisition_id INT PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL,
    acquisition_channel VARCHAR(50),
    acquisition_source VARCHAR(50),
    acquisition_campaign VARCHAR(50),
    acquisition_date DATE NOT NULL,
    cost DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- 4. PRODUCTS
CREATE TABLE products (
    product_id VARCHAR(20) PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    description VARCHAR(500),
    category_id INT,
    subcategory_id INT,
    brand VARCHAR(50),
    supplier_id INT,
    unit_price DECIMAL(10,2) NOT NULL,
    unit_cost DECIMAL(10,2) NOT NULL,
    product_status VARCHAR(20) DEFAULT 'active',
    created_date DATE DEFAULT CURRENT_DATE,
    last_modified TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 5. CATEGORIES
CREATE TABLE categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL,
    category_description VARCHAR(200),
    parent_category_id INT
);

-- 6. SUPPLIERS
CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL,
    contact_name VARCHAR(100),
    contact_email VARCHAR(100),
    phone VARCHAR(20),
    address VARCHAR(200)
);

-- 7. ORDERS
CREATE TABLE orders (
    order_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    order_status VARCHAR(20) DEFAULT 'pending',
    shipping_address_id INT,
    billing_address_id INT,
    total_amount DECIMAL(12,2),
    discount_amount DECIMAL(12,2),
    tax_amount DECIMAL(12,2),
    shipping_amount DECIMAL(10,2),
    payment_method VARCHAR(50),
    payment_status VARCHAR(20),
    shipped_date DATE,
    delivered_date DATE,
    last_modified TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- 8. ORDER ITEMS
CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id VARCHAR(20) NOT NULL,
    product_id VARCHAR(20) NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    discount_amount DECIMAL(10,2) DEFAULT 0,
    line_total DECIMAL(12,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 9. ORDER RETURNS
CREATE TABLE order_returns (
    return_id INT PRIMARY KEY,
    order_id VARCHAR(20) NOT NULL,
    order_item_id INT,
    return_date DATE,
    return_reason VARCHAR(200),
    refund_amount DECIMAL(12,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- 10. INVENTORY
CREATE TABLE inventory (
    inventory_id INT PRIMARY KEY,
    product_id VARCHAR(20) NOT NULL,
    store_id VARCHAR(20),
    quantity_on_hand INT DEFAULT 0,
    quantity_reserved INT DEFAULT 0,
    reorder_point INT,
    reorder_quantity INT,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 11. STORES
CREATE TABLE stores (
    store_id VARCHAR(20) PRIMARY KEY,
    store_name VARCHAR(100) NOT NULL,
    address VARCHAR(200),
    city VARCHAR(50),
    state VARCHAR(2),
    region VARCHAR(50),
    store_type VARCHAR(20),
    manager_name VARCHAR(100),
    open_date DATE
);

-- 12. CAMPAIGNS
CREATE TABLE campaigns (
    campaign_id INT PRIMARY KEY,
    campaign_name VARCHAR(100) NOT NULL,
    campaign_type VARCHAR(50),
    start_date DATE,
    end_date DATE,
    budget DECIMAL(12,2),
    channel VARCHAR(50),
    target_audience VARCHAR(100)
);

-- 13. CAMPAIGN ATTRIBUTION
CREATE TABLE campaign_attribution (
    attribution_id INT PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL,
    campaign_id INT NOT NULL,
    attribution_date DATE,
    attribution_type VARCHAR(20),
    conversion_flag BOOLEAN DEFAULT FALSE,
    conversion_amount DECIMAL(12,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (campaign_id) REFERENCES campaigns(campaign_id)
);