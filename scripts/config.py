import os
from dotenv import load_dotenv

load_dotenv()

SHOP = os.getenv("SHOPIFY_STORE")
TOKEN = os.getenv("SHOPIFY_TOKEN")
VERSION = os.getenv("SHOPIFY_API_VERSION")

if not SHOP or not TOKEN:
    raise ValueError("Variáveis de ambiente não carregados corretamente")

