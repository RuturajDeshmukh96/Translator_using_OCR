"""
LinguaBridge — OCR Pydantic Schemas
"""
from pydantic import BaseModel
from typing import Optional
from app.schemas.common import LanguageEnum


class OCRRequest(BaseModel):
    """Request for OCR-only extraction."""
    document_id: str
    page_number: int = 1
    source_language: LanguageEnum  # dropdown in swagger


class OCRResponse(BaseModel):
    """Response from OCR extraction."""
    document_id: str
    page_number: int
    raw_text: str
    cleaned_text: str
    ocr_confidence: float
    language_detected: str
