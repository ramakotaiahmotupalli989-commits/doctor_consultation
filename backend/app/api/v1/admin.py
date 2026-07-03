"""Admin endpoints — dashboard, user management, verification."""

from __future__ import annotations

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.security import require_role
from app.models.appointment import Appointment, AppointmentStatus
from app.models.doctor_profile import DoctorProfile
from app.models.payment import Payment, PaymentStatus
from app.models.user import User, UserRole
from app.schemas.common import APIResponse, PaginatedResponse, PaginationMeta
from app.schemas.user import UserOut

router = APIRouter()


# ── Dashboard ──
@router.get("/dashboard", response_model=APIResponse)
async def admin_dashboard(
    current_user: User = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Get platform KPIs overview."""
    total_patients = (await db.execute(
        select(func.count(User.id)).where(User.role == UserRole.PATIENT)
    )).scalar() or 0

    total_doctors = (await db.execute(
        select(func.count(User.id)).where(User.role == UserRole.DOCTOR)
    )).scalar() or 0

    total_appointments = (await db.execute(
        select(func.count(Appointment.id))
    )).scalar() or 0

    completed_appointments = (await db.execute(
        select(func.count(Appointment.id)).where(
            Appointment.status == AppointmentStatus.COMPLETED
        )
    )).scalar() or 0

    total_revenue = (await db.execute(
        select(func.sum(Payment.amount)).where(
            Payment.status == PaymentStatus.COMPLETED
        )
    )).scalar() or 0.0

    pending_verifications = (await db.execute(
        select(func.count(DoctorProfile.id)).where(
            DoctorProfile.is_credential_verified == False
        )
    )).scalar() or 0

    return APIResponse(
        data={
            "total_patients": total_patients,
            "total_doctors": total_doctors,
            "total_appointments": total_appointments,
            "completed_appointments": completed_appointments,
            "total_revenue": round(total_revenue, 2),
            "pending_verifications": pending_verifications,
        }
    )


# ── User Management ──
@router.get("/users", response_model=PaginatedResponse[UserOut])
async def list_users(
    role: str | None = Query(default=None, pattern="^(patient|doctor|admin)$"),
    search: str | None = Query(default=None),
    page: int = Query(default=1, ge=1),
    per_page: int = Query(default=20, ge=1, le=100),
    current_user: User = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """List all users with optional role and search filters."""
    stmt = select(User)

    if role:
        stmt = stmt.where(User.role == UserRole(role))
    if search:
        search_term = f"%{search}%"
        stmt = stmt.where(
            User.full_name.ilike(search_term) | User.email.ilike(search_term)
        )

    count_stmt = select(func.count()).select_from(stmt.subquery())
    total = (await db.execute(count_stmt)).scalar() or 0

    offset = (page - 1) * per_page
    stmt = stmt.order_by(User.created_at.desc()).offset(offset).limit(per_page)
    results = (await db.execute(stmt)).scalars().all()

    total_pages = (total + per_page - 1) // per_page
    return PaginatedResponse(
        data=[UserOut.model_validate(u) for u in results],
        pagination=PaginationMeta(
            page=page, per_page=per_page, total=total, total_pages=total_pages
        ),
    )


@router.put("/users/{user_id}/block", response_model=APIResponse[UserOut])
async def toggle_block_user(
    user_id: str,
    current_user: User = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Toggle block/unblock a user."""
    result = await db.execute(select(User).where(User.id == user_id))
    user = result.scalar_one_or_none()
    if user is None:
        raise HTTPException(status_code=404, detail="User not found")

    if user.role == UserRole.ADMIN:
        raise HTTPException(status_code=400, detail="Cannot block an admin")

    user.is_blocked = not user.is_blocked
    await db.flush()

    status_msg = "blocked" if user.is_blocked else "unblocked"
    return APIResponse(
        message=f"User {status_msg}",
        data=UserOut.model_validate(user),
    )


# ── Doctor Verification ──
@router.put("/doctors/{doctor_id}/verify", response_model=APIResponse)
async def verify_doctor(
    doctor_id: str,
    current_user: User = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Verify a doctor's credentials."""
    result = await db.execute(
        select(DoctorProfile).where(DoctorProfile.user_id == doctor_id)
    )
    profile = result.scalar_one_or_none()
    if profile is None:
        raise HTTPException(status_code=404, detail="Doctor profile not found")

    profile.is_credential_verified = True

    # Also mark user as verified
    user_result = await db.execute(select(User).where(User.id == doctor_id))
    user = user_result.scalar_one_or_none()
    if user:
        user.is_verified = True

    await db.flush()
    return APIResponse(message="Doctor credentials verified")


@router.put("/doctors/{doctor_id}/activate", response_model=APIResponse)
async def toggle_doctor_activation(
    doctor_id: str,
    current_user: User = Depends(require_role("admin")),
    db: AsyncSession = Depends(get_db),
):
    """Activate or deactivate a doctor account."""
    result = await db.execute(
        select(User).where(User.id == doctor_id, User.role == UserRole.DOCTOR)
    )
    user = result.scalar_one_or_none()
    if user is None:
        raise HTTPException(status_code=404, detail="Doctor not found")

    user.is_active = not user.is_active
    await db.flush()

    status_msg = "activated" if user.is_active else "deactivated"
    return APIResponse(message=f"Doctor {status_msg}")
