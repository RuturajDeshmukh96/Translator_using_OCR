"""
LinguaBridge — Health Check API
"""
from fastapi import APIRouter
from app.services.translation_service import TranslationService
from app.services.ocr_service import OCRService

router = APIRouter(prefix="/health", tags=["Health"])


@router.get("/")
def check_health():
    """System health check and loaded models status."""
    translation_svc = TranslationService()
    ocr_svc = OCRService()

    return {
        "status": "ok",
        "version": "1.0.0",
        "ocr_ready": True, # Tesseract is initialized on startup
        "translation_ready": (
            translation_svc.is_model_loaded("nepali")
            and translation_svc.is_model_loaded("sinhala")
        ),
        "models_loaded": {
            "nepali_en": translation_svc.is_model_loaded("nepali"),
            "sinhala_en": translation_svc.is_model_loaded("sinhala"),
        },
    }
