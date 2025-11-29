# src/models.py
from pydantic import BaseModel, Field
from typing import List, Optional, Any
from datetime import datetime
from uuid import UUID

class DeviceCreateRequest(BaseModel):
    id: Optional[str] = None
    name: str
    owner_uid: Optional[str] = None
    phone_numbers: Optional[List[str]] = Field(default_factory=list)

class DeviceResponse(BaseModel):
    id: str
    name: str
    owner_uid: Optional[str]
    phone_numbers: List[str]
    is_armed: bool
    config: Any
    created_at: Optional[datetime]
    last_seen: Optional[datetime]

class EventCreateRequest(BaseModel):
    type: str
    payload: dict

class EventResponse(BaseModel):
    id: UUID
    device_id: str
    type: str
    payload: dict
    created_at: datetime
