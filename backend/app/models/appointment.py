"""Appointment model — booking records between patients and doctors."""

from __future__ import annotations

import enum

from sqlalchemy import Date, Enum, ForeignKey, String, Text, Time
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base, TimestampMixin, generate_uuid


class AppointmentStatus(str, enum.Enum):
    PENDING = "pending"
    CONFIRMED = "confirmed"
    REJECTED = "rejected"
    COMPLETED = "completed"
    CANCELLED = "cancelled"
    RESCHEDULED = "rescheduled"


class AppointmentType(str, enum.Enum):
    IN_PERSON = "in_person"
    VIDEO = "video"


class Appointment(Base, TimestampMixin):
    """A booked appointment between a patient and a doctor."""

    __tablename__ = "appointments"

    id: Mapped[str] = mapped_column(
        String(36), primary_key=True, default=generate_uuid
    )
    patient_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False, index=True,
    )
    doctor_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False, index=True,
    )
    availability_id: Mapped[str | None] = mapped_column(
        String(36), ForeignKey("doctor_availability.id", ondelete="SET NULL"),
        nullable=True,
    )
    date: Mapped[str] = mapped_column(Date, nullable=False, index=True)
    start_time: Mapped[str] = mapped_column(Time, nullable=False)
    end_time: Mapped[str] = mapped_column(Time, nullable=False)
    appointment_type: Mapped[AppointmentType] = mapped_column(
        Enum(AppointmentType), default=AppointmentType.VIDEO, nullable=False
    )
    status: Mapped[AppointmentStatus] = mapped_column(
        Enum(AppointmentStatus),
        default=AppointmentStatus.PENDING,
        nullable=False,
        index=True,
    )
    reason: Mapped[str | None] = mapped_column(Text, nullable=True)
    notes: Mapped[str | None] = mapped_column(Text, nullable=True)
    cancellation_reason: Mapped[str | None] = mapped_column(Text, nullable=True)

    # ── Video call ──
    video_room_id: Mapped[str | None] = mapped_column(String(255), nullable=True)
    video_token: Mapped[str | None] = mapped_column(String(500), nullable=True)

    # ── Relationships ──
    patient = relationship("User", foreign_keys=[patient_id], lazy="selectin")
    doctor = relationship("User", foreign_keys=[doctor_id], lazy="selectin")
    availability = relationship("DoctorAvailability", lazy="selectin")
    payment = relationship("Payment", back_populates="appointment", uselist=False, lazy="selectin")
    prescription = relationship(
        "Prescription", back_populates="appointment", uselist=False, lazy="selectin"
    )
    review = relationship(
        "Review", back_populates="appointment", uselist=False, lazy="selectin"
    )

    def __repr__(self) -> str:
        return f"<Appointment {self.id[:8]} {self.status.value}>"
