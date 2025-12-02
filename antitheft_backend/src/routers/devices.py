# src/routers/devices.py
from fastapi import APIRouter, HTTPException, Depends, Security
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from src.device_service import get_devices_for_owner
from src.auth_utils import get_user_from_jwt

router = APIRouter(tags=["devices"])

bearer_scheme = HTTPBearer(auto_error=False)

def get_uid_from_auth(credentials: HTTPAuthorizationCredentials = Security(bearer_scheme)):
    if credentials is None:
        raise HTTPException(status_code=401, detail="Missing authorization")
    token = credentials.credentials
    user = get_user_from_jwt(token)
    if not user:
        raise HTTPException(status_code=401, detail="Invalid or expired token")
    uid = user.get("id")
    if not uid:
        raise HTTPException(status_code=401, detail="token has no sub")
    return uid

@router.get("/devices")
def list_devices(uid: str = Depends(get_uid_from_auth)):
    resp = get_devices_for_owner(uid)
    if not resp.get("success"):
        raise HTTPException(status_code=500, detail="Failed to list devices")
    data = resp.get("info").get("data") or []
    return {"ok": True, "data": data}

@router.get("/device/{device_id}")
def get_device(device_id: str, uid: str = Depends(get_uid_from_auth)):
    resp = get_devices_for_owner(uid)
    if not resp.get("success"):
        raise HTTPException(status_code=500, detail="Failed to fetch devices")
    devices = resp.get("info").get("data") or []
    for d in devices:
        if d.get("id") == device_id:
            return {"ok": True, "data": d}
    raise HTTPException(status_code=404, detail="Not found or not owned by user")
