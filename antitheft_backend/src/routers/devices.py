# src/routers/devices.py
from fastapi import APIRouter, HTTPException, Depends, Security
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from jose import jwt
from src.device_service import get_devices_for_owner

router = APIRouter(tags=["devices"])

bearer_scheme = HTTPBearer(auto_error=False)

def get_uid_from_auth(credentials: HTTPAuthorizationCredentials = Security(bearer_scheme)):
    if credentials is None:
        raise HTTPException(status_code=401, detail="Missing authorization")
    token = credentials.credentials
    try:
        claims = jwt.get_unverified_claims(token)
    except Exception:
        raise HTTPException(status_code=401, detail="Invalid token")
    uid = claims.get("sub")
    if not uid:
        raise HTTPException(status_code=401, detail="token has no sub")
    return uid

@router.get("/devices")
def list_devices(uid: str = Depends(get_uid_from_auth)):
    resp = get_devices_for_owner(uid)
    if not resp.get("success"):
        raise HTTPException(status_code=500, detail={"stage": "select_devices", "info": resp.get("info")})
    # return the devices array directly
    return resp.get("info").get("data")

@router.get("/device/{device_id}")
def get_device(device_id: str, uid: str = Depends(get_uid_from_auth)):
    resp = get_devices_for_owner(uid)
    if not resp.get("success"):
        raise HTTPException(status_code=500, detail={"stage": "select_devices", "info": resp.get("info")})
    devices = resp.get("info").get("data") or []
    for d in devices:
        if d.get("id") == device_id:
            return d
    raise HTTPException(status_code=404, detail="Not found or not owned by user")
