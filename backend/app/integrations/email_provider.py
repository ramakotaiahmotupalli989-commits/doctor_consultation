"""Email provider integration stub (SendGrid / AWS SES).

Phase 2: Replace with actual API calls.
"""

from __future__ import annotations


class EmailProvider:
    """Abstract email sending interface."""

    async def send_email(
        self, to: str, subject: str, body_html: str, body_text: str = ""
    ) -> dict:
        """Send an email."""
        print(f"[EMAIL STUB] To: {to} | Subject: {subject}")
        return {"status": "sent", "provider": "stub"}

    async def send_template(
        self, to: str, template_id: str, data: dict
    ) -> dict:
        """Send an email using a template."""
        print(f"[EMAIL STUB] Template {template_id} to {to}")
        return {"status": "sent", "provider": "stub"}


email_provider = EmailProvider()
