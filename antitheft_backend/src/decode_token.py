# src/decode_token.py
import os, json, requests
from dotenv import load_dotenv
load_dotenv()

from src.config import SUPABASE_URL, SUPABASE_ANON_KEY

token = os.getenv("TEST_JWT")  # set this in env for testing

if not token:
    print("Please set TEST_JWT environment variable before running decode_token.py")
    exit(1)

url = SUPABASE_URL.rstrip("/") + "/auth/v1/user"
headers = {
    "Authorization": f"Bearer {token}",
    "apikey": SUPABASE_ANON_KEY,
    "Content-Type": "application/json",
}
r = requests.get(url, headers=headers)
print("status:", r.status_code)
try:
    print(json.dumps(r.json(), indent=2))
except Exception:
    print(r.text)
