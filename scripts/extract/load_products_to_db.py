import json
import os
import psycopg2
from datetime import datetime
from scripts.config import SHOP, TOKEN, VERSION

# Conexão com o banco de dados PostgreSQL
conn = psycopg2.connect(
    host="localhost",
    database="projeto_shopify",
    user="postgres",
    password="616399",
    port="5433"
)

cursor = conn.cursor()

# Pega arquivo mais recente da Bronze
files = os.listdir("data/bronze")
files = [f for f in files if "products" in f]
latest_file = sorted(files)[-1]

with open(f"data/bronze/{latest_file}", "r", encoding="utf-8") as f:
    data = json.load(f)

products = data.get("products", [])

for product in products:
    shopify_id = product["id"]

    cursor.execute("""
                   INSERT INTO bronze.products (shopify_id, payload, extracted_at)
                   VALUES (%s, %s, %s)
                   """, (
                       shopify_id,
                       json.dumps(product),
                       datetime.now()
                   ))
    
conn.commit()
cursor.close()
conn.close()

print("Dados inseridos na bronze.products")