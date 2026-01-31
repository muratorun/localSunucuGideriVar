from datetime import datetime
from pydantic import BaseModel


class ReportCreate(BaseModel):
    product_id: int
    reason: str


class ReportResponse(BaseModel):
    id: int
    reporter_id: int
    product_id: int
    reason: str
    created_at: datetime

    class Config:
        from_attributes = True
