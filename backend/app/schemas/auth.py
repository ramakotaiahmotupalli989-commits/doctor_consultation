"""Authentication schemas — register, login, token responses."""

from __future__ import annotations

from pydantic import BaseModel, EmailStr, Field


class RegisterRequest(BaseModel):
    """Registration payload."""
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)
    full_name: str = Field(min_length=2, max_length=150)
    phone: str | None = Field(default=None, max_length=20)
    role: str = Field(pattern="^(patient|doctor)$")


class LoginRequest(BaseModel):
    """Login payload."""
    email: EmailStr
    password: str


class RefreshTokenRequest(BaseModel):
    """Refresh token payload."""
    refresh_token: str


class TokenResponse(BaseModel):
    """JWT token pair response."""
    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    expires_in: int


class AuthResponse(BaseModel):
    """Full auth response with user info."""
    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    expires_in: int
    user: "UserBrief"


class UserBrief(BaseModel):
    """Minimal user info returned after auth."""
    id: str
    email: str
    full_name: str
    role: str
    avatar_url: str | None = None
    is_verified: bool = False

    class Config:
        from_attributes = True


# Resolve forward reference
AuthResponse.model_rebuild()
