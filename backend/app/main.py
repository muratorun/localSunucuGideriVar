from fastapi import Depends, FastAPI
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session
import uvicorn

from app.core.config import settings
from app.db.base import Base
from app.db.deps import get_db
from app.db.session import engine
from app.middleware.rate_limit import RateLimitMiddleware
from app.models.analytics_event import AnalyticsEvent
from app.routers import admin, analytics, auth, favorites, products, reports, users
from app.services.minio_client import minio_client
from app import models  # noqa: F401

app = FastAPI(title=settings.app_name)

app.add_middleware(RateLimitMiddleware)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"]
)

app.include_router(auth.router, prefix="/api/v1")
app.include_router(users.router, prefix="/api/v1")
app.include_router(products.router, prefix="/api/v1")
app.include_router(favorites.router, prefix="/api/v1")
app.include_router(reports.router, prefix="/api/v1")
app.include_router(analytics.router, prefix="/api/v1")
app.include_router(admin.router, prefix="/api/v1")


@app.on_event("startup")
def on_startup():
    Base.metadata.create_all(bind=engine)
    minio_client.ensure_bucket()


@app.get("/")
def root():
    return {"status": "ok", "service": settings.app_name}


@app.post("/test-write")
def test_write(payload: dict | None = None, db: Session = Depends(get_db)):
    event = AnalyticsEvent(
        user_id=None,
        event_name="test-write",
        payload_json=payload or {"ok": True},
    )
    db.add(event)
    db.commit()
    db.refresh(event)
    return {"status": "ok", "id": event.id}


if __name__ == "__main__":
    uvicorn.run("app.main:app", host="0.0.0.0", port=8000, reload=False)
