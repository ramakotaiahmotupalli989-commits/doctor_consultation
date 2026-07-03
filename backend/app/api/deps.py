"""Shared API dependencies — database sessions, auth, pagination."""

from __future__ import annotations

from typing import Optional

from fastapi import Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.security import get_current_user, require_role
from app.models.user import User


async def get_pagination(
    page: int = Query(default=1, ge=1, description="Page number"),
    per_page: int = Query(default=20, ge=1, le=100, description="Items per page"),
) -> dict:
    """Parse and return pagination parameters."""
    return {"page": page, "per_page": per_page, "offset": (page - 1) * per_page}


# Re-exports for convenient importing
__all__ = [
    "get_db",
    "get_current_user",
    "require_role",
    "get_pagination",
    "AsyncSession",
    "User",
    "Depends",
    "Query",
]
