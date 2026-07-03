"""Notification service — orchestrates push, SMS, email, in-app notifications."""

from __future__ import annotations

from typing import Optional

from sqlalchemy.ext.asyncio import AsyncSession

from app.models.notification import Notification, NotificationChannel


class NotificationService:
    """Handles sending notifications across channels."""

    def __init__(self, db: AsyncSession):
        self.db = db

    async def send(
        self,
        user_id: str,
        title: str,
        body: str,
        channel: NotificationChannel = NotificationChannel.IN_APP,
        reference_type: Optional[str] = None,
        reference_id: Optional[str] = None,
    ) -> Notification:
        """Send a notification and log it."""
        notification = Notification(
            user_id=user_id,
            title=title,
            body=body,
            channel=channel,
            reference_type=reference_type,
            reference_id=reference_id,
        )
        self.db.add(notification)

        # TODO: Phase 2 — dispatch to external providers
        # if channel == NotificationChannel.PUSH:
        #     await push_notification.send(...)
        # elif channel == NotificationChannel.SMS:
        #     await sms_provider.send(...)
        # elif channel == NotificationChannel.EMAIL:
        #     await email_provider.send(...)

        return notification

    async def notify_appointment_booked(
        self, doctor_id: str, patient_name: str, appointment_date: str
    ):
        """Notify doctor about a new booking."""
        await self.send(
            user_id=doctor_id,
            title="New Appointment Request",
            body=f"{patient_name} has booked an appointment on {appointment_date}",
            channel=NotificationChannel.IN_APP,
            reference_type="appointment",
        )

    async def notify_appointment_confirmed(
        self, patient_id: str, doctor_name: str, appointment_date: str
    ):
        """Notify patient that appointment is confirmed."""
        await self.send(
            user_id=patient_id,
            title="Appointment Confirmed",
            body=f"Your appointment with Dr. {doctor_name} on {appointment_date} is confirmed",
            channel=NotificationChannel.IN_APP,
            reference_type="appointment",
        )
