"""
LinguaBridge Backend — FastAPI Application Entry Point
"""
import os
from contextlib import asynccontextmanager
from pathlib import Path

import os

# Disable HuggingFace progress bars to prevent Uvicorn [Errno 22] crash on Windows
os.environ["HF_HUB_DISABLE_PROGRESS_BARS"] = "1"
os.environ["TRANSFORMERS_NO_ADVISORY_WARNINGS"] = "1"
import transformers
transformers.utils.logging.disable_progress_bar()

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles

from app.api.router import api_router
from app.core.logging import setup_logging
from app.core.middleware import TimingMiddleware, RequestLoggingMiddleware
from app.config import settings
from app.db.session import create_all_tables
from app.services.translation_service import TranslationService
from app.services.ocr_service import OCRService

setup_logging()


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Startup and shutdown lifecycle."""
    from loguru import logger

    logger.info("🚀 LinguaBridge backend starting...")

    # Ensure required directories exist
    for dir_name in [settings.UPLOAD_DIR, settings.EXPORT_DIR, settings.MODELS_DIR]:
        Path(dir_name).mkdir(parents=True, exist_ok=True)

    # Create database tables
    await create_all_tables()

    # Pre-warm translation models (Load sequentially to prevent PyTorch deadlocks)
    translation_service = TranslationService()
    logger.info("⏳ Machine Learning models are loading. Server startup will block until ~2.5GB NLLB models are ready...")
    await translation_service.preload_models()

    # Pre-warm OCR
    ocr_service = OCRService()
    ocr_service.initialize()

    logger.info("✅ Server online. You can connect, but translations will fail until the background model download completes.")
    yield
    logger.info("🛑 Backend shutting down.")


app = FastAPI(
    title="LinguaBridge API",
    version="1.0.0",
    description="Offline AI/ML Translation — Nepali & Sinhala to English",
    lifespan=lifespan,
)

from fastapi import Request
from fastapi.responses import JSONResponse
from app.core.exceptions import LinguaBridgeException

@app.exception_handler(LinguaBridgeException)
async def lingua_bridge_exception_handler(request: Request, exc: LinguaBridgeException):
    return JSONResponse(
        status_code=exc.status_code,
        content={"detail": exc.message},
    )


# CORS — allow internal network access
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Restrict to LAN IPs in production config
    allow_credentials=False, # Must be False when using wildcard '*' on Web Browsers
    allow_methods=["*"],
    allow_headers=["*"],
)
app.add_middleware(TimingMiddleware)
app.add_middleware(RequestLoggingMiddleware)

# Mount static files for exports and uploads preview
os.makedirs(settings.UPLOAD_DIR, exist_ok=True)
os.makedirs(settings.EXPORT_DIR, exist_ok=True)
app.mount("/uploads", StaticFiles(directory=settings.UPLOAD_DIR), name="uploads")
app.mount("/exports", StaticFiles(directory=settings.EXPORT_DIR), name="exports")

# Register all routes
app.include_router(api_router, prefix="/api/v1")
