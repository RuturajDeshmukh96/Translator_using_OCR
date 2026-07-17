"""
LinguaBridge — File Utility Functions
"""
import os
from pathlib import Path

ALLOWED_IMAGE_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp", ".bmp", ".tiff", ".tif"}
ALLOWED_PDF_EXTENSIONS = {".pdf"}
ALLOWED_EXTENSIONS = ALLOWED_IMAGE_EXTENSIONS | ALLOWED_PDF_EXTENSIONS


def get_file_extension(filename: str) -> str:
    """Return lowercase file extension including the dot."""
    return Path(filename).suffix.lower()


def is_allowed_file(filename: str) -> bool:
    """Check if the file has an allowed extension."""
    return get_file_extension(filename) in ALLOWED_EXTENSIONS


def is_image_file(filename: str) -> bool:
    """Check if the file is an image."""
    return get_file_extension(filename) in ALLOWED_IMAGE_EXTENSIONS


def is_pdf_file(filename: str) -> bool:
    """Check if the file is a PDF."""
    return get_file_extension(filename) in ALLOWED_PDF_EXTENSIONS


def get_file_type(filename: str) -> str:
    """Determine file type: 'image' or 'pdf'."""
    if is_image_file(filename):
        return "image"
    elif is_pdf_file(filename):
        return "pdf"
    return "unknown"


def bytes_to_mb(size_bytes: int) -> float:
    """Convert bytes to megabytes."""
    return round(size_bytes / (1024 * 1024), 2)


def ensure_directory(path: str) -> Path:
    """Create directory if it doesn't exist."""
    p = Path(path)
    p.mkdir(parents=True, exist_ok=True)
    return p
