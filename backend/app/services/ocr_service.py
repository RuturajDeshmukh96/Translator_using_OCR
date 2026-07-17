"""
OCR Service — Supports Tesseract and EasyOCR for Nepali and Sinhala.
"""
import pytesseract
from PIL import Image
import io
import torch
from pathlib import Path
from loguru import logger
from app.config import settings

LANGUAGE_MAP = {
    "nepali": {"tesseract": "nep"},
    "sinhala": {"tesseract": "sin"},
    "srilanka": {"tesseract": "sin"},
}

class OCRService:
    """Single-engine high-accuracy OCR using Tesseract."""

    _tesseract_available: bool = False
    _reader = None

    def initialize(self):
        """Configure Tesseract and EasyOCR."""
        logger.debug("Checking Tesseract availability...")
        OCRService._tesseract_available = False
        try:
            tess_cmd = settings.TESSERACT_CMD
            logger.debug(f"Tesseract command: {tess_cmd}")
            pytesseract.pytesseract.tesseract_cmd = tess_cmd
            
            # Simple version check to see if it actually works
            version = pytesseract.get_tesseract_version()
            OCRService._tesseract_available = True
            logger.info(f"Initialized Tesseract OCR engine (v{version}) at {tess_cmd}")
        except Exception as e:
            logger.warning(f"Tesseract initialization failed: {e}. Falling back to EasyOCR.")

        # Initialize EasyOCR (always, as it's our reliable fallback for supported languages)
        try:
            import easyocr
            # EasyOCR supports 'ne' (Nepali) but not 'si' (Sinhala)
            OCRService._reader = easyocr.Reader(['ne', 'en'], gpu=torch.cuda.is_available(), model_storage_directory=settings.MODELS_DIR)
            logger.info("Initialized EasyOCR engine (Fallback for Nepali/English)")
        except Exception as e:
            logger.error(f"Failed to initialize EasyOCR: {e}")

    def extract_text(
        self,
        image_bytes: bytes,
        source_language: str,
        engine: str = None,
    ) -> dict:
        """Extract text from image bytes, picking the best available engine."""
        if source_language not in LANGUAGE_MAP:
            raise ValueError(f"Unsupported language: {source_language}")

        # Use Tesseract if available and not explicitly disabled
        if OCRService._tesseract_available and engine != "easyocr":
            try:
                logger.info(f"Running OCR (Tesseract) for {source_language}...")
                return self._extract_tesseract(image_bytes, source_language)
            except Exception as e:
                logger.error(f"Tesseract failed: {e}. Falling back to EasyOCR...")

        # Fallback to EasyOCR
        logger.info(f"Running OCR (EasyOCR) for {source_language}...")
        return self._extract_easyocr(image_bytes, source_language)

    def _extract_easyocr(self, image_bytes: bytes, language: str) -> dict:
        """Extract text using EasyOCR."""
        if language in ["sinhala", "srilanka"]:
            raise RuntimeError("EasyOCR does not support Sinhala. Please install Tesseract-OCR for high-accuracy Sri Lankan translation.")
            
        if OCRService._reader is None:
            raise RuntimeError("EasyOCR reader not initialized")

        results = OCRService._reader.readtext(image_bytes)
        
        texts = [res[1] for res in results if res[2] > 0.2]
        confidences = [res[2] for res in results if res[2] > 0.2]
        
        full_text = " ".join(texts)
        avg_confidence = sum(confidences) / len(confidences) if confidences else 0.0

        logger.info(f"EasyOCR extracted {len(texts)} words, avg confidence: {avg_confidence:.2%}")

        return {
            "raw_text": full_text,
            "confidence": round(avg_confidence, 4),
            "engine": "easyocr",
            "language": language,
        }

    def _extract_tesseract(self, image_bytes: bytes, language: str) -> dict:
        """Extract text using Tesseract OCR with contrast enhancement."""
        lang_code = LANGUAGE_MAP[language]["tesseract"]
        logger.debug(f"Starting Tesseract extraction for {language} (code: {lang_code})...")
        
        import numpy as np
        import cv2
        
        # Decode image to numpy array and convert to grayscale
        np_arr = np.frombuffer(image_bytes, np.uint8)
        img_cv = cv2.imdecode(np_arr, cv2.IMREAD_GRAYSCALE)
        
        # 1. Denoising (remove salt and pepper noise)
        img_denoised = cv2.medianBlur(img_cv, 3)
        
        # 2. Adaptive Thresholding (Otsu's method) for binarization
        # This makes the text black and background white, which Tesseract loves
        _, img_bin = cv2.threshold(img_denoised, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)
        
        # 3. Enhance contrast using CLAHE on the original grayscale if binarization is too aggressive
        # But usually, binarization is better for clean OCR. 
        # Let's use a mix: clean the background but keep some gradient for character edges
        clahe = cv2.createCLAHE(clipLimit=2.2, tileGridSize=(8, 8))
        img_clahe = clahe.apply(img_denoised)
        
        # Combine: weighted average of binarized and clahe to preserve some detail
        final_img = cv2.addWeighted(img_bin, 0.7, img_clahe, 0.3, 0)
        
        image = Image.fromarray(final_img)

        # Enforce usage of the high-accuracy tessdata_best models
        tessdata_path = Path(settings.MODELS_DIR) / "tessdata_best"
        if not tessdata_path.exists():
            logger.warning(f"tessdata_best not found at {tessdata_path}, falling back to default")
            tessdata_path = Path(settings.MODELS_DIR) / "tessdata"
            
        custom_config = rf'--oem 3 --psm 6 --tessdata-dir {str(tessdata_path.absolute())}'
        logger.debug(f"Tesseract config: {custom_config}")
        
        try:
            data = pytesseract.image_to_data(
                image,
                lang=lang_code,
                config=custom_config,
                output_type=pytesseract.Output.DICT,
            )
        except Exception as e:
            logger.error(f"Tesseract image_to_data failed: {e}")
            raise

        texts = []
        confidences = []
        for i, word in enumerate(data["text"]):
            conf = int(data["conf"][i])
            if conf > 0 and word.strip():
                texts.append(word)
                confidences.append(conf / 100.0)

        full_text = " ".join(texts)
        avg_confidence = sum(confidences) / len(confidences) if confidences else 0.0

        logger.info(f"Tesseract extracted {len(texts)} words, avg confidence: {avg_confidence:.2%}")

        return {
            "raw_text": full_text,
            "confidence": round(avg_confidence, 4),
            "engine": "tesseract",
            "language": language,
        }
