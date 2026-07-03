"""Database models package — import all models here for Alembic discovery."""

from app.models.user import User
from app.models.doctor_profile import DoctorProfile
from app.models.patient_profile import PatientProfile
from app.models.availability import DoctorAvailability
from app.models.appointment import Appointment
from app.models.payment import Payment
from app.models.review import Review
from app.models.prescription import Prescription
from app.models.wallet import Wallet, WalletTransaction
from app.models.notification import Notification

__all__ = [
    "User",
    "DoctorProfile",
    "PatientProfile",
    "DoctorAvailability",
    "Appointment",
    "Payment",
    "Review",
    "Prescription",
    "Wallet",
    "WalletTransaction",
    "Notification",
]
