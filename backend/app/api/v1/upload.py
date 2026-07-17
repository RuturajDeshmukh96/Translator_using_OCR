"""
LinguaBridge — File Upload API
"""
from fastapi import APIRouter, UploadFile, File, Form, Depends, HTTPException, Header
from sqlalchemy.orm import Session

from app.dependencies import get_db
from app.schemas.document import UploadResponse
from app.services.storage_service import StorageService
from app.services.pdf_service import PDFService
from app.utils.file_utils import is_allowed_file, get_file_type
from app.core.exceptions import UnsupportedFileTypeException

from app.schemas.common import LanguageEnum

router = APIRouter(prefix="/upload", tags=["Upload"])
storage_service = StorageService()
pdf_service = PDFService()


@router.post("/", response_model=UploadResponse)
async def upload_file(
    file: UploadFile = File(...),
    source_language: LanguageEnum = Form(...),
    x_user_id: str = Header(None, alias="X-User-Id"),
    x_device_id: str = Header(None, alias="X-Device-Id"),
    db: Session = Depends(get_db),
):
    """Upload a file (image or PDF) for processing."""
    if not is_allowed_file(file.filename):
        raise UnsupportedFileTypeException(file.filename)

    # Use .value to get the string representation
    lang_str = source_language.value

    file_bytes = await file.read()
    file_type = get_file_type(file.filename)

    page_count = 1
    if file_type == "pdf":
        # Save temp to get page count, then we'll save it for real
        import tempfile
        import os

        # Write temp file for PyMuPDF
        fd, temp_path = tempfile.mkstemp(suffix=".pdf")
        with os.fdopen(fd, "wb") as f:
            f.write(file_bytes)
        try:
            page_count = pdf_service.get_page_count(temp_path)
        finally:
            os.remove(temp_path)

    document = storage_service.save_uploaded_file(
        file_bytes=file_bytes,
        filename=file.filename,
        file_type=file_type,
        source_language=lang_str,
        db=db,
        page_count=page_count,
        user_id=x_user_id,
        device_id=x_device_id,
    )

    # Make path relative to static mount for download URL testing
    upload_path = f"/uploads/{document.id}/{document.filename}"

    return {
        "document_id": document.id,
        "filename": document.filename,
        "file_type": document.file_type,
        "page_count": document.page_count,
        "source_language": document.source_language,
        "upload_path": upload_path,
    }
