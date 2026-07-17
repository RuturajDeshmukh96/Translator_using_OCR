"""
LinguaBridge — Document Pydantic Schemas
"""
from pydantic import BaseModel
from datetime import datetime
from typing import Optional, List


from app.schemas.common import LanguageEnum


class UploadResponse(BaseModel):
    """Response after successful file upload."""
    document_id: str
    filename: str
    file_type: str
    page_count: int
    source_language: LanguageEnum
    upload_path: str


class ProcessRequest(BaseModel):
    """Request to process (OCR + translate) a document."""
    document_id: str
    source_language: LanguageEnum
    model_preference: str = "fast"  # 'fast' | 'quality'
    page_number: Optional[int] = 1  # Default to first page
    user_id: Optional[str] = None
    device_id: Optional[str] = None


class PageResult(BaseModel):
    """Result for a single page of a document."""
    page_number: int
    original_text: Optional[str] = None
    translated_text: Optional[str] = None
    ocr_confidence: Optional[float] = None
    error: Optional[str] = None


class ProcessResponse(BaseModel):
    """Response after full document processing."""
    document_id: str
    pages: List[PageResult]
    total_pages: int
    total_processing_time_ms: int
    status: str  # 'done' | 'partial' | 'failed'
