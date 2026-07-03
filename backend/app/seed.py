"""Seed script to populate database with default roles and accounts."""

import asyncio
from sqlalchemy import select
from app.core.database import async_session_factory, Base, engine
from app.core.security import hash_password
from app.models.user import User, UserRole
from app.models.doctor_profile import DoctorProfile
from app.models.patient_profile import PatientProfile
from app.models.wallet import Wallet

async def seed_data():
    print("Seeding database default accounts...")
    async with async_session_factory() as db:
        # 1. Check/Create Admin
        admin_email = "admin@medibook.com"
        result = await db.execute(select(User).where(User.email == admin_email))
        admin = result.scalar_one_or_none()
        if not admin:
            admin = User(
                email=admin_email,
                phone="9999999999",
                password_hash=hash_password("Admin@123"),
                full_name="System Admin",
                role=UserRole.ADMIN,
                is_verified=True,
            )
            db.add(admin)
            print(f"Created admin account: {admin_email}")

        # 2. Check/Create Doctor
        doctor_email = "doctor@medibook.com"
        result = await db.execute(select(User).where(User.email == doctor_email))
        doctor = result.scalar_one_or_none()
        if not doctor:
            doctor = User(
                email=doctor_email,
                phone="8888888888",
                password_hash=hash_password("Doctor@123"),
                full_name="Dr. John Smith",
                role=UserRole.DOCTOR,
                is_verified=True,
            )
            db.add(doctor)
            await db.flush()

            # Profile
            profile = DoctorProfile(
                user_id=doctor.id,
                specialty="Cardiology",
                qualification="MBBS, MD (Cardiology)",
                experience_years=10,
                consultation_fee=800.0,
                bio="Senior cardiologist specializing in interventional cardiology and preventive heart care.",
                clinic_address="Heart & Vascular Clinic, Suite 101, New Delhi",
                city="Delhi",
                license_number="DL-887766",
                is_credential_verified=True,
            )
            db.add(profile)

            # Wallet
            wallet = Wallet(doctor_id=doctor.id, balance=1500.0)
            db.add(wallet)
            print(f"Created doctor account: {doctor_email}")

        # 3. Check/Create Patient
        patient_email = "patient@medibook.com"
        result = await db.execute(select(User).where(User.email == patient_email))
        patient = result.scalar_one_or_none()
        if not patient:
            patient = User(
                email=patient_email,
                phone="7777777777",
                password_hash=hash_password("Patient@123"),
                full_name="Jane Doe",
                role=UserRole.PATIENT,
                is_verified=True,
            )
            db.add(patient)
            await db.flush()

            # Profile
            profile = PatientProfile(
                user_id=patient.id,
                blood_group="O+",
                allergies="Penicillin",
                medical_conditions="Mild Asthma",
            )
            db.add(profile)
            print(f"Created patient account: {patient_email}")

        await db.commit()
    print("Database seeding completed successfully!")

if __name__ == "__main__":
    asyncio.run(seed_data())
