"""Appointment endpoints — book, accept, reject, reschedule, cancel, complete."""

from __future__ import annotations

from typing import List

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import and_, func, or_, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.security import get_current_user
from app.models.appointment import Appointment, AppointmentStatus, AppointmentType
from app.models.availability import DoctorAvailability
from app.models.doctor_profile import DoctorProfile
from app.models.user import User, UserRole
from app.schemas.appointment import (
    AppointmentCancel,
    AppointmentCreate,
    AppointmentListParams,
    AppointmentOut,
    AppointmentReject,
    AppointmentReschedule,
)
from app.schemas.common import APIResponse, PaginatedResponse, PaginationMeta

router = APIRouter()


def _appointment_to_out(appt: Appointment) -> AppointmentOut:
    """Convert appointment ORM to output schema."""
    doctor_specialty = None
    consultation_fee = None
    if appt.doctor and appt.doctor.doctor_profile:
        doctor_specialty = appt.doctor.doctor_profile.specialty
        consultation_fee = appt.doctor.doctor_profile.consultation_fee

    return AppointmentOut(
        id=appt.id,
        patient_id=appt.patient_id,
        doctor_id=appt.doctor_id,
        patient_name=appt.patient.full_name if appt.patient else None,
        doctor_name=appt.doctor.full_name if appt.doctor else None,
        date=appt.date,
        start_time=appt.start_time,
        end_time=appt.end_time,
        appointment_type=appt.appointment_type.value,
        status=appt.status.value,
        reason=appt.reason,
        notes=appt.notes,
        cancellation_reason=appt.cancellation_reason,
        created_at=appt.created_at,
        doctor_specialty=doctor_specialty,
        doctor_avatar=appt.doctor.avatar_url if appt.doctor else None,
        patient_avatar=appt.patient.avatar_url if appt.patient else None,
        consultation_fee=consultation_fee,
    )


@router.post("", response_model=APIResponse[AppointmentOut], status_code=201)
async def book_appointment(
    payload: AppointmentCreate,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Book an appointment (patient only)."""
    if current_user.role != UserRole.PATIENT:
        raise HTTPException(status_code=403, detail="Only patients can book appointments")

    # Verify doctor exists
    doc_result = await db.execute(
        select(User).where(User.id == payload.doctor_id, User.role == UserRole.DOCTOR)
    )
    doctor = doc_result.scalar_one_or_none()
    if doctor is None:
        raise HTTPException(status_code=404, detail="Doctor not found")

    # Verify and lock availability slot
    slot_result = await db.execute(
        select(DoctorAvailability).where(
            DoctorAvailability.id == payload.availability_id,
            DoctorAvailability.is_booked == False,
        )
    )
    slot = slot_result.scalar_one_or_none()
    if slot is None:
        raise HTTPException(status_code=400, detail="Slot is not available or already booked")

    # Mark slot as booked
    slot.is_booked = True

    # Create appointment
    appointment = Appointment(
        patient_id=current_user.id,
        doctor_id=payload.doctor_id,
        availability_id=payload.availability_id,
        date=payload.date,
        start_time=payload.start_time,
        end_time=payload.end_time,
        appointment_type=AppointmentType(payload.appointment_type),
        status=AppointmentStatus.PENDING,
        reason=payload.reason,
    )
    db.add(appointment)
    await db.flush()

    # Re-fetch with relationships
    result = await db.execute(
        select(Appointment).where(Appointment.id == appointment.id)
    )
    appt = result.scalar_one()

    return APIResponse(
        message="Appointment booked successfully",
        data=_appointment_to_out(appt),
    )


@router.get("", response_model=PaginatedResponse[AppointmentOut])
async def list_appointments(
    status_filter: str | None = Query(default=None, alias="status"),
    page: int = Query(default=1, ge=1),
    per_page: int = Query(default=20, ge=1, le=100),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """List appointments for the current user (patient or doctor)."""
    if current_user.role == UserRole.PATIENT:
        stmt = select(Appointment).where(Appointment.patient_id == current_user.id)
    elif current_user.role == UserRole.DOCTOR:
        stmt = select(Appointment).where(Appointment.doctor_id == current_user.id)
    else:
        # Admin — see all
        stmt = select(Appointment)

    if status_filter:
        try:
            status_enum = AppointmentStatus(status_filter)
            stmt = stmt.where(Appointment.status == status_enum)
        except ValueError:
            pass

    # Count
    count_stmt = select(func.count()).select_from(stmt.subquery())
    total = (await db.execute(count_stmt)).scalar() or 0

    # Paginate
    offset = (page - 1) * per_page
    stmt = stmt.order_by(Appointment.date.desc(), Appointment.start_time.desc())
    stmt = stmt.offset(offset).limit(per_page)
    results = (await db.execute(stmt)).scalars().all()

    total_pages = (total + per_page - 1) // per_page
    return PaginatedResponse(
        data=[_appointment_to_out(a) for a in results],
        pagination=PaginationMeta(
            page=page, per_page=per_page, total=total, total_pages=total_pages
        ),
    )


@router.get("/{appointment_id}", response_model=APIResponse[AppointmentOut])
async def get_appointment(
    appointment_id: str,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Get appointment detail."""
    result = await db.execute(
        select(Appointment).where(Appointment.id == appointment_id)
    )
    appt = result.scalar_one_or_none()
    if appt is None:
        raise HTTPException(status_code=404, detail="Appointment not found")

    # Verify access
    if current_user.role != UserRole.ADMIN and \
       appt.patient_id != current_user.id and \
       appt.doctor_id != current_user.id:
        raise HTTPException(status_code=403, detail="Access denied")

    return APIResponse(data=_appointment_to_out(appt))


@router.put("/{appointment_id}/accept", response_model=APIResponse[AppointmentOut])
async def accept_appointment(
    appointment_id: str,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Accept a pending appointment (doctor only)."""
    if current_user.role != UserRole.DOCTOR:
        raise HTTPException(status_code=403, detail="Only doctors can accept appointments")

    result = await db.execute(
        select(Appointment).where(
            Appointment.id == appointment_id,
            Appointment.doctor_id == current_user.id,
        )
    )
    appt = result.scalar_one_or_none()
    if appt is None:
        raise HTTPException(status_code=404, detail="Appointment not found")

    if appt.status != AppointmentStatus.PENDING:
        raise HTTPException(status_code=400, detail="Only pending appointments can be accepted")

    appt.status = AppointmentStatus.CONFIRMED
    await db.flush()

    return APIResponse(message="Appointment accepted", data=_appointment_to_out(appt))


@router.put("/{appointment_id}/reject", response_model=APIResponse[AppointmentOut])
async def reject_appointment(
    appointment_id: str,
    payload: AppointmentReject,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Reject a pending appointment (doctor only)."""
    if current_user.role != UserRole.DOCTOR:
        raise HTTPException(status_code=403, detail="Only doctors can reject appointments")

    result = await db.execute(
        select(Appointment).where(
            Appointment.id == appointment_id,
            Appointment.doctor_id == current_user.id,
        )
    )
    appt = result.scalar_one_or_none()
    if appt is None:
        raise HTTPException(status_code=404, detail="Appointment not found")

    if appt.status != AppointmentStatus.PENDING:
        raise HTTPException(status_code=400, detail="Only pending appointments can be rejected")

    appt.status = AppointmentStatus.REJECTED
    appt.cancellation_reason = payload.rejection_reason

    # Free up the slot
    if appt.availability_id:
        slot_result = await db.execute(
            select(DoctorAvailability).where(DoctorAvailability.id == appt.availability_id)
        )
        slot = slot_result.scalar_one_or_none()
        if slot:
            slot.is_booked = False

    await db.flush()
    return APIResponse(message="Appointment rejected", data=_appointment_to_out(appt))


@router.put("/{appointment_id}/cancel", response_model=APIResponse[AppointmentOut])
async def cancel_appointment(
    appointment_id: str,
    payload: AppointmentCancel,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Cancel an appointment (patient only, before confirmed)."""
    result = await db.execute(
        select(Appointment).where(
            Appointment.id == appointment_id,
            Appointment.patient_id == current_user.id,
        )
    )
    appt = result.scalar_one_or_none()
    if appt is None:
        raise HTTPException(status_code=404, detail="Appointment not found")

    if appt.status in (AppointmentStatus.COMPLETED, AppointmentStatus.CANCELLED):
        raise HTTPException(status_code=400, detail="Cannot cancel this appointment")

    appt.status = AppointmentStatus.CANCELLED
    appt.cancellation_reason = payload.cancellation_reason

    # Free up the slot
    if appt.availability_id:
        slot_result = await db.execute(
            select(DoctorAvailability).where(DoctorAvailability.id == appt.availability_id)
        )
        slot = slot_result.scalar_one_or_none()
        if slot:
            slot.is_booked = False

    await db.flush()
    return APIResponse(message="Appointment cancelled", data=_appointment_to_out(appt))


@router.put("/{appointment_id}/reschedule", response_model=APIResponse[AppointmentOut])
async def reschedule_appointment(
    appointment_id: str,
    payload: AppointmentReschedule,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Reschedule an appointment to a new slot (patient)."""
    result = await db.execute(
        select(Appointment).where(
            Appointment.id == appointment_id,
            Appointment.patient_id == current_user.id,
        )
    )
    appt = result.scalar_one_or_none()
    if appt is None:
        raise HTTPException(status_code=404, detail="Appointment not found")

    if appt.status not in (AppointmentStatus.PENDING, AppointmentStatus.CONFIRMED):
        raise HTTPException(status_code=400, detail="Cannot reschedule this appointment")

    # Free old slot
    if appt.availability_id:
        old_slot = await db.execute(
            select(DoctorAvailability).where(DoctorAvailability.id == appt.availability_id)
        )
        old = old_slot.scalar_one_or_none()
        if old:
            old.is_booked = False

    # Book new slot
    new_slot = await db.execute(
        select(DoctorAvailability).where(
            DoctorAvailability.id == payload.new_availability_id,
            DoctorAvailability.is_booked == False,
        )
    )
    slot = new_slot.scalar_one_or_none()
    if slot is None:
        raise HTTPException(status_code=400, detail="New slot is not available")

    slot.is_booked = True
    appt.availability_id = payload.new_availability_id
    appt.date = payload.new_date
    appt.start_time = payload.new_start_time
    appt.end_time = payload.new_end_time
    appt.status = AppointmentStatus.PENDING  # Needs re-confirmation

    await db.flush()
    return APIResponse(message="Appointment rescheduled", data=_appointment_to_out(appt))


@router.put("/{appointment_id}/complete", response_model=APIResponse[AppointmentOut])
async def complete_appointment(
    appointment_id: str,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """Mark an appointment as completed (doctor only)."""
    if current_user.role != UserRole.DOCTOR:
        raise HTTPException(status_code=403, detail="Only doctors can complete appointments")

    result = await db.execute(
        select(Appointment).where(
            Appointment.id == appointment_id,
            Appointment.doctor_id == current_user.id,
        )
    )
    appt = result.scalar_one_or_none()
    if appt is None:
        raise HTTPException(status_code=404, detail="Appointment not found")

    if appt.status != AppointmentStatus.CONFIRMED:
        raise HTTPException(status_code=400, detail="Only confirmed appointments can be completed")

    appt.status = AppointmentStatus.COMPLETED
    await db.flush()

    return APIResponse(message="Appointment completed", data=_appointment_to_out(appt))
