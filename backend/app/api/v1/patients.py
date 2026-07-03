"""Patient endpoints — profile management."""

from __future__ import annotations

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.security import get_current_user, require_role
from app.models.patient_profile import PatientProfile
from app.models.user import User, UserRole
from app.schemas.common import APIResponse
from app.schemas.user import (
    PatientFullOut,
    PatientProfileOut,
    PatientProfileUpdate,
    UserOut,
    UserUpdate,
)

router = APIRouter()


@router.get("/profile", response_model=APIResponse[PatientFullOut])
async def get_patient_profile(
    current_user: User = Depends(require_role("patient")),
    db: AsyncSession = Depends(get_db),
):
    """Get the authenticated patient's full profile."""
    result = await db.execute(
        select(PatientProfile).where(PatientProfile.user_id == current_user.id)
    )
    profile = result.scalar_one_or_none()

    return APIResponse(
        data=PatientFullOut(
            user=UserOut.model_validate(current_user),
            profile=PatientProfileOut.model_validate(profile) if profile else None,
        )
    )


@router.put("/profile", response_model=APIResponse[PatientFullOut])
async def update_patient_profile(
    payload: PatientProfileUpdate,
    current_user: User = Depends(require_role("patient")),
    db: AsyncSession = Depends(get_db),
):
    """Update the authenticated patient's health profile."""
    result = await db.execute(
        select(PatientProfile).where(PatientProfile.user_id == current_user.id)
    )
    profile = result.scalar_one_or_none()

    if profile is None:
        # Create profile if it doesn't exist
        profile = PatientProfile(user_id=current_user.id)
        db.add(profile)

    update_data = payload.model_dump(exclude_unset=True)
    for key, value in update_data.items():
        setattr(profile, key, value)

    await db.flush()

    return APIResponse(
        message="Profile updated",
        data=PatientFullOut(
            user=UserOut.model_validate(current_user),
            profile=PatientProfileOut.model_validate(profile),
        ),
    )


@router.put("/user", response_model=APIResponse[UserOut])
async def update_user_info(
    payload: UserUpdate,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Update basic user info (name, phone, avatar)."""
    update_data = payload.model_dump(exclude_unset=True)
    for key, value in update_data.items():
        setattr(current_user, key, value)

    await db.flush()
    return APIResponse(
        message="User info updated",
        data=UserOut.model_validate(current_user),
    )
