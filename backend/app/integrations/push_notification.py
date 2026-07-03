"""Push notification integration stub (Firebase Cloud Messaging).

Phase 2: Replace with actual FCM calls.
"""

from __future__ import annotations


class PushNotificationService:
    """Abstract push notification interface."""

    async def send_to_device(
        self, device_token: str, title: str, body: str, data: dict | None = None
    ) -> dict:
        """Send push notification to a specific device."""
        print(f"[PUSH STUB] Token: {device_token[:20]}... | Title: {title}")
        return {"status": "sent", "provider": "stub"}

    async def send_to_topic(
        self, topic: str, title: str, body: str, data: dict | None = None
    ) -> dict:
        """Send push notification to a topic."""
        print(f"[PUSH STUB] Topic: {topic} | Title: {title}")
        return {"status": "sent", "provider": "stub"}


push_notification = PushNotificationService()
