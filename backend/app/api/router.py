"""
LinguaBridge — Main API Router
"""
from fastapi import APIRouter

from app.api.v1 import (
    health,
    upload,
    ocr,
    translate,
    process,
    history,
    export,
)

api_router = APIRouter()

api_router.include_router(health.router)
api_router.include_router(upload.router)
api_router.include_router(ocr.router)
api_router.include_router(translate.router)
api_router.include_router(process.router)
api_router.include_router(history.router)
api_router.include_router(export.router)
