"""
LinguaBridge — Export API
"""
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.dependencies import get_db
from app.schemas.history import ExportRequest, ExportResponse
from app.services.storage_service import StorageService
from app.services.export_service import ExportService

router = APIRouter(prefix="/export", tags=["Export"])
storage_service = StorageService()
export_service = ExportService()


@router.post("/", response_model=ExportResponse)
def export_result(request: ExportRequest, db: Session = Depends(get_db)):
    """Export a translation result to TXT or PDF."""
    history = storage_service.get_history_detail(db, request.history_id)
    if not history:
        raise HTTPException(status_code=404, detail="History entry not found")

    translations = storage_service.get_translations_for_document(
        db, history.document_id
    )

    if not translations:
        raise HTTPException(
            status_code=404, detail="No translations found to export"
        )

    pages = []
    for t in translations:
        pages.append(
            {
                "page_number": t.page_number,
                "original_text": t.cleaned_text,
                "translated_text": t.translated_text,
            }
        )

    if request.format.lower() == "pdf":
        return export_service.export_as_pdf(
            history_id=history.id,
            title=history.title or "Untitled",
            pages=pages,
        )
    elif request.format.lower() == "txt":
        return export_service.export_as_txt(
            history_id=history.id,
            title=history.title or "Untitled",
            pages=pages,
        )
    else:
        raise HTTPException(
            status_code=400, detail="Unsupported format. Must be 'txt' or 'pdf'."
        )
