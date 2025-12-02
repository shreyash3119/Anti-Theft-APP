# src/routers/events.py
from fastapi import APIRouter, Header, HTTPException
from src.models import EventCreateRequest
from src.device_service import verify_secret, get_device, post_event, update_device_last_seen

router = APIRouter(tags=["events"])

@router.post("/api/events")
def receive_event(body: EventCreateRequest,
                  device_id: str = Header(..., alias="X-Device-Id"),
                  device_secret: str = Header(..., alias="X-Device-Secret")):
    # Fetch device from supabase
    dev_resp = get_device(device_id)
    if not dev_resp.get("success"):
        raise HTTPException(status_code=404, detail="Device not found")

    device = dev_resp["info"]["data"]
    if not device:
        raise HTTPException(status_code=404, detail="Device not found")

    stored_hash = device.get("device_secret_hash")
    if not stored_hash:
        raise HTTPException(status_code=401, detail="Device missing secret hash")

    if not verify_secret(device_secret, stored_hash):
        raise HTTPException(status_code=401, detail="Invalid device secret")

    # Insert event (postgrest preferred; fallback to rest)
    result = post_event(device_id=device_id, ev_type=body.type, payload=body.payload, use_rest_fallback=True)
    if not result.get("success"):
        raise HTTPException(status_code=500, detail="Failed to insert event")

    # update last_seen but ignore errors
    try:
        update_device_last_seen(device_id)
    except Exception:
        pass

    return {"ok": True, "method": result.get("method"), "event": result.get("body")}
