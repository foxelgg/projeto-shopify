import json
import random
import psycopg2
from datetime import datetime, timedelta
import uuid

# ================ CONFIG ================
NUM_CUSTOMERS = 100
NUM_ORDERS = 300

OUTPUT_CUSTOMERS = "data/bronze/customers.jsonl"
OUTPUT_ORDERS = "data/bronze/orders.jsonl"

DB_CONFIG = {
    "host": "localhost",
    "database": "projeto_shopify",
    "user": "postgres",
    "password": "616399",
    "port": 5433
}

# ================ GET PRODUCT IDS ================
def get_product_ids():
    conn = psycopg2.connect(**DB_CONFIG)
    conn.set_client_encoding('UTF8')
    cur = conn.cursor()

    cur.execute("SELECT shopify_id FROM bronze.products;")
    product_ids = [row[0] for row in cur.fetchall()]

    cur.close()
    conn.close()

    return product_ids
# ================ HELPERS ================
def random_date(start_days_ago=365):
    return datetime.now() - timedelta(days=random.randint(0, start_days_ago))

def maybe(probability):
    return random.random() < probability

# ================ GENERATE CUSTOMERS ================
def generate_customers(n):
    customers = []

    for i in range(n):
        customer_id = i + 1

        first_name = random.choice(["Ana", "Bruno", "Carlos", "Daniela", "Eduardo", "Fernanda", "Gustavo", "Helena", "Igor", "Juliana"])
        last_name = random.choice(["Silva", "Santos", "Oliveira", "Pereira", "Costa", "Rodrigues", "Almeida", "Gomes", "Martins", "Barbosa"])
        
        email = f"{first_name.lower()}.{last_name.lower()}{customer_id}@gmail.com"

        created_at = random_date()

        # Gerando problemas intencionais para resolver no Profiling
        if maybe(0.05):
            email = "invalid_email" # e-mail inválido (CRM ruim)

        if maybe(0.05):
            first_name = "" # primeiro nome vazio 

        if maybe(0.05):
            email = customers[0]["email"] if customers else email # e-mail duplicado (cliente duplicado)

        customers.append({
            "id": customer_id,
            "first_name": first_name,
            "last_name": last_name,
            "email": email,
            "created_at": created_at.isoformat()
        })

    return customers

# ================ GENERATE ORDERS ================
def generate_orders(num_orders, customers):
    product_ids = get_product_ids()

    if not product_ids:
        raise ValueError("Nenhum product_id encontrado")
    
    orders = []

    for i in range(num_orders):
        order_id = i + 1
        customer_id = random.choice(customers)["id"]
        created_at = random_date()

        num_items = random.randint(1, 3)
        line_items = []
        total_price = 0

        for _ in range(num_items):
            product_id = random.choice(product_ids)
            variant_id = random.randint(1, 50)

            quantity = random.randint(1, 5)
            price = round(random.uniform(10, 200), 2)

            # Gerando problemas intencionais para resolver no Profiling
            if maybe(0.05):
                quantity = 0 # quantidade zero inválido (erro operacional)

            if maybe(0.05):
                price = -10 # preço negativo inválido (erro financeiro)

            item_total = quantity * price
            total_price += item_total

            line_items.append({
                "product_id": product_id,
                "variant_id": variant_id,
                "quantity": quantity,
                "price": price
            })

         # Gerando problemas intencionais para resolver no Profiling
        if maybe(0.1):
            total_price += random.uniform(-50, 50) # total_price inconsistente

        if maybe(0.03):
            customer_id = None # order com customer_id nulo (quebra de relacionamento)

        orders.append({
            "id": order_id,
            "customer_id": customer_id,
            "created_at": created_at.isoformat(),
            "total_price": round(total_price, 2),
            "financial_status": random.choice(["paid", "pending", "refunded"]),
            "line_items": line_items
            })

    return orders

# ================ MAIN ================
customers = generate_customers(NUM_CUSTOMERS)
orders = generate_orders(NUM_ORDERS, customers)

with open(OUTPUT_CUSTOMERS, "w", encoding="utf-8") as f:
    for customer in customers:
        f.write(json.dumps(customer) + "\n")

with open(OUTPUT_ORDERS, "w", encoding="utf-8") as f:
    for order in orders:
        f.write(json.dumps(order) + "\n")

print("Dados gerados com sucesso!")