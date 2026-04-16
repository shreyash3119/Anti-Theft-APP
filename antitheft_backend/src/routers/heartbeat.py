from fastapi import APIRouter, Header, HTTPException
from src.device_service import verify_secret, get_device, update_device_last_seen

router = APIRouter(tags=["heartbeat"])

@router.post("/api/heartbeat")
def heartbeat(
    device_id: str = Header(..., alias="X-Device-Id"),
    device_secret: str = Header(..., alias="X-Device-Secret"),
):
    dev = get_device(device_id)
    if not dev.get("success") or not dev["info"]["data"]:
        raise HTTPException(status_code=404, detail="Device not found")

    device = dev["info"]["data"]
    if not verify_secret(device_secret, device.get("device_secret_hash")):
        raise HTTPException(status_code=401, detail="Invalid secret")

    update_device_last_seen(device_id)
    return {"ok": True}
