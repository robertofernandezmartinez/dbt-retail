import pandas as pd
import numpy as np
from faker import Faker
from google.cloud import bigquery
import json
from datetime import datetime, timedelta

# Configuration
fake = Faker('en_US')
np.random.seed(42)

# Volume parameters
N_CUSTOMERS = 5000
N_PRODUCTS = 200
N_ORDERS = 15000
N_WAREHOUSES = 5
N_SUPPLIERS = 50

# Date range
start_date = datetime(2023, 1, 1)
end_date = datetime(2024, 12, 31)

print("🔧 Generating data...")

# ===== RAW_CUSTOMERS =====
print("📋 raw_customers...")
customers_data = {
    'customer_id': range(1, N_CUSTOMERS + 1),
    'email': [fake.email() for _ in range(N_CUSTOMERS)],
    'phone': [fake.phone_number() for _ in range(N_CUSTOMERS)],
    'first_name': [fake.first_name() for _ in range(N_CUSTOMERS)],
    'last_name': [fake.last_name() for _ in range(N_CUSTOMERS)],
    'address': [fake.address().replace('\n', ', ') for _ in range(N_CUSTOMERS)],
    'city': [fake.city() for _ in range(N_CUSTOMERS)],
    'country': ['ES'] * N_CUSTOMERS,
    'customer_since': [fake.date_between(start_date=start_date, end_date=end_date) for _ in range(N_CUSTOMERS)],
    'created_at': [fake.date_time_between(start_date=start_date, end_date=end_date) for _ in range(N_CUSTOMERS)],
    'updated_at': [fake.date_time_between(start_date=start_date, end_date=end_date) for _ in range(N_CUSTOMERS)],
}
# Simulate duplicates (~8% by email/phone)
for i in range(int(N_CUSTOMERS * 0.08)):
    idx = np.random.randint(0, N_CUSTOMERS)
    customers_data['email'][i] = customers_data['email'][idx]

df_customers = pd.DataFrame(customers_data)

# ===== RAW_PRODUCTS =====
print("📦 raw_products...")
products_data = {
    'product_id': range(1, N_PRODUCTS + 1),
    'name': [f"Product {i}" for i in range(1, N_PRODUCTS + 1)],
    'category': np.random.choice(['Electronics', 'Clothing', 'Home', 'Sports', 'Food'], N_PRODUCTS),
    'price': np.random.uniform(10, 500, N_PRODUCTS),
    'supplier_id': np.random.randint(1, N_SUPPLIERS + 1, N_PRODUCTS),
    'created_at': [fake.date_time_between(start_date=start_date, end_date=end_date) for _ in range(N_PRODUCTS)],
    'discontinued_at': [fake.date_time_between(start_date=start_date, end_date=end_date) if np.random.random() < 0.1 else None for _ in range(N_PRODUCTS)],
}
df_products = pd.DataFrame(products_data)

# ===== RAW_SUPPLIERS =====
print("🏭 raw_suppliers...")
suppliers_data = {
    'supplier_id': range(1, N_SUPPLIERS + 1),
    'name': [fake.company() for _ in range(N_SUPPLIERS)],
    'country': [fake.country() for _ in range(N_SUPPLIERS)],
    'lead_time_days': np.random.randint(5, 60, N_SUPPLIERS),
}
df_suppliers = pd.DataFrame(suppliers_data)

# ===== RAW_WAREHOUSES =====
print("🏢 raw_warehouses...")
warehouses_data = {
    'warehouse_id': range(1, N_WAREHOUSES + 1),
    'name': [f"Warehouse {chr(65+i)}" for i in range(N_WAREHOUSES)],
    'location': [fake.city() for _ in range(N_WAREHOUSES)],
    'capacity': np.random.randint(10000, 100000, N_WAREHOUSES),
}
df_warehouses = pd.DataFrame(warehouses_data)

# ===== RAW_ORDERS =====
print("📊 raw_orders...")
orders_data = {
    'order_id': range(1, N_ORDERS + 1),
    'customer_id': [np.random.randint(1, N_CUSTOMERS + 1) if np.random.random() > 0.05 else None for _ in range(N_ORDERS)],
    'order_date': [fake.date_between(start_date=start_date, end_date=end_date) for _ in range(N_ORDERS)],
    'total_amount': np.random.uniform(10, 1000, N_ORDERS),
    'status': np.random.choice(['pending', 'confirmed', 'shipped', 'delivered', 'cancelled', 'refunded'], N_ORDERS, p=[0.1, 0.2, 0.3, 0.25, 0.1, 0.05]),
    'created_at': [fake.date_time_between(start_date=start_date, end_date=end_date) for _ in range(N_ORDERS)],
    'updated_at': [fake.date_time_between(start_date=start_date, end_date=end_date) for _ in range(N_ORDERS)],
}
df_orders = pd.DataFrame(orders_data)

# ===== RAW_ORDER_ITEMS =====
print("🛒 raw_order_items...")
order_items_data = []
item_id = 1
for order_id in df_orders['order_id']:
    num_items = np.random.randint(1, 5)
    for _ in range(num_items):
        product_id = np.random.randint(1, N_PRODUCTS + 1)
        product_price = df_products[df_products['product_id'] == product_id]['price'].values[0]
        order_items_data.append({
            'order_item_id': item_id,
            'order_id': order_id,
            'product_id': product_id,
            'quantity': np.random.randint(1, 10),
            'unit_price': product_price * np.random.uniform(0.8, 1.2),  # Price variation
            'created_at': fake.date_time_between(start_date=start_date, end_date=end_date),
        })
        item_id += 1

df_order_items = pd.DataFrame(order_items_data)

# ===== RAW_INVENTORY =====
print("📦 raw_inventory...")
inventory_data = []
for warehouse_id in range(1, N_WAREHOUSES + 1):
    for product_id in range(1, N_PRODUCTS + 1):
        quantity = np.random.randint(-100, 5000)  # ~2% negative (dirty data)
        inventory_data.append({
            'inventory_id': len(inventory_data) + 1,
            'warehouse_id': warehouse_id,
            'product_id': product_id,
            'quantity': quantity,
            'last_updated': fake.date_time_between(start_date=start_date, end_date=end_date),
        })

df_inventory = pd.DataFrame(inventory_data)

# ===== RAW_SHIPMENTS =====
print("🚚 raw_shipments...")
shipments_data = {
    'shipment_id': range(1, N_ORDERS + 1),
    'order_id': df_orders['order_id'].values,
    'warehouse_id': np.random.randint(1, N_WAREHOUSES + 1, N_ORDERS),
    'estimated_delivery': [fake.date_between(start_date=start_date, end_date=end_date) for _ in range(N_ORDERS)],
    'actual_delivery': [fake.date_between(start_date=start_date, end_date=end_date) if np.random.random() > 0.2 else None for _ in range(N_ORDERS)],
    'status': np.random.choice(['processing', 'shipped', 'in_transit', 'delivered', 'returned'], N_ORDERS),
    'created_at': [fake.date_time_between(start_date=start_date, end_date=end_date) for _ in range(N_ORDERS)],
}
df_shipments = pd.DataFrame(shipments_data)

# ===== UPLOAD TO BIGQUERY =====
print("\n🔌 Uploading to BigQuery...")

try:
    client = bigquery.Client.from_service_account_json('credentials.json')    
    project_id = client.project
    dataset_id = 'retail_raw'  # Change if using different name
    
    # Create dataset if it doesn't exist
    dataset = bigquery.Dataset(f"{project_id}.{dataset_id}")
    dataset.location = "EU"
    try:
        dataset = client.create_dataset(dataset, timeout=30)
        print(f"✅ Dataset '{dataset_id}' created.")
    except:
        print(f"✅ Dataset '{dataset_id}' already exists.")
    
    # Upload tables
    tables = {
        'raw_customers': df_customers,
        'raw_products': df_products,
        'raw_suppliers': df_suppliers,
        'raw_warehouses': df_warehouses,
        'raw_orders': df_orders,
        'raw_order_items': df_order_items,
        'raw_inventory': df_inventory,
        'raw_shipments': df_shipments,
    }
    
    for table_name, df in tables.items():
        table_id = f"{project_id}.{dataset_id}.{table_name}"
        job_config = bigquery.LoadJobConfig(write_disposition="WRITE_TRUNCATE")
        job = client.load_table_from_dataframe(df, table_id, job_config=job_config)
        job.result()
        print(f"✅ {table_name}: {len(df)} rows uploaded")
    
    print("\n✨ Data generated and uploaded successfully!")
    
except Exception as e:
    print(f"❌ Error: {e}")
    print("Make sure:")
    print("1. credentials.json is in the root folder")
    print("2. You have access to BigQuery")
    print("3. GOOGLE_APPLICATION_CREDENTIALS is set")