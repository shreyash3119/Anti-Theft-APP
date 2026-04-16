from fastapi import APIRouter, HTTPException, Depends, Security
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

from src.device_service import get_device
from src.auth_utils import get_user_from_jwt
from src.utils import is_device_online

router = APIRouter(tags=["status"])

bearer_scheme = HTTPBearer(auto_error=False)

def get_uid(credentials: HTTPAuthorizationCredentials = Security(bearer_scheme)):
    if credentials is None:
        raise HTTPException(status_code=401, detail="Missing authorization")

    token = credentials.credentials
    user = get_user_from_jwt(token)

    if not user:
        raise HTTPException(status_code=401, detail="Invalid or expired token")

    uid = user.get("id")
    if not uid:
        raise HTTPException(status_code=401, detail="Invalid token")

    return uid


@router.get("/device/{device_id}/status")
def get_device_status(device_id: str, uid: str = Depends(get_uid)):
    """
    Returns live status of a device.
    Used by Flutter app.
    """

    dev_resp = get_device(device_id)
    if not dev_resp.get("success"):
        raise HTTPException(status_code=404, detail="Device not found")

    device = dev_resp["info"]["data"]
    if not device:
        raise HTTPException(status_code=404, detail="Device not found")

    # Ownership check
    if device.get("owner_uid") != uid:
        raise HTTPException(status_code=403, detail="Not authorized")

    last_seen = device.get("last_seen")
    online = is_device_online(last_seen)

    return {
        "ok": True,
        "data": {
            "device_id": device_id,
            "is_online": online,
            "last_seen": last_seen,
            "is_armed": device.get("is_armed", False),

            # Optional (future ESP32 heartbeat data)
            "battery": device.get("battery"),
            "signal": device.get("signal"),
            "updated_at": last_seen,
        }
    }
