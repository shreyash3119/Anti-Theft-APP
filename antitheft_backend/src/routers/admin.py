# src/routers/admin.py
from fastapi import APIRouter, Header, HTTPException, Depends, Security
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from src.models import DeviceCreateRequest
from src.device_service import create_device, hash_secret, get_device, update_device_owner, verify_secret
from src.config import ADMIN_HEADER_KEY
import uuid
from src.utils import generate_device_secret
from src.auth_utils import get_user_from_jwt

router = APIRouter(prefix="/admin", tags=["admin"])

# ---------------------
# Admin-only create device
# ---------------------
@router.post("/device")
def create_device_admin(payload: DeviceCreateRequest, x_admin_key: str | None = Header(None)):
    if x_admin_key != ADMIN_HEADER_KEY:
        raise HTTPException(status_code=401, detail="Invalid admin key")

    owner_uid = payload.owner_uid
    if owner_uid is not None:
        try:
            import uuid as _u
            owner_uid = str(_u.UUID(owner_uid))
        except ValueError:
            raise HTTPException(status_code=400, detail="owner_uid must be a valid UUID or null")

    device_id = payload.id or f"dev-{uuid.uuid4().hex[:12]}"
    plain_secret = generate_device_secret()
    secret_hash = hash_secret(plain_secret)

    row = {
        "id": device_id,
        "name": payload.name,
        "owner_uid": owner_uid,
        "phone_numbers": payload.phone_numbers or [],
        "device_secret_hash": secret_hash
    }

    try:
        resp = create_device(row)
    except Exception as e:
        raise HTTPException(status_code=500, detail={"exception": str(e)})

    if not resp.get("success"):
        raise HTTPException(status_code=500, detail={"db": resp.get("info")})

    return {"device_id": device_id, "device_secret": plain_secret}

# ---------------------
# User claim device (requires valid Supabase JWT)
# ---------------------
bearer = HTTPBearer(auto_error=False)

def require_user_uid(credentials: HTTPAuthorizationCredentials = Security(bearer)):
    if credentials is None:
        raise HTTPException(status_code=401, detail="Missing authorization")
    token = credentials.credentials
    user = get_user_from_jwt(token)
    if not user:
        raise HTTPException(status_code=401, detail="Invalid or expired token")
    uid = user.get("id")
    if not uid:
        raise HTTPException(status_code=401, detail="Invalid token (no user id)")
    return uid

@router.post("/device/claim")
def claim_device(payload: dict, uid: str = Depends(require_user_uid)):
    """
    Request body: { "device_id": "...", "device_secret": "..." }
    Caller must be authenticated (supabase JWT).
    """
    device_id = payload.get("device_id")
    device_secret = payload.get("device_secret")

    if not device_id or not device_secret:
        raise HTTPException(status_code=400, detail="device_id and device_secret required")

    # Fetch device row
    dev_resp = get_device(device_id)
    if not dev_resp.get("success"):
        raise HTTPException(status_code=404, detail="Device not found")

    device = dev_resp["info"]["data"]
    if not device:
        raise HTTPException(status_code=404, detail="Device not found")

    # Check if owned already
    if device.get("owner_uid"):
        raise HTTPException(status_code=409, detail="Device already owned")

    stored_hash = device.get("device_secret_hash")
    if not stored_hash:
        raise HTTPException(status_code=400, detail="Device has no secret set")

    # Verify given secret
    if not verify_secret(device_secret, stored_hash):
        raise HTTPException(status_code=401, detail="Invalid device secret")

    # Assign owner_uid
    update_resp = update_device_owner(device_id, uid)
    if not update_resp.get("success"):
        raise HTTPException(status_code=500, detail="Failed to assign device owner")

    # Return the updated device id
    return {"ok": True, "message": "Device claimed", "device_id": device_id}
