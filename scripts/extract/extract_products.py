import requests
import json
from datetime import datetime
from scripts.config import SHOP, TOKEN, VERSION

url = f"https://{SHOP}/admin/api/{VERSION}/products.json"

headers = {
    "X-Shopify-Access-Token": TOKEN
}

response = requests.get(url, headers=headers)

if response.status_code == 200:
    data = response.json()

    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    filename = f"data/bronze/products_{timestamp}.json"

    with open(filename, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=4)
    
    print("Arquivo salvo com sucesso:", filename)

else:
    print("Erro:", response.status_code)
