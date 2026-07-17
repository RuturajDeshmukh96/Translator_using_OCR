"""
LinguaBridge — Common Pydantic Schemas
"""
from pydantic import BaseModel
from datetime import datetime
from typing import Optional
from enum import Enum


class LanguageEnum(str, Enum):
    nepali = "nepali"
    sinhala = "sinhala"
    srilanka = "srilanka"


class SuccessResponse(BaseModel):
    """Generic success response."""
    success: bool = True
    message: str = "Operation completed successfully"


class ErrorResponse(BaseModel):
    """Generic error response."""
    error: str
    message: str
    detail: Optional[str] = None


class PaginationParams(BaseModel):
    """Common pagination parameters."""
    page: int = 1
    limit: int = 20


class PaginatedResponse(BaseModel):
    """Base for paginated list responses."""
    total: int
    page: int
    limit: int
