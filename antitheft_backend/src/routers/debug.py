# src/routers/debug.py
from fastapi import APIRouter, HTTPException
from src.device_service import post_event, create_device, get_device

router = APIRouter(prefix="/debug", tags=["debug"])

@router.post("/insert_with_service_role")
def insert_with_service():
    res = post_event(device_id="debug-device", ev_type="debug", payload={"source": "service"}, use_rest_fallback=True)
    return {"ok": res.get("success"), "method": res.get("method"), "status": res.get("status"), "body": res.get("body"), "info": res.get("info")}

@router.post("/create_debug_device")
def create_debug_device():
    # If device already exists, return existing row
    existing = get_device("debug-device")
    if existing.get("success") and existing.get("info") and existing["info"].get("data"):
        return {"created": False, "reason": "already_exists", "device": existing["info"]["data"]}

    # Not present — create it
    row = {
        "id": "debug-device",
        "name": "Debug Device",
        "owner_uid": None,
        "phone_numbers": [],
        "is_armed": True,
        "device_secret_hash": None
    }
    resp = create_device(row)
    return {"created": resp.get("success"), "info": resp.get("info")}
