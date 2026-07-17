"""
LinguaBridge — History Pydantic Schemas
"""
from pydantic import BaseModel
from datetime import datetime
from typing import Optional, List


class HistorySaveRequest(BaseModel):
    """Request to save a processed document to history explicitly."""
    document_id: str
    title: Optional[str] = None
    user_id: Optional[str] = None
    device_id: Optional[str] = None


class HistorySaveResponse(BaseModel):
    """Response after saving to history."""
    history_id: str
    saved_at: datetime


class HistoryListItem(BaseModel):
    """Single item in the history list."""
    history_id: str
    title: Optional[str] = None
    preview_text: Optional[str] = None
    source_language: str
    file_type: Optional[str] = None
    page_count: int = 1
    is_starred: bool = False
    user_id: Optional[str] = None
    device_id: Optional[str] = None
    created_at: datetime


class HistoryListResponse(BaseModel):
    """Paginated history list."""
    items: List[HistoryListItem]
    total: int
    page: int
    limit: int


class HistoryDetailPage(BaseModel):
    """Per-page detail in history."""
    page_number: int
    original_text: Optional[str] = None
    translated_text: Optional[str] = None
    ocr_confidence: Optional[float] = None


class HistoryDetailResponse(BaseModel):
    """Full detail for a history entry."""
    history_id: str
    document_id: str
    title: Optional[str] = None
    source_language: str
    pages: List[HistoryDetailPage]
    user_id: Optional[str] = None
    device_id: Optional[str] = None
    created_at: datetime


class HistoryDeleteResponse(BaseModel):
    """Response after deleting a history entry."""
    deleted: bool = True
    history_id: str


class ExportRequest(BaseModel):
    """Request to export a result."""
    history_id: str
    format: str = "txt"  # 'txt' | 'pdf'


class ExportResponse(BaseModel):
    """Response with export download URL."""
    download_url: str
    format: str
    file_size_bytes: int
