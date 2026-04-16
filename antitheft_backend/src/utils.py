# src/utils.py
import secrets
from datetime import datetime, timedelta

# --------------------------------
# Device secret generator (EXISTING)
# --------------------------------
def generate_device_secret(length: int = 32) -> str:
    return secrets.token_urlsafe(length)

# --------------------------------
# Device online/offline logic (NEW)
# --------------------------------
def is_device_online(last_seen: str | None, threshold_sec: int = 120) -> bool:
    """
    Returns True if device was seen within threshold seconds.
    last_seen must be ISO 8601 string or None.
    """
    if not last_seen:
        return False

    try:
        # Supabase stores timestamps like: 2025-01-01T12:34:56.789Z
        ts = datetime.fromisoformat(last_seen.replace("Z", ""))
        return (datetime.utcnow() - ts) < timedelta(seconds=threshold_sec)
    except Exception:
        return False
