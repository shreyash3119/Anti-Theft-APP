# get_jwt.py
import os, requests, json
from dotenv import load_dotenv

load_dotenv()

SUPABASE_URL = os.getenv("SUPABASE_URL")
ANON_KEY = os.getenv("SUPABASE_ANON_KEY")

email = "test2@gmail.com"  # <- change this
password = "Test@2"        # <- change this

url = f"{SUPABASE_URL}/auth/v1/token?grant_type=password"
headers = {"apikey": ANON_KEY, "Content-Type": "application/json"}
payload = {"email": email, "password": password}

r = requests.post(url, headers=headers, json=payload)
print("status:", r.status_code)
try:
    body = r.json()
except Exception:
    body = r.text
print("body:", json.dumps(body, indent=2))
