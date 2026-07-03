"""Doctor endpoints — search, profile, availability management."""

from __future__ import annotations

from datetime import date
from typing import List

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import and_, func, or_, select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.core.database import get_db
from app.core.security import get_current_user, require_role
from app.models.availability import DoctorAvailability, LocationType
from app.models.doctor_profile import DoctorProfile
from app.models.user import User, UserRole
from app.schemas.common import APIResponse, PaginatedResponse, PaginationMeta
from app.schemas.doctor import (
    AvailabilityBulkCreate,
    AvailabilityCreate,
    AvailabilityOut,
    DoctorFullOut,
    DoctorProfileOut,
    DoctorProfileUpdate,
)

router = APIRouter()


@router.get("", response_model=PaginatedResponse[DoctorFullOut])
async def search_doctors(
    query: str | None = Query(default=None, description="Search by name or specialty"),
    specialty: str | None = Query(default=None),
    city: str | None = Query(default=None),
    gender: str | None = Query(default=None),
    min_fee: float | None = Query(default=None, ge=0),
    max_fee: float | None = Query(default=None, ge=0),
    min_rating: float | None = Query(default=None, ge=0, le=5),
    page: int = Query(default=1, ge=1),
    per_page: int = Query(default=20, ge=1, le=100),
    db: AsyncSession = Depends(get_db),
):
    """Search doctors with filters. Public endpoint."""
    stmt = (
        select(User)
        .join(DoctorProfile, DoctorProfile.user_id == User.id)
        .where(
            User.role == UserRole.DOCTOR,
            User.is_active == True,
            User.is_blocked == False,
        )
        .options(selectinload(User.doctor_profile))
    )

    # ── Filters ──
    if query:
        search = f"%{query}%"
        stmt = stmt.where(
            or_(
                User.full_name.ilike(search),
                DoctorProfile.specialty.ilike(search),
                DoctorProfile.qualification.ilike(search),
            )
        )
    if specialty:
        stmt = stmt.where(DoctorProfile.specialty.ilike(f"%{specialty}%"))
    if city:
        stmt = stmt.where(DoctorProfile.city.ilike(f"%{city}%"))
    if gender:
        stmt = stmt.where(DoctorProfile.gender == gender)
    if min_fee is not None:
        stmt = stmt.where(DoctorProfile.consultation_fee >= min_fee)
    if max_fee is not None:
        stmt = stmt.where(DoctorProfile.consultation_fee <= max_fee)
    if min_rating is not None:
        stmt = stmt.where(DoctorProfile.avg_rating >= min_rating)

    # ── Count ──
    count_stmt = select(func.count()).select_from(stmt.subquery())
    total = (await db.execute(count_stmt)).scalar() or 0

    # ── Paginate ──
    offset = (page - 1) * per_page
    stmt = stmt.order_by(DoctorProfile.avg_rating.desc()).offset(offset).limit(per_page)
    results = (await db.execute(stmt)).scalars().all()

    doctors = []
    for user in results:
        dp = user.doctor_profile
        if dp:
            doctors.append(
                DoctorFullOut(
                    id=user.id,
                    email=user.email,
                    full_name=user.full_name,
                    phone=user.phone,
                    avatar_url=user.avatar_url,
                    is_verified=user.is_verified,
                    profile=DoctorProfileOut.model_validate(dp),
                )
            )

    total_pages = (total + per_page - 1) // per_page
    return PaginatedResponse(
        data=doctors,
        pagination=PaginationMeta(
            page=page, per_page=per_page, total=total, total_pages=total_pages
        ),
    )


@router.get("/{doctor_id}", response_model=APIResponse[DoctorFullOut])
async def get_doctor(doctor_id: str, db: AsyncSession = Depends(get_db)):
    """Get a doctor's full profile. Public endpoint."""
    result = await db.execute(
        select(User)
        .where(User.id == doctor_id, User.role == UserRole.DOCTOR)
        .options(selectinload(User.doctor_profile))
    )
    user = result.scalar_one_or_none()

    if user is None:
        raise HTTPException(status_code=404, detail="Doctor not found")

    dp = user.doctor_profile
    if dp is None:
        raise HTTPException(status_code=404, detail="Doctor profile not found")

    return APIResponse(
        data=DoctorFullOut(
            id=user.id,
            email=user.email,
            full_name=user.full_name,
            phone=user.phone,
            avatar_url=user.avatar_url,
            is_verified=user.is_verified,
            profile=DoctorProfileOut.model_validate(dp),
        )
    )


@router.put("/profile", response_model=APIResponse[DoctorProfileOut])
async def update_doctor_profile(
    payload: DoctorProfileUpdate,
    current_user: User = Depends(require_role("doctor")),
    db: AsyncSession = Depends(get_db),
):
    """Update the authenticated doctor's profile."""
    result = await db.execute(
        select(DoctorProfile).where(DoctorProfile.user_id == current_user.id)
    )
    profile = result.scalar_one_or_none()

    if profile is None:
        raise HTTPException(status_code=404, detail="Doctor profile not found")

    update_data = payload.model_dump(exclude_unset=True)
    for key, value in update_data.items():
        setattr(profile, key, value)

    await db.flush()
    return APIResponse(data=DoctorProfileOut.model_validate(profile))


# ── Availability ──
@router.get("/{doctor_id}/availability", response_model=APIResponse[List[AvailabilityOut]])
async def get_doctor_availability(
    doctor_id: str,
    date_from: date | None = Query(default=None),
    date_to: date | None = Query(default=None),
    db: AsyncSession = Depends(get_db),
):
    """Get a doctor's available slots. Public endpoint."""
    # Find the doctor profile
    result = await db.execute(
        select(DoctorProfile).where(DoctorProfile.user_id == doctor_id)
    )
    profile = result.scalar_one_or_none()
    if profile is None:
        raise HTTPException(status_code=404, detail="Doctor not found")

    stmt = select(DoctorAvailability).where(
        DoctorAvailability.doctor_id == profile.id,
        DoctorAvailability.is_booked == False,
    )
    if date_from:
        stmt = stmt.where(DoctorAvailability.date >= date_from)
    if date_to:
        stmt = stmt.where(DoctorAvailability.date <= date_to)

    stmt = stmt.order_by(DoctorAvailability.date, DoctorAvailability.start_time)
    results = (await db.execute(stmt)).scalars().all()

    return APIResponse(
        data=[AvailabilityOut.model_validate(s) for s in results]
    )


@router.post("/availability", response_model=APIResponse[List[AvailabilityOut]], status_code=201)
async def create_availability(
    payload: AvailabilityBulkCreate,
    current_user: User = Depends(require_role("doctor")),
    db: AsyncSession = Depends(get_db),
):
    """Create availability slots for the authenticated doctor."""
    result = await db.execute(
        select(DoctorProfile).where(DoctorProfile.user_id == current_user.id)
    )
    profile = result.scalar_one_or_none()
    if profile is None:
        raise HTTPException(status_code=404, detail="Doctor profile not found")

    created = []
    for slot in payload.slots:
        avail = DoctorAvailability(
            doctor_id=profile.id,
            date=slot.date,
            start_time=slot.start_time,
            end_time=slot.end_time,
            slot_duration_minutes=slot.slot_duration_minutes,
            location_type=LocationType(slot.location_type),
        )
        db.add(avail)
        created.append(avail)

    await db.flush()
    return APIResponse(
        message=f"Created {len(created)} availability slots",
        data=[AvailabilityOut.model_validate(s) for s in created],
    )


@router.delete("/availability/{slot_id}", response_model=APIResponse)
async def delete_availability(
    slot_id: str,
    current_user: User = Depends(require_role("doctor")),
    db: AsyncSession = Depends(get_db),
):
    """Delete an availability slot (only if not booked)."""
    result = await db.execute(
        select(DoctorProfile).where(DoctorProfile.user_id == current_user.id)
    )
    profile = result.scalar_one_or_none()
    if profile is None:
        raise HTTPException(status_code=404, detail="Doctor profile not found")

    slot_result = await db.execute(
        select(DoctorAvailability).where(
            DoctorAvailability.id == slot_id,
            DoctorAvailability.doctor_id == profile.id,
        )
    )
    slot = slot_result.scalar_one_or_none()

    if slot is None:
        raise HTTPException(status_code=404, detail="Slot not found")

    if slot.is_booked:
        raise HTTPException(
            status_code=400, detail="Cannot delete a booked slot"
        )

    await db.delete(slot)
    return APIResponse(message="Slot deleted")
