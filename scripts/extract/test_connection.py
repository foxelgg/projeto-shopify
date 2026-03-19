import os
import requests
from dotenv import load_dotenv

load_dotenv()

SHOP = os.getenv("SHOPIFY_STORE")
TOKEN = os.getenv("SHOPIFY_TOKEN")
VERSION = os.getenv("SHOPIFY_API_VERSION")

url = f"https://{SHOP}/admin/api/{VERSION}/products.json"

headers = {
    "X-Shopify-Access-Token": TOKEN
}

response = requests.get(url, headers=headers)

print("Status Code:", response.status_code)
print("Response sample:", response.json())
