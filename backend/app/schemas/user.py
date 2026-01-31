from datetime import datetime
from pydantic import BaseModel


class UserBase(BaseModel):
    email: str
    display_name: str | None = None
    avatar_url: str | None = None


class UserResponse(UserBase):
    id: int
    firebase_uid: str
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True


class UserUpdate(BaseModel):
    display_name: str | None = None
    avatar_url: str | None = None
