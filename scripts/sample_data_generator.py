import random
import psycopg2
from datetime import datetime, timedelta
from faker import Faker

# Initialize Faker
fake = Faker()

# Database connection
conn = psycopg2.connect(
    host="localhost",
    database="warehouse",
    user="postgres",
    password="aimenfatima2006"
)
cursor = conn.cursor()

def generate_stores():
    """Generate stores (skip if already exist)"""
    print("Generating stores...")
    stores = [
        ('STORE-001', 'Downtown Store', 'New York', 'NY', 'East'),
        ('STORE-002', 'Westside Store', 'Los Angeles', 'CA', 'West'),
        ('STORE-003', 'Northgate Store', 'Chicago', 'IL', 'Midwest'),
        ('STORE-004', 'Southpark Store', 'Houston', 'TX', 'South'),
    ]
    for store_id, name, city, state, region in stores:
        cursor.execute("SELECT 1 FROM stores WHERE store_id = %s", (store_id,))
        if cursor.fetchone():
            print(f"   ⏭️ Store {store_id} already exists, skipping.")
            continue
        cursor.execute("""
            INSERT INTO stores (store_id, store_name, city, state, region)
            VALUES (%s, %s, %s, %s, %s)
        """, (store_id, name, city, state, region))
    conn.commit()
    print("✅ Stores ready")

def generate_customers(n=100):
    """Generate 100 customers"""
    print("Generating customers...")
    for i in range(n):
        customer_id = f"C{i:05d}"
        first_name = fake.first_name()[:20]
        last_name = fake.last_name()[:20]
        email = fake.email()[:50]
        phone = fake.phone_number()[:15]
        created_date = fake.date_between(start_date='-2y', end_date='today')
        
        cursor.execute("""
            INSERT INTO customers (customer_id, first_name, last_name, email, phone, created_date)
            VALUES (%s, %s, %s, %s, %s, %s)
        """, (customer_id, first_name, last_name, email, phone, created_date))
        
        cursor.execute("""
            INSERT INTO customer_acquisition (customer_id, acquisition_channel, acquisition_source, acquisition_date)
            VALUES (%s, %s, %s, %s)
        """, (
            customer_id,
            random.choice(['Organic', 'Paid Search', 'Social Media', 'Email', 'Referral']),
            fake.company()[:30],
            fake.date_between(start_date=created_date, end_date='today')
        ))
    conn.commit()
    print(f"✅ Generated {n} customers")

def generate_products(n=20):
    """Generate 20 products"""
    print("Generating products...")
    cursor.execute("SELECT category_id FROM categories")
    category_ids = [row[0] for row in cursor.fetchall()]
    
    if not category_ids:
        print("⚠️ No categories found! Please run the categories insert first.")
        return
    
    for i in range(n):
        product_id = f"P{i:05d}"
        product_name = fake.catch_phrase()[:50]
        description = fake.text(max_nb_chars=200)
        category_id = random.choice(category_ids)
        brand = fake.company()[:30]
        supplier_id = random.randint(1, 5)
        unit_price = round(random.uniform(5, 500), 2)
        unit_cost = round(unit_price * random.uniform(0.4, 0.8), 2)
        
        cursor.execute("""
            INSERT INTO products (product_id, product_name, description, category_id, brand, supplier_id, unit_price, unit_cost)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
        """, (product_id, product_name, description, category_id, brand, supplier_id, unit_price, unit_cost))
    conn.commit()
    print(f"✅ Generated {n} products")

def generate_orders(customers, products, n=200):
    """Generate 200 orders"""
    print("Generating orders...")
    for i in range(n):
        customer_id = random.choice(customers)
        order_date = fake.date_between(start_date='-1y', end_date='today')
        total_amount = 0
        
        cursor.execute("""
            INSERT INTO orders (order_id, customer_id, order_date, order_status, total_amount)
            VALUES (%s, %s, %s, %s, %s) RETURNING order_id
        """, (
            f"ORD-{i:06d}",
            customer_id,
            order_date,
            random.choice(['completed', 'completed', 'completed', 'pending']),
            0
        ))
        order_id = cursor.fetchone()[0]
        
        num_items = random.randint(1, 5)
        for j in range(num_items):
            product_id = random.choice(products)
            quantity = random.randint(1, 3)
            
            cursor.execute("SELECT unit_price FROM products WHERE product_id = %s", (product_id,))
            unit_price = cursor.fetchone()[0]
            
            line_total = quantity * unit_price
            total_amount += line_total
            
            cursor.execute("""
                INSERT INTO order_items (order_id, product_id, quantity, unit_price, line_total)
                VALUES (%s, %s, %s, %s, %s)
            """, (order_id, product_id, quantity, unit_price, line_total))
        
        cursor.execute("""
            UPDATE orders SET total_amount = %s WHERE order_id = %s
        """, (total_amount, order_id))
    
    conn.commit()
    print(f"✅ Generated {n} orders")

if __name__ == "__main__":
    print("🚀 Generating sample data...")
    generate_stores()
    generate_customers(100)
    generate_products(20)
    
    cursor.execute("SELECT customer_id FROM customers")
    customers = [row[0] for row in cursor.fetchall()]
    
    cursor.execute("SELECT product_id FROM products")
    products = [row[0] for row in cursor.fetchall()]
    
    generate_orders(customers, products, 200)
    print("✅ Sample data generation complete!")
    conn.close()