"""
LinguaBridge — Pre-download ML models script.
Run this script once to download HuggingFace models to the local cache.
"""
import sys
import os

# Add parent directory to path to allow importing app module
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from transformers import MarianMTModel, MarianTokenizer
import easyocr
from loguru import logger
from app.config import settings

def download_translation_models():
    """Download Helsinki-NLP models for Nepali and Sinhala."""
    logger.info("Downloading Translation Models to cache...")
    models = [settings.NEPALI_MODEL, settings.SINHALA_MODEL]
    
    for model_name in models:
        logger.info(f"Downloading {model_name}...")
        MarianTokenizer.from_pretrained(model_name, cache_dir=settings.MODELS_DIR)
        MarianMTModel.from_pretrained(model_name, cache_dir=settings.MODELS_DIR)
        logger.info(f"✅ {model_name} downloaded successfully.")

def download_ocr_models():
    """Download EasyOCR models for Nepali and Sinhala."""
    logger.info("Downloading EasyOCR Models to cache...")
    try:
        # EasyOCR will download if not present during initialization
        logger.info("Downloading Nepali (ne)...")
        easyocr.Reader(['ne'], gpu=False, model_storage_directory=settings.MODELS_DIR)
        
        logger.info("Downloading Sinhala (si)...")
        easyocr.Reader(['si'], gpu=False, model_storage_directory=settings.MODELS_DIR)
        
        logger.info("✅ EasyOCR models downloaded successfully.")
    except Exception as e:
        logger.error(f"Error downloading EasyOCR models: {e}")

if __name__ == "__main__":
    logger.info("Starting initial ML model download...")
    os.makedirs(settings.MODELS_DIR, exist_ok=True)
    
    download_translation_models()
    download_ocr_models()
    
    logger.info("🎉 All models downloaded and cached. Ready for offline use.")
