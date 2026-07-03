"""Doctor schemas — profile, search, availability DTOs."""

from __future__ import annotations

from datetime import date, time, datetime
from typing import List, Optional

from pydantic import BaseModel, Field


# ── Doctor profile ──
class DoctorProfileOut(BaseModel):
    """Doctor profile output."""
    id: str
    user_id: str
    specialty: str
    qualification: str
    experience_years: int
    bio: str | None = None
    consultation_fee: float
    clinic_name: str | None = None
    clinic_address: str | None = None
    city: str | None = None
    gender: str | None = None
    license_number: str | None = None
    is_credential_verified: bool = False
    avg_rating: float = 0.0
    total_reviews: int = 0

    class Config:
        from_attributes = True


class DoctorProfileUpdate(BaseModel):
    """Doctor profile update payload."""
    specialty: str | None = None
    qualification: str | None = None
    experience_years: int | None = None
    bio: str | None = None
    consultation_fee: float | None = None
    clinic_name: str | None = None
    clinic_address: str | None = None
    city: str | None = None
    gender: str | None = None
    license_number: str | None = None
    license_document_url: str | None = None


class DoctorCreateProfile(BaseModel):
    """Initial doctor profile creation (during registration)."""
    specialty: str = Field(min_length=2, max_length=100)
    qualification: str = Field(min_length=2, max_length=255)
    experience_years: int = Field(ge=0, le=60)
    consultation_fee: float = Field(ge=0)
    city: str | None = None
    gender: str | None = None


class DoctorFullOut(BaseModel):
    """Doctor with user info + professional profile."""
    id: str
    email: str
    full_name: str
    phone: str | None = None
    avatar_url: str | None = None
    is_verified: bool
    profile: DoctorProfileOut

    class Config:
        from_attributes = True


# ── Doctor search ──
class DoctorSearchParams(BaseModel):
    """Query parameters for searching doctors."""
    query: str | None = None          # Search by name / specialty
    specialty: str | None = None
    city: str | None = None
    gender: str | None = None
    min_fee: float | None = None
    max_fee: float | None = None
    min_rating: float | None = None
    available_date: date | None = None
    page: int = Field(default=1, ge=1)
    per_page: int = Field(default=20, ge=1, le=100)


# ── Availability ──
class AvailabilityCreate(BaseModel):
    """Create a doctor availability slot."""
    date: date
    start_time: time
    end_time: time
    slot_duration_minutes: int = Field(default=30, ge=10, le=120)
    location_type: str = Field(default="online", pattern="^(clinic|online|both)$")


class AvailabilityOut(BaseModel):
    """Availability slot output."""
    id: str
    doctor_id: str
    date: date
    start_time: time
    end_time: time
    slot_duration_minutes: int
    location_type: str
    is_booked: bool

    class Config:
        from_attributes = True


class AvailabilityBulkCreate(BaseModel):
    """Create multiple availability slots at once."""
    slots: List[AvailabilityCreate]
