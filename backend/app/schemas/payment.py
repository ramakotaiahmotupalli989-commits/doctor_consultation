"""Payment schemas."""

from __future__ import annotations

from datetime import datetime

from pydantic import BaseModel


class PaymentCreate(BaseModel):
    """Initiate payment for an appointment."""
    appointment_id: str
    amount: float
    currency: str = "INR"


class PaymentOut(BaseModel):
    """Payment output."""
    id: str
    appointment_id: str
    patient_id: str
    amount: float
    currency: str
    status: str
    gateway_order_id: str | None = None
    gateway_payment_id: str | None = None
    method: str | None = None
    created_at: datetime

    class Config:
        from_attributes = True


class PaymentWebhook(BaseModel):
    """Payment gateway webhook payload (generic)."""
    order_id: str
    payment_id: str
    status: str
    method: str | None = None
    signature: str | None = None
