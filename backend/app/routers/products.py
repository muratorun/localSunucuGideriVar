from datetime import datetime
from uuid import uuid4

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.security import get_current_user
from app.db.deps import get_db
from app.models.product import Product
from app.models.product_image import ProductImage
from app.models.user import User
from app.schemas.product import ProductCreate, ProductResponse, ProductUpdate, ProductFeedResponse
from app.services.minio_client import minio_client
from app.services.redis_cache import redis_cache

router = APIRouter(prefix="/products", tags=["products"])


def _product_cache_key(search: str | None, category: str | None) -> str:
    return f"products:search={search or ''}:category={category or ''}"


@router.get("", response_model=list[ProductResponse])
def list_products(
    search: str | None = None,
    category: str | None = None,
    db: Session = Depends(get_db),
):
    cache_key = _product_cache_key(search, category)
    cached = redis_cache.get(cache_key)
    if cached:
        return [ProductResponse.model_validate(item) for item in cached]

    query = db.query(Product)
    if search:
        query = query.filter(Product.title.ilike(f"%{search}%"))
    if category:
        query = query.filter(Product.category == category)
    products = query.order_by(Product.created_at.desc()).all()
    response = [ProductResponse.model_validate(product) for product in products]
    redis_cache.set(cache_key, [item.model_dump() for item in response], settings.product_cache_ttl_seconds)
    return response


@router.get("/feed", response_model=ProductFeedResponse)
def get_product_feed(
    limit: int = 20,
    offset: int = 0,
    db: Session = Depends(get_db),
):
    """Get paginated product feed"""
    if limit < 1:
        limit = 1
    if offset < 0:
        offset = 0
    
    query = db.query(Product).order_by(Product.created_at.desc())
    total_count = query.count()
    products = query.offset(offset).limit(limit).all()
    
    return ProductFeedResponse(
        products=[ProductResponse.model_validate(p) for p in products],
        total_count=total_count
    )


@router.get("/{product_id}", response_model=ProductResponse)
def get_product(product_id: int, db: Session = Depends(get_db)):
    product = db.query(Product).filter(Product.id == product_id).first()
    if product is None:
        raise HTTPException(status_code=404, detail="Ürün bulunamadı")
    return product


@router.post("", response_model=ProductResponse)
def create_product(
    payload: ProductCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    product = Product(
        owner_id=current_user.id,
        title=payload.title,
        description=payload.description,
        category=payload.category,
        price=payload.price,
        location=payload.location,
    )
    db.add(product)
    db.commit()
    db.refresh(product)
    redis_cache.delete(_product_cache_key(None, None))
    return product


@router.patch("/{product_id}", response_model=ProductResponse)
def update_product(
    product_id: int,
    payload: ProductUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    product = db.query(Product).filter(Product.id == product_id).first()
    if product is None:
        raise HTTPException(status_code=404, detail="Ürün bulunamadı")
    if product.owner_id != current_user.id:
        raise HTTPException(status_code=403, detail="Yetkisiz")

    for field, value in payload.model_dump(exclude_unset=True).items():
        setattr(product, field, value)
    product.updated_at = datetime.utcnow()
    db.add(product)
    db.commit()
    db.refresh(product)
    redis_cache.delete(_product_cache_key(None, None))
    return product


@router.delete("/{product_id}")
def delete_product(
    product_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    product = db.query(Product).filter(Product.id == product_id).first()
    if product is None:
        raise HTTPException(status_code=404, detail="Ürün bulunamadı")
    if product.owner_id != current_user.id:
        raise HTTPException(status_code=403, detail="Yetkisiz")
    db.delete(product)
    db.commit()
    redis_cache.delete(_product_cache_key(None, None))
    return {"status": "deleted"}


@router.post("/{product_id}/images")
def create_upload_url(
    product_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    product = db.query(Product).filter(Product.id == product_id).first()
    if product is None:
        raise HTTPException(status_code=404, detail="Ürün bulunamadı")
    if product.owner_id != current_user.id:
        raise HTTPException(status_code=403, detail="Yetkisiz")

    object_name = f"{product_id}/{uuid4().hex}.jpg"
    presigned = minio_client.create_presigned_put(object_name)

    image = ProductImage(product_id=product_id, url=presigned.file_url)
    db.add(image)
    db.commit()

    return {
        "upload_url": presigned.upload_url,
        "file_url": presigned.file_url,
        "object_name": presigned.object_name,
    }
