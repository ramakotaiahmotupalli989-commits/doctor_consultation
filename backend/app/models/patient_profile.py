"""Patient profile model — health information."""

from __future__ import annotations

from sqlalchemy import Date, ForeignKey, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base, TimestampMixin, generate_uuid


class PatientProfile(Base, TimestampMixin):
    """Extended profile for users with the 'patient' role."""

    __tablename__ = "patient_profiles"

    id: Mapped[str] = mapped_column(
        String(36), primary_key=True, default=generate_uuid
    )
    user_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"),
        unique=True, nullable=False, index=True,
    )

    # ── Personal ──
    date_of_birth: Mapped[str | None] = mapped_column(Date, nullable=True)
    gender: Mapped[str | None] = mapped_column(String(20), nullable=True)

    # ── Health info ──
    blood_group: Mapped[str | None] = mapped_column(String(10), nullable=True)
    allergies: Mapped[str | None] = mapped_column(Text, nullable=True)
    medical_conditions: Mapped[str | None] = mapped_column(Text, nullable=True)

    # ── Emergency ──
    emergency_contact_name: Mapped[str | None] = mapped_column(
        String(150), nullable=True
    )
    emergency_contact_phone: Mapped[str | None] = mapped_column(
        String(20), nullable=True
    )

    # ── Relationships ──
    user = relationship("User", back_populates="patient_profile")

    def __repr__(self) -> str:
        return f"<PatientProfile {self.user_id}>"
