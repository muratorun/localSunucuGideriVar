from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.security import get_current_user
from app.db.deps import get_db
from app.models.analytics_event import AnalyticsEvent
from app.models.user import User
from app.schemas.analytics import AnalyticsEventCreate

router = APIRouter(prefix="/analytics", tags=["analytics"])


@router.post("/event")
def create_event(
    payload: AnalyticsEventCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    event = AnalyticsEvent(
        user_id=current_user.id,
        event_name=payload.event_name,
        payload_json=payload.payload_json,
    )
    db.add(event)
    db.commit()
    return {"status": "ok"}
