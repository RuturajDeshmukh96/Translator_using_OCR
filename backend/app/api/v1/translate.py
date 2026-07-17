"""
LinguaBridge — Translation API
"""
from fastapi import APIRouter

from app.schemas.translation import TranslateRequest, TranslateResponse
from app.services.translation_service import TranslationService
from app.core.exceptions import ModelNotLoadedException

router = APIRouter(prefix="/translate", tags=["Translation"])
translation_service = TranslationService()


@router.post("/", response_model=TranslateResponse)
async def translate_text(request: TranslateRequest):
    """Translate raw text to English."""
    lang_str = request.source_language.value

    if not translation_service.is_model_loaded(lang_str):
        raise ModelNotLoadedException(f"NLLB-200 ({lang_str})")

    result = await translation_service.translate(
        text=request.text,
        source_language=lang_str,
    )

    return {
        "original_text": request.text,
        "translated_text": result["translated_text"],
        "source_language": lang_str,
        "target_language": "english",
        "model_used": result["model_used"],
        "processing_time_ms": result["processing_time_ms"],
    }
