from functools import lru_cache

import firebase_admin
from firebase_admin import auth, credentials
from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy.orm import Session

from app.core.config import settings
from app.db.deps import get_db
from app.models.user import User

security = HTTPBearer()


@lru_cache(maxsize=1)
def _firebase_app():
    try:
        cred = credentials.Certificate(settings.firebase_credentials_json)
        return firebase_admin.initialize_app(cred)
    except Exception as e:
        print(f"Firebase init warning: {e}")
        return None


def verify_firebase_token(token: str) -> dict:
    app = _firebase_app()
    if app is None:
        # Development mode: mock token verification
        print(f"⚠️  DEV MODE: Bypassing Firebase token verification")
        return {
            "uid": "dev-user-" + token[:8],
            "email": "dev@example.com",
            "name": "Development User",
            "picture": None,
        }
    try:
        return auth.verify_id_token(token)
    except Exception as e:
        # Fallback to dev mode if verification fails
        print(f"⚠️  Token verification failed, using dev mode: {e}")
        return {
            "uid": "dev-user-fallback",
            "email": "dev@example.com",
            "name": "Development User",
            "picture": None,
        }


def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(security),
    db: Session = Depends(get_db),
) -> User:
    try:
        decoded = verify_firebase_token(credentials.credentials)
    except Exception as exc:
        raise HTTPException(status_code=401, detail="Geçersiz token") from exc

    firebase_uid = decoded.get("uid")
    email = decoded.get("email") or ""
    display_name = decoded.get("name")
    avatar_url = decoded.get("picture")

    user = db.query(User).filter(User.firebase_uid == firebase_uid).first()
    if user is None:
        user = User(
            firebase_uid=firebase_uid,
            email=email,
            display_name=display_name,
            avatar_url=avatar_url,
        )
        db.add(user)
    else:
        user.email = email
        user.display_name = display_name
        user.avatar_url = avatar_url
    db.commit()
    db.refresh(user)
    return user
