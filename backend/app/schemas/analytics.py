from datetime import datetime
from pydantic import BaseModel


class AnalyticsEventCreate(BaseModel):
    event_name: str
    payload_json: dict | None = None


class AnalyticsEventResponse(BaseModel):
    id: int
    user_id: int | None
    event_name: str
    payload_json: dict | None
    created_at: datetime

    class Config:
        from_attributes = True
