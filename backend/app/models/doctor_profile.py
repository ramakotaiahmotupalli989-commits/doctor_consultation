"""Doctor profile model — specialty, credentials, fees."""

from __future__ import annotations

from sqlalchemy import (
    Boolean, Float, ForeignKey, Integer, String, Text,
)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base, TimestampMixin, generate_uuid


class DoctorProfile(Base, TimestampMixin):
    """Extended profile for users with the 'doctor' role."""

    __tablename__ = "doctor_profiles"

    id: Mapped[str] = mapped_column(
        String(36), primary_key=True, default=generate_uuid
    )
    user_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"),
        unique=True, nullable=False, index=True,
    )

    # ── Professional info ──
    specialty: Mapped[str] = mapped_column(String(100), nullable=False, index=True)
    qualification: Mapped[str] = mapped_column(String(255), nullable=False)
    experience_years: Mapped[int] = mapped_column(Integer, default=0)
    bio: Mapped[str | None] = mapped_column(Text, nullable=True)

    # ── Consultation ──
    consultation_fee: Mapped[float] = mapped_column(Float, default=0.0)
    clinic_name: Mapped[str | None] = mapped_column(String(200), nullable=True)
    clinic_address: Mapped[str | None] = mapped_column(String(500), nullable=True)
    city: Mapped[str | None] = mapped_column(String(100), nullable=True, index=True)
    latitude: Mapped[float | None] = mapped_column(Float, nullable=True)
    longitude: Mapped[float | None] = mapped_column(Float, nullable=True)

    # ── Verification ──
    license_number: Mapped[str | None] = mapped_column(String(100), nullable=True)
    license_document_url: Mapped[str | None] = mapped_column(String(500), nullable=True)
    is_credential_verified: Mapped[bool] = mapped_column(
        Boolean, default=False, nullable=False
    )

    # ── Ratings ──
    avg_rating: Mapped[float] = mapped_column(Float, default=0.0)
    total_reviews: Mapped[int] = mapped_column(Integer, default=0)

    # ── Gender (for patient filter) ──
    gender: Mapped[str | None] = mapped_column(String(20), nullable=True)

    # ── Relationships ──
    user = relationship("User", back_populates="doctor_profile")
    availability_slots = relationship(
        "DoctorAvailability", back_populates="doctor", lazy="dynamic"
    )

    def __repr__(self) -> str:
        return f"<DoctorProfile {self.specialty} — {self.user_id}>"
