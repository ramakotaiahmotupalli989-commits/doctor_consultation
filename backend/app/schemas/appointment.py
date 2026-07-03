"""Appointment schemas — booking, status updates, listing DTOs."""

from __future__ import annotations

from datetime import date, time, datetime
from typing import Optional

from pydantic import BaseModel, Field


class AppointmentCreate(BaseModel):
    """Book a new appointment."""
    doctor_id: str
    availability_id: str
    date: date
    start_time: time
    end_time: time
    appointment_type: str = Field(
        default="video", pattern="^(in_person|video)$"
    )
    reason: str | None = None


class AppointmentReschedule(BaseModel):
    """Reschedule an existing appointment."""
    new_availability_id: str
    new_date: date
    new_start_time: time
    new_end_time: time


class AppointmentCancel(BaseModel):
    """Cancel an appointment with reason."""
    cancellation_reason: str | None = None


class AppointmentReject(BaseModel):
    """Reject a booking with reason."""
    rejection_reason: str | None = None


class AppointmentOut(BaseModel):
    """Appointment output with related info."""
    id: str
    patient_id: str
    doctor_id: str
    patient_name: str | None = None
    doctor_name: str | None = None
    date: date
    start_time: time
    end_time: time
    appointment_type: str
    status: str
    reason: str | None = None
    notes: str | None = None
    cancellation_reason: str | None = None
    created_at: datetime

    # ── Nested info (optional) ──
    doctor_specialty: str | None = None
    doctor_avatar: str | None = None
    patient_avatar: str | None = None
    consultation_fee: float | None = None

    class Config:
        from_attributes = True


class AppointmentListParams(BaseModel):
    """Query params for listing appointments."""
    status: str | None = None
    date_from: date | None = None
    date_to: date | None = None
    page: int = Field(default=1, ge=1)
    per_page: int = Field(default=20, ge=1, le=100)
