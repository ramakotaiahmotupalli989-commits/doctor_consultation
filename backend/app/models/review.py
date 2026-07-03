"""Review model — patient ratings for doctors."""

from __future__ import annotations

from sqlalchemy import Float, ForeignKey, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base, TimestampMixin, generate_uuid


class Review(Base, TimestampMixin):
    """A patient review and rating for a completed appointment."""

    __tablename__ = "reviews"

    id: Mapped[str] = mapped_column(
        String(36), primary_key=True, default=generate_uuid
    )
    appointment_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("appointments.id", ondelete="CASCADE"),
        unique=True, nullable=False,
    )
    patient_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False, index=True,
    )
    doctor_id: Mapped[str] = mapped_column(
        String(36), ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False, index=True,
    )
    rating: Mapped[float] = mapped_column(Float, nullable=False)  # 1.0 - 5.0
    comment: Mapped[str | None] = mapped_column(Text, nullable=True)

    # ── Relationships ──
    appointment = relationship("Appointment", back_populates="review")
    patient = relationship("User", foreign_keys=[patient_id], lazy="selectin")
    doctor = relationship("User", foreign_keys=[doctor_id], lazy="selectin")

    def __repr__(self) -> str:
        return f"<Review {self.rating}★ by {self.patient_id[:8]}>"
