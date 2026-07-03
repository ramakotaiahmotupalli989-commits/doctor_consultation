"""Common schemas — pagination, standard API responses."""

from __future__ import annotations

from typing import Any, Generic, List, Optional, TypeVar

from pydantic import BaseModel

T = TypeVar("T")


class APIResponse(BaseModel, Generic[T]):
    """Standard API response wrapper."""
    success: bool = True
    message: str = "OK"
    data: Optional[T] = None


class PaginationMeta(BaseModel):
    """Pagination metadata."""
    page: int
    per_page: int
    total: int
    total_pages: int


class PaginatedResponse(BaseModel, Generic[T]):
    """Paginated API response."""
    success: bool = True
    message: str = "OK"
    data: List[T] = []
    pagination: PaginationMeta


class ErrorResponse(BaseModel):
    """Error response schema."""
    success: bool = False
    message: str
    detail: Optional[Any] = None
