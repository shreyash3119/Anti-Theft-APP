# src/auth_utils.py
import requests
from typing import Optional, Dict
from src.config import SUPABASE_URL, SUPABASE_ANON_KEY

def get_user_from_jwt(token: str) -> Optional[Dict]:
    """
    Verify the jwt by calling Supabase Auth /user endpoint.
    Returns user dict on success, or None on failure.
    """
    if not SUPABASE_URL or not SUPABASE_ANON_KEY:
        raise RuntimeError("SUPABASE_URL and SUPABASE_ANON_KEY must be configured")

    url = SUPABASE_URL.rstrip("/") + "/auth/v1/user"
    headers = {
        "Authorization": f"Bearer {token}",
        "apikey": SUPABASE_ANON_KEY,
        "Content-Type": "application/json",
    }
    try:
        r = requests.get(url, headers=headers, timeout=6)
    except Exception:
        return None

    if r.status_code != 200:
        return None
    try:
        return r.json()
    except Exception:
        return None
