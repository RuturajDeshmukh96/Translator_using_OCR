"""
LinguaBridge — OCR Extraction API
"""
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from pathlib import Path

from app.dependencies import get_db
from app.schemas.ocr import OCRRequest, OCRResponse
from app.services.storage_service import StorageService
from app.services.preprocessing_service import PreprocessingService
from app.services.ocr_service import OCRService
from app.services.text_cleaning_service import TextCleaningService
from app.services.pdf_service import PDFService
from app.core.exceptions import DocumentNotFoundException

router = APIRouter(prefix="/ocr", tags=["OCR"])
storage_service = StorageService()
preprocessing_service = PreprocessingService()
ocr_service = OCRService()
cleaning_service = TextCleaningService()
pdf_service = PDFService()


@router.post("/extract", response_model=OCRResponse)
async def extract_ocr(request: OCRRequest, db: Session = Depends(get_db)):
    """Extract text from an uploaded document using OCR."""
    document = storage_service.get_document(db, request.document_id)
    if not document:
        raise DocumentNotFoundException(request.document_id)

    if request.page_number < 1 or request.page_number > document.page_count:
        raise HTTPException(
            status_code=400,
            detail=f"Invalid page_number: {request.page_number} (max {document.page_count})",
        )

    file_path = Path(document.file_path)
    if not file_path.exists():
        raise HTTPException(status_code=404, detail="File missing on server disk")

    if document.file_type == "pdf":
        img_bytes = pdf_service.extract_page_as_image(
            str(file_path), page_number=request.page_number - 1
        )
    else:
        img_bytes = file_path.read_bytes()

    processed_img = preprocessing_service.preprocess_for_ocr(img_bytes)

    lang_str = request.source_language.value

    ocr_result = ocr_service.extract_text(processed_img, lang_str)

    cleaned = cleaning_service.clean(ocr_result["raw_text"], lang_str)

    return {
        "document_id": request.document_id,
        "page_number": request.page_number,
        "raw_text": ocr_result["raw_text"],
        "cleaned_text": cleaned,
        "ocr_confidence": ocr_result["confidence"],
        "language_detected": ocr_result["language"],
    }
