"""Review endpoints — submit and view reviews."""

from __future__ import annotations

from typing import List

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.security import get_current_user, require_role
from app.models.appointment import Appointment, AppointmentStatus
from app.models.doctor_profile import DoctorProfile
from app.models.review import Review
from app.models.user import User, UserRole
from app.schemas.common import APIResponse, PaginatedResponse, PaginationMeta
from app.schemas.review import ReviewCreate, ReviewOut

router = APIRouter()


@router.post("", response_model=APIResponse[ReviewOut], status_code=201)
async def create_review(
    payload: ReviewCreate,
    current_user: User = Depends(require_role("patient")),
    db: AsyncSession = Depends(get_db),
):
    """Submit a review for a completed appointment (patient only)."""
    # Verify appointment exists, belongs to patient, and is completed
    result = await db.execute(
        select(Appointment).where(
            Appointment.id == payload.appointment_id,
            Appointment.patient_id == current_user.id,
        )
    )
    appt = result.scalar_one_or_none()
    if appt is None:
        raise HTTPException(status_code=404, detail="Appointment not found")

    if appt.status != AppointmentStatus.COMPLETED:
        raise HTTPException(
            status_code=400,
            detail="Can only review completed appointments",
        )

    # Check if already reviewed
    existing = await db.execute(
        select(Review).where(Review.appointment_id == payload.appointment_id)
    )
    if existing.scalar_one_or_none():
        raise HTTPException(status_code=409, detail="Already reviewed")

    review = Review(
        appointment_id=payload.appointment_id,
        patient_id=current_user.id,
        doctor_id=appt.doctor_id,
        rating=payload.rating,
        comment=payload.comment,
    )
    db.add(review)
    await db.flush()

    # Update doctor's average rating
    rating_result = await db.execute(
        select(
            func.avg(Review.rating).label("avg"),
            func.count(Review.id).label("cnt"),
        ).where(Review.doctor_id == appt.doctor_id)
    )
    row = rating_result.one()
    if row.avg is not None:
        profile_result = await db.execute(
            select(DoctorProfile).where(
                DoctorProfile.user_id == appt.doctor_id
            )
        )
        profile = profile_result.scalar_one_or_none()
        if profile:
            profile.avg_rating = round(float(row.avg), 2)
            profile.total_reviews = row.cnt

    await db.flush()

    return APIResponse(
        message="Review submitted",
        data=ReviewOut(
            id=review.id,
            appointment_id=review.appointment_id,
            patient_id=review.patient_id,
            doctor_id=review.doctor_id,
            patient_name=current_user.full_name,
            rating=review.rating,
            comment=review.comment,
            created_at=review.created_at,
        ),
    )


@router.get("/doctor/{doctor_id}", response_model=PaginatedResponse[ReviewOut])
async def get_doctor_reviews(
    doctor_id: str,
    page: int = Query(default=1, ge=1),
    per_page: int = Query(default=20, ge=1, le=100),
    db: AsyncSession = Depends(get_db),
):
    """Get all reviews for a doctor. Public endpoint."""
    stmt = select(Review).where(Review.doctor_id == doctor_id)

    count_stmt = select(func.count()).select_from(stmt.subquery())
    total = (await db.execute(count_stmt)).scalar() or 0

    offset = (page - 1) * per_page
    stmt = stmt.order_by(Review.created_at.desc()).offset(offset).limit(per_page)
    results = (await db.execute(stmt)).scalars().all()

    reviews = []
    for r in results:
        reviews.append(
            ReviewOut(
                id=r.id,
                appointment_id=r.appointment_id,
                patient_id=r.patient_id,
                doctor_id=r.doctor_id,
                patient_name=r.patient.full_name if r.patient else None,
                rating=r.rating,
                comment=r.comment,
                created_at=r.created_at,
            )
        )

    total_pages = (total + per_page - 1) // per_page
    return PaginatedResponse(
        data=reviews,
        pagination=PaginationMeta(
            page=page, per_page=per_page, total=total, total_pages=total_pages
        ),
    )
