from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.security import get_current_user
from app.db.deps import get_db
from app.models.report import Report
from app.models.user import User

router = APIRouter(prefix="/admin", tags=["admin"])


def _ensure_admin(user: User):
    if not settings.admin_emails:
        return
    allowed = {email.strip() for email in settings.admin_emails.split(",") if email.strip()}
    if user.email not in allowed:
        raise HTTPException(status_code=403, detail="Admin yetkisi gerekli")


@router.get("/reports")
def list_reports(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    _ensure_admin(current_user)
    reports = db.query(Report).order_by(Report.created_at.desc()).all()
    return [
        {
            "id": report.id,
            "reporter_id": report.reporter_id,
            "product_id": report.product_id,
            "reason": report.reason,
            "created_at": report.created_at,
        }
        for report in reports
    ]
