"""Review schemas."""

from __future__ import annotations

from datetime import datetime

from pydantic import BaseModel, Field


class ReviewCreate(BaseModel):
    """Create a review for a completed appointment."""
    appointment_id: str
    rating: float = Field(ge=1.0, le=5.0)
    comment: str | None = None


class ReviewOut(BaseModel):
    """Review output."""
    id: str
    appointment_id: str
    patient_id: str
    doctor_id: str
    patient_name: str | None = None
    rating: float
    comment: str | None = None
    created_at: datetime

    class Config:
        from_attributes = True
