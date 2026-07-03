"""SMS provider integration stub (Twilio / MSG91).

Phase 2: Replace with actual API calls.
"""

from __future__ import annotations


class SMSProvider:
    """Abstract SMS sending interface."""

    async def send_sms(self, phone: str, message: str) -> dict:
        """Send an SMS message."""
        print(f"[SMS STUB] To: {phone} | Message: {message}")
        return {"status": "sent", "provider": "stub"}

    async def send_otp(self, phone: str) -> dict:
        """Send an OTP for verification."""
        otp = "123456"  # Stub OTP
        print(f"[SMS STUB] OTP to {phone}: {otp}")
        return {"status": "sent", "otp": otp}

    async def verify_otp(self, phone: str, otp: str) -> bool:
        """Verify an OTP."""
        return otp == "123456"


sms_provider = SMSProvider()
