"""Authentication endpoints — register, login, refresh, me."""

from __future__ import annotations

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.database import get_db
from app.core.security import (
    create_access_token,
    create_refresh_token,
    decode_token,
    get_current_user,
    hash_password,
    verify_password,
)
from app.models.user import User, UserRole
from app.models.doctor_profile import DoctorProfile
from app.models.patient_profile import PatientProfile
from app.models.wallet import Wallet
from app.schemas.auth import (
    AuthResponse,
    LoginRequest,
    RefreshTokenRequest,
    RegisterRequest,
    TokenResponse,
    UserBrief,
)
from app.schemas.common import APIResponse

router = APIRouter()


@router.post("/register", response_model=APIResponse[AuthResponse], status_code=201)
async def register(payload: RegisterRequest, db: AsyncSession = Depends(get_db)):
    """Register a new patient or doctor."""
    # Check if email already exists
    existing = await db.execute(
        select(User).where(User.email == payload.email)
    )
    if existing.scalar_one_or_none():
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Email already registered",
        )

    # Check phone uniqueness if provided
    if payload.phone:
        existing_phone = await db.execute(
            select(User).where(User.phone == payload.phone)
        )
        if existing_phone.scalar_one_or_none():
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="Phone number already registered",
            )

    # Create user
    user = User(
        email=payload.email,
        password_hash=hash_password(payload.password),
        full_name=payload.full_name,
        phone=payload.phone,
        role=UserRole(payload.role),
    )
    db.add(user)
    await db.flush()

    # Create role-specific profile
    if user.role == UserRole.PATIENT:
        profile = PatientProfile(user_id=user.id)
        db.add(profile)
    elif user.role == UserRole.DOCTOR:
        profile = DoctorProfile(
            user_id=user.id,
            specialty="General",
            qualification="MBBS",
            experience_years=0,
            consultation_fee=0.0,
        )
        db.add(profile)
        # Create wallet for doctor
        wallet = Wallet(doctor_id=user.id)
        db.add(wallet)

    await db.flush()

    # Generate tokens
    token_data = {"sub": user.id, "role": user.role.value}
    access_token = create_access_token(token_data)
    refresh_token = create_refresh_token(token_data)

    return APIResponse(
        message="Registration successful",
        data=AuthResponse(
            access_token=access_token,
            refresh_token=refresh_token,
            expires_in=settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60,
            user=UserBrief(
                id=user.id,
                email=user.email,
                full_name=user.full_name,
                role=user.role.value,
                avatar_url=user.avatar_url,
                is_verified=user.is_verified,
            ),
        ),
    )


@router.post("/login", response_model=APIResponse[AuthResponse])
async def login(payload: LoginRequest, db: AsyncSession = Depends(get_db)):
    """Login with email and password."""
    result = await db.execute(
        select(User).where(User.email == payload.email)
    )
    user = result.scalar_one_or_none()

    if user is None or not verify_password(payload.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password",
        )

    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Account is deactivated",
        )

    if user.is_blocked:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Account is blocked. Please contact support.",
        )

    # Generate tokens
    token_data = {"sub": user.id, "role": user.role.value}
    access_token = create_access_token(token_data)
    refresh_token = create_refresh_token(token_data)

    return APIResponse(
        message="Login successful",
        data=AuthResponse(
            access_token=access_token,
            refresh_token=refresh_token,
            expires_in=settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60,
            user=UserBrief(
                id=user.id,
                email=user.email,
                full_name=user.full_name,
                role=user.role.value,
                avatar_url=user.avatar_url,
                is_verified=user.is_verified,
            ),
        ),
    )


@router.post("/refresh", response_model=APIResponse[TokenResponse])
async def refresh_token(
    payload: RefreshTokenRequest, db: AsyncSession = Depends(get_db)
):
    """Refresh the access token."""
    token_payload = decode_token(payload.refresh_token)

    if token_payload.get("type") != "refresh":
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid token type — expected refresh token",
        )

    user_id = token_payload.get("sub")
    result = await db.execute(select(User).where(User.id == user_id))
    user = result.scalar_one_or_none()

    if user is None or not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="User not found or deactivated",
        )

    token_data = {"sub": user.id, "role": user.role.value}
    new_access = create_access_token(token_data)
    new_refresh = create_refresh_token(token_data)

    return APIResponse(
        message="Token refreshed",
        data=TokenResponse(
            access_token=new_access,
            refresh_token=new_refresh,
            expires_in=settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60,
        ),
    )


@router.get("/me", response_model=APIResponse[UserBrief])
async def get_me(current_user: User = Depends(get_current_user)):
    """Get the current authenticated user."""
    return APIResponse(
        data=UserBrief(
            id=current_user.id,
            email=current_user.email,
            full_name=current_user.full_name,
            role=current_user.role.value,
            avatar_url=current_user.avatar_url,
            is_verified=current_user.is_verified,
        )
    )
