"""Doctor availability / time-slot model."""

from __future__ import annotations

import enum

from sqlalchemy import Boolean, Date, Enum, ForeignKey, Integer, String, Time
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base, TimestampMixin, generate_uuid


class LocationType(str, enum.Enum):
    CLINIC = "clinic"
    ONLINE = "online"
    BOTH = "both"


class DoctorAvailability(Base, TimestampMixin):
    """A bookable time slot for a doctor."""

    __tablename__ = "doctor_availability"

    id: Mapped[str] = mapped_column(
        String(36), primary_key=True, default=generate_uuid
    )
    doctor_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("doctor_profiles.id", ondelete="CASCADE"),
        nullable=False, index=True,
    )
    date: Mapped[str] = mapped_column(Date, nullable=False, index=True)
    start_time: Mapped[str] = mapped_column(Time, nullable=False)
    end_time: Mapped[str] = mapped_column(Time, nullable=False)
    slot_duration_minutes: Mapped[int] = mapped_column(Integer, default=30)
    location_type: Mapped[LocationType] = mapped_column(
        Enum(LocationType), default=LocationType.ONLINE, nullable=False
    )
    is_booked: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)

    # ── Relationships ──
    doctor = relationship("DoctorProfile", back_populates="availability_slots")

    def __repr__(self) -> str:
        return f"<Slot {self.date} {self.start_time}-{self.end_time}>"
