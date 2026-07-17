"""
LinguaBridge — History API
"""
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from typing import Optional

from app.dependencies import get_db
from app.schemas.history import (
    HistorySaveRequest,
    HistorySaveResponse,
    HistoryListResponse,
    HistoryDetailResponse,
    HistoryDeleteResponse,
)
from app.services.storage_service import StorageService

router = APIRouter(prefix="/history", tags=["History"])
storage_service = StorageService()


@router.post("/save", response_model=HistorySaveResponse)
def save_history(request: HistorySaveRequest, db: Session = Depends(get_db)):
    """Save a processed document to history explicitly."""
    try:
        history = storage_service.save_history(
            db,
            document_id=request.document_id,
            title=request.title,
            user_id=request.user_id,
            device_id=request.device_id,
        )
        return {
            "history_id": history.id,
            "saved_at": history.created_at,
        }
    except ValueError as e:
        raise HTTPException(status_code=404, detail=str(e))


@router.get("/", response_model=HistoryListResponse)
def get_history_list(
    page: int = Query(1, ge=1),
    limit: int = Query(20, ge=1, le=100),
    language: Optional[str] = None,
    starred: Optional[bool] = None,
    user_id: Optional[str] = Query(None, alias="X-User-Id"),
    device_id: Optional[str] = Query(None, alias="X-Device-Id"),
    db: Session = Depends(get_db),
):
    """Get paginated history list."""
    items, total = storage_service.get_history_list(
        db, 
        page=page, 
        limit=limit, 
        language=language, 
        starred=starred,
        user_id=user_id,
        device_id=device_id
    )

    history_items = []
    for item in items:
        history_items.append(
            {
                "history_id": item.id,
                "title": item.title,
                "preview_text": item.preview_text,
                "source_language": item.source_language,
                "file_type": item.document.file_type if item.document else None,
                "page_count": item.page_count,
                "is_starred": item.is_starred,
                "user_id": item.user_id,
                "device_id": item.device_id,
                "created_at": item.created_at,
            }
        )

    return {
        "items": history_items,
        "total": total,
        "page": page,
        "limit": limit,
    }


@router.get("/{history_id}", response_model=HistoryDetailResponse)
def get_history_detail(history_id: str, db: Session = Depends(get_db)):
    """Get full details and translations for a history entry."""
    history = storage_service.get_history_detail(db, history_id)
    if not history:
        raise HTTPException(status_code=404, detail="History entry not found")

    translations = storage_service.get_translations_for_document(
        db, history.document_id
    )

    pages = []
    for t in translations:
        pages.append(
            {
                "page_number": t.page_number,
                "original_text": t.cleaned_text,
                "translated_text": t.translated_text,
                "ocr_confidence": t.ocr_confidence,
            }
        )

    return {
        "history_id": history.id,
        "document_id": history.document_id,
        "title": history.title,
        "source_language": history.source_language,
        "pages": pages,
        "user_id": history.user_id,
        "device_id": history.device_id,
        "created_at": history.created_at,
    }


@router.delete("/{history_id}", response_model=HistoryDeleteResponse)
def delete_history(history_id: str, db: Session = Depends(get_db)):
    """Delete a history entry. Document and translations are cascaded."""
    success = storage_service.delete_history(db, history_id)
    if not success:
        raise HTTPException(status_code=404, detail="History entry not found")

    return {
        "deleted": True,
        "history_id": history_id,
    }


@router.patch("/{history_id}/star")
def toggle_star(history_id: str, db: Session = Depends(get_db)):
    """Toggle the starred status of a history entry."""
    history = storage_service.toggle_star(db, history_id)
    if not history:
        raise HTTPException(status_code=404, detail="History entry not found")

    return {
        "history_id": history.id,
        "is_starred": history.is_starred,
    }
