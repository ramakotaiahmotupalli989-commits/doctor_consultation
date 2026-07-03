"""User schemas — profile data transfer objects."""

from __future__ import annotations

from datetime import datetime

from pydantic import BaseModel, EmailStr


class UserOut(BaseModel):
    """Full user output (admin view)."""
    id: str
    email: str
    phone: str | None = None
    full_name: str
    role: str
    avatar_url: str | None = None
    is_active: bool
    is_blocked: bool
    is_verified: bool
    created_at: datetime

    class Config:
        from_attributes = True


class UserUpdate(BaseModel):
    """User profile update payload."""
    full_name: str | None = None
    phone: str | None = None
    avatar_url: str | None = None


class PatientProfileOut(BaseModel):
    """Patient profile output."""
    id: str
    user_id: str
    date_of_birth: str | None = None
    gender: str | None = None
    blood_group: str | None = None
    allergies: str | None = None
    medical_conditions: str | None = None
    emergency_contact_name: str | None = None
    emergency_contact_phone: str | None = None

    class Config:
        from_attributes = True


class PatientProfileUpdate(BaseModel):
    """Patient profile update payload."""
    date_of_birth: str | None = None
    gender: str | None = None
    blood_group: str | None = None
    allergies: str | None = None
    medical_conditions: str | None = None
    emergency_contact_name: str | None = None
    emergency_contact_phone: str | None = None


class PatientFullOut(BaseModel):
    """Patient with user info + health profile."""
    user: UserOut
    profile: PatientProfileOut | None = None
