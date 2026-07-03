"""Payment gateway integration stub (Razorpay / Cashfree).

Phase 2: Replace with actual API calls.
"""

from __future__ import annotations

import uuid
from typing import Optional


class PaymentGateway:
    """Abstract payment gateway interface."""

    async def create_order(
        self, amount: float, currency: str = "INR", notes: Optional[dict] = None
    ) -> dict:
        """Create a payment order. Returns order_id and checkout details."""
        # Stub: generate a fake order ID
        return {
            "order_id": f"order_{uuid.uuid4().hex[:16]}",
            "amount": amount,
            "currency": currency,
            "status": "created",
            "checkout_url": None,
        }

    async def verify_payment(
        self, order_id: str, payment_id: str, signature: str
    ) -> bool:
        """Verify payment signature from gateway webhook."""
        # Stub: always return True
        return True

    async def refund(self, payment_id: str, amount: float) -> dict:
        """Initiate a refund."""
        return {
            "refund_id": f"refund_{uuid.uuid4().hex[:16]}",
            "amount": amount,
            "status": "processed",
        }


payment_gateway = PaymentGateway()
