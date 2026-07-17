"""
LinguaBridge — Translation Pydantic Schemas
"""
from pydantic import BaseModel
from typing import Optional
from app.schemas.common import LanguageEnum


class TranslateRequest(BaseModel):
    """Request for text-only translation."""
    text: str
    source_language: LanguageEnum  # dropdown in swagger
    model_preference: str = "fast"  # 'fast' | 'quality'


class TranslateResponse(BaseModel):
    """Response from text translation."""
    original_text: str
    translated_text: str
    source_language: str
    target_language: str = "english"
    model_used: str
    processing_time_ms: int
