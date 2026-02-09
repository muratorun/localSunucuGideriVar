from datetime import datetime
from decimal import Decimal
from pydantic import BaseModel


class ProductImageResponse(BaseModel):
    id: int
    url: str
    created_at: datetime

    class Config:
        from_attributes = True


class ProductBase(BaseModel):
    title: str
    description: str
    category: str
    price: Decimal
    location: str


class ProductCreate(ProductBase):
    pass


class ProductUpdate(BaseModel):
    title: str | None = None
    description: str | None = None
    category: str | None = None
    price: Decimal | None = None
    location: str | None = None


class ProductResponse(ProductBase):
    id: int
    owner_id: int
    created_at: datetime
    updated_at: datetime
    images: list[ProductImageResponse] = []

    class Config:
        from_attributes = True


class ProductFeedResponse(BaseModel):
    products: list[ProductResponse]
    total_count: int
