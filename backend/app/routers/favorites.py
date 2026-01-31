from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.security import get_current_user
from app.db.deps import get_db
from app.models.favorite import Favorite
from app.models.product import Product
from app.models.user import User
from app.schemas.favorite import FavoriteResponse

router = APIRouter(prefix="/favorites", tags=["favorites"])


@router.get("", response_model=list[FavoriteResponse])
def list_favorites(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    favorites = (
        db.query(Favorite)
        .join(Product, Favorite.product_id == Product.id)
        .filter(Favorite.user_id == current_user.id)
        .all()
    )
    response = []
    for favorite in favorites:
        product = db.query(Product).filter(Product.id == favorite.product_id).first()
        response.append(FavoriteResponse(id=favorite.id, product=product, created_at=favorite.created_at))
    return response


@router.post("/{product_id}")
def add_favorite(
    product_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    existing = (
        db.query(Favorite)
        .filter(Favorite.user_id == current_user.id, Favorite.product_id == product_id)
        .first()
    )
    if existing:
        return {"status": "exists"}
    favorite = Favorite(user_id=current_user.id, product_id=product_id)
    db.add(favorite)
    db.commit()
    return {"status": "added"}


@router.delete("/{product_id}")
def remove_favorite(
    product_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    favorite = (
        db.query(Favorite)
        .filter(Favorite.user_id == current_user.id, Favorite.product_id == product_id)
        .first()
    )
    if favorite is None:
        return {"status": "missing"}
    db.delete(favorite)
    db.commit()
    return {"status": "removed"}
