# src/routers/admin.py
from fastapi import APIRouter, Header, HTTPException
from src.models import DeviceCreateRequest
from src.device_service import create_device, hash_secret
from src.config import ADMIN_HEADER_KEY
import uuid
from src.utils import generate_device_secret

router = APIRouter(prefix="/admin", tags=["admin"])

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
