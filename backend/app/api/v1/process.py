"""
LinguaBridge — Full Document Processing API
"""
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
import asyncio
import time
from pathlib import Path
from loguru import logger

from app.dependencies import get_db
from app.schemas.document import ProcessRequest, ProcessResponse
from app.services.preprocessing_service import PreprocessingService
from app.services.ocr_service import OCRService
from app.services.text_cleaning_service import TextCleaningService
from app.services.translation_service import TranslationService
from app.services.pdf_service import PDFService
from app.services.storage_service import StorageService
from app.core.exceptions import DocumentNotFoundException, ModelNotLoadedException

router = APIRouter(prefix="/process", tags=["Processing"])

preprocessor = PreprocessingService()
ocr_service = OCRService()
cleaner = TextCleaningService()
pdf_service = PDFService()
storage_service = StorageService()


@router.post("/", response_model=ProcessResponse)
async def process_document(request: ProcessRequest, db: Session = Depends(get_db)):
    """
    Full pipeline: load document → OCR specified page(s) → clean → translate → save results.
    """
    translation_service = TranslationService()

    lang_str = request.source_language.value

    if not translation_service.is_model_loaded(lang_str):
        raise ModelNotLoadedException(f"NLLB-200 ({lang_str})")

    document = storage_service.get_document(db, request.document_id)
    if not document:
        raise DocumentNotFoundException(request.document_id)

    start_total = time.time()
    pages_output = []
    file_path = Path(document.file_path)

    if not file_path.exists():
        raise HTTPException(status_code=404, detail="Document file missing on disk")

    logger.info(
        f"Starting processing for doc {request.document_id} "
        f"({document.file_type}, {lang_str}, page={request.page_number})"
    )

    try:
        pages_to_process = [] # list of (page_num, page_bytes)
        
        if document.file_type == "pdf":
            # If a specific page is requested, only extract and process that one
            if request.page_number:
                try:
                    page_bytes = pdf_service.extract_page_as_image(str(file_path), page_number=request.page_number - 1)
                    pages_to_process.append((request.page_number, page_bytes))
                except ValueError as e:
                    raise HTTPException(status_code=400, detail=str(e))
            else:
                # Process all (legacy behavior or if explicitly null)
                all_pages = pdf_service.extract_all_pages(str(file_path))
                pages_to_process = [(i + 1, p) for i, p in enumerate(all_pages)]
        else:
            pages_to_process = [(1, file_path.read_bytes())]

        total_to_process = len(pages_to_process)
        logger.info(f"Processing {total_to_process} pages...")

        loop = asyncio.get_running_loop()
        
        async def run_stage(func, *args):
            return await loop.run_in_executor(None, func, *args)

        async def process_one(page_num, page_bytes):
            try:
                logger.debug(f"Starting page {page_num}...")
                
                # Digital PDF check: Try extracting text directly before OCR
                selectable_text = ""
                if document.file_type == "pdf":
                    try:
                        selectable_text = pdf_service.get_selectable_text(str(file_path), page_num - 1)
                        if len(selectable_text) > 10:
                            logger.info(f"Using digital text extraction for page {page_num} ({len(selectable_text)} chars)")
                    except Exception as e:
                        logger.warning(f"Selectable text extraction failed for page {page_num}: {e}")

                if selectable_text and len(selectable_text) > 10:
                    cleaned = cleaner.clean(selectable_text, lang_str)
                    ocr_confidence = 1.0
                    raw_ocr_text = selectable_text
                else:
                    # Preprocessing
                    processed = await run_stage(preprocessor.preprocess_for_ocr, page_bytes)

                    # OCR
                    ocr_result = await run_stage(ocr_service.extract_text, processed, lang_str)
                    cleaned = cleaner.clean(ocr_result["raw_text"], lang_str)
                    ocr_confidence = ocr_result["confidence"]
                    raw_ocr_text = ocr_result["raw_text"]

                # Translation
                translation = await translation_service.translate(cleaned, lang_str)

                # Storage
                await run_stage(
                    storage_service.save_translation,
                    db,
                    request.document_id,
                    page_num,
                    raw_ocr_text,
                    cleaned,
                    translation["translated_text"],
                    ocr_confidence,
                    translation["model_used"],
                    translation["processing_time_ms"]
                )

                logger.info(f"Page {page_num} finished successfully")
                return {
                    "page_number": page_num,
                    "original_text": cleaned,
                    "translated_text": translation["translated_text"],
                    "ocr_confidence": ocr_confidence,
                }
            except Exception as e:
                logger.error(f"Error processing page {page_num}: {e}")
                return {
                    "page_number": page_num,
                    "error": str(e),
                }

        # For single page, process directly. For multiple, use gather with limit.
        if total_to_process == 1:
            pages_output = [await process_one(*pages_to_process[0])]
        else:
            sem = asyncio.Semaphore(2)
            async def limited_process(p_num, p_bytes):
                async with sem:
                    return await process_one(p_num, p_bytes)
            
            tasks = [limited_process(num, data) for num, data in pages_to_process]
            pages_output = await asyncio.gather(*tasks)

        # Sort pages by number
        pages_output.sort(key=lambda x: x["page_number"])

        # Save to history
        if not all("error" in p for p in pages_output):
            storage_service.save_history(
                db, 
                document_id=request.document_id,
                user_id=request.user_id,
                device_id=request.device_id
            )

    except Exception as e:
        logger.error(f"Critical error processing document: {e}")
        raise HTTPException(status_code=500, detail=str(e))

    total_ms = int((time.time() - start_total) * 1000)

    has_errors = any("error" in p for p in pages_output)
    all_errors = all("error" in p for p in pages_output)
    status = "failed" if all_errors else "partial" if has_errors else "done"

    logger.info(
        f"Processing finished. Status: {status}, Total time: {total_ms}ms"
    )

    return {
        "document_id": request.document_id,
        "pages": pages_output,
        "total_pages": len(pages_output),
        "total_processing_time_ms": total_ms,
        "status": status,
    }
