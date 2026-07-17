"""
LinguaBridge Backend — Configuration via pydantic-settings.
"""
from pydantic_settings import BaseSettings
from pathlib import Path


class Settings(BaseSettings):
    """Application settings loaded from environment variables and .env file."""

    # Server
    HOST: str = "0.0.0.0"
    PORT: int = 8000
    DEBUG: bool = False

    # Paths
    BASE_DIR: Path = Path(__file__).resolve().parent.parent
    UPLOAD_DIR: str = "uploads"
    EXPORT_DIR: str = "outputs"
    MODELS_DIR: str = "models_cache"
    DB_URL: str = "sqlite:///./lingua_bridge.db"

    # OCR
    DEFAULT_OCR_ENGINE: str = "tesseract"  # Enforce tesseract for accuracy
    TESSERACT_CMD: str = r"C:\Program Files\Tesseract-OCR\tesseract.exe" if Path(r"C:\Program Files\Tesseract-OCR\tesseract.exe").exists() else "tesseract"

    # Translation
    NLLB_MODEL: str = "facebook/nllb-200-distilled-600M"
    MAX_TRANSLATION_CHUNK: int = 400  # tokens

    # Performance
    MAX_UPLOAD_SIZE_MB: int = 50
    MAX_PDF_PAGES: int = 100

    class Config:
        env_file = ".env"
        extra = "ignore"


settings = Settings()
