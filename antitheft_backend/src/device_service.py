# src/device_service.py
"""
Device and Event service helpers for the Anti-Theft IoT backend.
"""

from typing import Any, Dict, Optional, Tuple
from datetime import datetime
import json
import bcrypt
import requests

from src.supabase_client import db, service_supabase
from src.config import SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY

# -------------------------
# Response helpers
# -------------------------
def api_resp_info(resp: Any) -> Dict[str, Any]:
    info: Dict[str, Any] = {}
    status = getattr(resp, "status_code", None) or getattr(resp, "status", None)
    info["status"] = status

    data = getattr(resp, "data", None)
    if data is None and hasattr(resp, "text"):
        try:
            data = resp.json()
        except Exception:
            data = resp.text
    info["data"] = data
    info["error"] = getattr(resp, "error", None)
    return info

def is_success_resp(info: Dict[str, Any]) -> bool:
    status = info.get("status")
    data = info.get("data")
    if status in (200, 201):
        return True
    if status is None:
        if isinstance(data, list) and len(data) > 0:
            return True
        if isinstance(data, dict) and bool(data):
            return True
    return False

# -------------------------
# Secret helpers
# -------------------------
def hash_secret(secret: str) -> str:
    return bcrypt.hashpw(secret.encode("utf-8"), bcrypt.gensalt()).decode("utf-8")

def verify_secret(secret: str, stored_hash: str) -> bool:
    if not stored_hash:
        return False
    try:
        return bcrypt.checkpw(secret.encode("utf-8"), stored_hash.encode("utf-8"))
    except Exception:
        return False

# -------------------------
# Device operations
# -------------------------
def insert_device(row: Dict[str, Any]) -> Any:
    resp = db.from_("devices").insert(row).execute()
    return resp

def select_devices_by_owner(owner_uid: str) -> Any:
    resp = db.from_("devices").select("*").eq("owner_uid", owner_uid).execute()
    return resp

def select_device_by_id(device_id: str) -> Any:
    resp = db.from_("devices").select("*").eq("id", device_id).maybe_single().execute()
    return resp

def update_device_last_seen(device_id: str) -> Any:
    ts = datetime.utcnow().isoformat() + "Z"
    resp = db.from_("devices").update({"last_seen": ts}).eq("id", device_id).execute()
    return resp

def update_device_owner(device_id: str, owner_uid: str) -> Dict[str, Any]:
    """
    Assign owner_uid to device_id. Returns normalized response dict.
    """
    resp = db.from_("devices").update({"owner_uid": owner_uid}).eq("id", device_id).execute()
    info = api_resp_info(resp)
    return {"success": is_success_resp(info), "info": info}

# -------------------------
# Event insertion
# -------------------------
def insert_event_postgrest(device_id: str, ev_type: str, payload: Dict[str, Any]) -> Any:
    row = {"device_id": device_id, "type": ev_type, "payload": payload}
    resp = db.from_("events").insert(row).execute()
    return resp

def insert_event_rest(device_id: str, ev_type: str, payload: Dict[str, Any], timeout: int = 10) -> Tuple[int, Any]:
    if not SUPABASE_URL or not SUPABASE_SERVICE_ROLE_KEY:
        raise RuntimeError("SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY must be set in config")

    url = SUPABASE_URL.rstrip("/") + "/rest/v1/events"
    headers = {
        "apikey": SUPABASE_SERVICE_ROLE_KEY,
        "Authorization": f"Bearer {SUPABASE_SERVICE_ROLE_KEY}",
        "Content-Type": "application/json",
        "Prefer": "return=representation"
    }
    body = {"device_id": device_id, "type": ev_type, "payload": payload}
    r = requests.post(url, headers=headers, data=json.dumps(body), timeout=timeout)
    try:
        parsed = r.json()
    except Exception:
        parsed = r.text
    return r.status_code, parsed

# -------------------------
# Utility wrappers that return normalized dicts
# -------------------------
def create_device(row: Dict[str, Any]) -> Dict[str, Any]:
    resp = insert_device(row)
    info = api_resp_info(resp)
    success = is_success_resp(info)
    return {"success": success, "info": info}

def get_devices_for_owner(owner_uid: str) -> Dict[str, Any]:
    resp = select_devices_by_owner(owner_uid)
    info = api_resp_info(resp)
    return {"success": is_success_resp(info), "info": info}

def get_device(device_id: str) -> Dict[str, Any]:
    resp = select_device_by_id(device_id)
    info = api_resp_info(resp)
    return {"success": is_success_resp(info), "info": info}

def post_event(device_id: str, ev_type: str, payload: Dict[str, Any], use_rest_fallback: bool = True) -> Dict[str, Any]:
    try:
        resp = insert_event_postgrest(device_id=device_id, ev_type=ev_type, payload=payload)
    except Exception as e:
        if use_rest_fallback:
            status, body = insert_event_rest(device_id=device_id, ev_type=ev_type, payload=payload)
            return {"success": status in (200, 201), "method": "rest", "status": status, "body": body, "info": None}
        raise

    info = api_resp_info(resp)
    if is_success_resp(info):
        return {"success": True, "method": "postgrest", "status": info.get("status"), "body": info.get("data"), "info": info}

    if use_rest_fallback:
        try:
            status, body = insert_event_rest(device_id=device_id, ev_type=ev_type, payload=payload)
            return {"success": status in (200, 201), "method": "rest", "status": status, "body": body, "info": info}
        except Exception as e:
            return {"success": False, "method": "rest", "status": None, "body": str(e), "info": info}

    return {"success": False, "method": "postgrest", "status": info.get("status"), "body": info.get("data"), "info": info}
