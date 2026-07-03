"""Prescription schemas."""

from __future__ import annotations

from datetime import datetime

from pydantic import BaseModel


class PrescriptionOut(BaseModel):
    """Prescription output."""
    id: str
    appointment_id: str
    doctor_id: str
    patient_id: str
    file_url: str
    file_type: str
    notes: str | None = None
    doctor_name: str | None = None
    created_at: datetime

    class Config:
        from_attributes = True
