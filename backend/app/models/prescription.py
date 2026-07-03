"""Prescription model — doctor-uploaded prescriptions."""

from __future__ import annotations

import enum

from sqlalchemy import Enum, ForeignKey, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base, TimestampMixin, generate_uuid


class FileType(str, enum.Enum):
    PDF = "pdf"
    IMAGE = "image"


class Prescription(Base, TimestampMixin):
    """A prescription uploaded by the doctor after consultation."""

    __tablename__ = "prescriptions"

    id: Mapped[str] = mapped_column(
        String(36), primary_key=True, default=generate_uuid
    )
    appointment_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("appointments.id", ondelete="CASCADE"),
        unique=True, nullable=False,
    )
    doctor_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False, index=True,
    )
    patient_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False, index=True,
    )
    file_url: Mapped[str] = mapped_column(String(500), nullable=False)
    file_type: Mapped[FileType] = mapped_column(
        Enum(FileType), default=FileType.PDF, nullable=False
    )
    notes: Mapped[str | None] = mapped_column(Text, nullable=True)

    # ── Relationships ──
    appointment = relationship("Appointment", back_populates="prescription")
    doctor = relationship("User", foreign_keys=[doctor_id], lazy="selectin")
    patient = relationship("User", foreign_keys=[patient_id], lazy="selectin")

    def __repr__(self) -> str:
        return f"<Prescription {self.id[:8]} — {self.file_type.value}>"
