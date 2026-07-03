"""Aggregated API v1 router — mounts all sub-routers."""

from fastapi import APIRouter

from app.api.v1.auth import router as auth_router
from app.api.v1.doctors import router as doctors_router
from app.api.v1.patients import router as patients_router
from app.api.v1.appointments import router as appointments_router
from app.api.v1.reviews import router as reviews_router
from app.api.v1.admin import router as admin_router

api_router = APIRouter(prefix="/api/v1")

api_router.include_router(auth_router, prefix="/auth", tags=["Authentication"])
api_router.include_router(doctors_router, prefix="/doctors", tags=["Doctors"])
api_router.include_router(patients_router, prefix="/patients", tags=["Patients"])
api_router.include_router(
    appointments_router, prefix="/appointments", tags=["Appointments"]
)
api_router.include_router(reviews_router, prefix="/reviews", tags=["Reviews"])
api_router.include_router(admin_router, prefix="/admin", tags=["Admin"])
