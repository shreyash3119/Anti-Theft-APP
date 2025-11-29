# src/routers/events.py
from fastapi import APIRouter, Header, HTTPException
from src.models import EventCreateRequest
from src.device_service import verify_secret, get_device, post_event

router = APIRouter(tags=["events"])

@router.post("/api/events")
def receive_event(body: EventCreateRequest, device_id: str = Header(...), device_secret: str = Header(...)):
    dev_resp = get_device(device_id)
    if not dev_resp.get("success"):
        raise HTTPException(status_code=404, detail={"stage": "fetch_device", "info": dev_resp.get("info")})

    device = dev_resp["info"]["data"]
    if not device:
        raise HTTPException(status_code=404, detail="Device not found")

    stored_hash = device.get("device_secret_hash")
    if not stored_hash:
        raise HTTPException(status_code=401, detail="Device missing secret hash")

    if not verify_secret(device_secret, stored_hash):
        raise HTTPException(status_code=401, detail="Invalid device secret")

    result = post_event(device_id=device_id, ev_type=body.type, payload=body.payload, use_rest_fallback=True)
    if not result.get("success"):
        raise HTTPException(status_code=500, detail={"stage": "insert_event", "result": result})

    return {"ok": True, "method": result.get("method"), "event": result.get("body")}
