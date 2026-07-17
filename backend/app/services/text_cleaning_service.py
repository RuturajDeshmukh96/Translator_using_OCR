"""
Post-OCR text cleanup and normalization.
"""
import re
import unicodedata
from loguru import logger


class TextCleaningService:
    """Clean and normalize OCR-extracted text for translation."""

    def clean(self, raw_text: str, language: str) -> str:
        """Full cleaning pipeline for OCR output."""
        if not raw_text or not raw_text.strip():
            return ""

        text = raw_text
        text = self._normalize_unicode(text)
        text = self._remove_garbage_chars(text)
        text = self._fix_whitespace(text)

        if language == "nepali":
            text = self._clean_devanagari(text)
        elif language == "sinhala":
            text = self._clean_sinhala(text)

        cleaned = text.strip()
        logger.debug(
            f"Text cleaning: {len(raw_text)} chars → {len(cleaned)} chars ({language})"
        )
        return cleaned

    def _normalize_unicode(self, text: str) -> str:
        """Normalize Unicode to NFC form."""
        return unicodedata.normalize("NFC", text)

    def _remove_garbage_chars(self, text: str) -> str:
        """Remove non-printable characters except newlines and tabs."""
        return re.sub(
            r"[^\x09\x0A\x0D\x20-\uD7FF\uE000-\uFFFD\U00010000-\U0010FFFF]",
            "",
            text,
        )

    def _fix_whitespace(self, text: str) -> str:
        """Normalize spaces and excessive newlines."""
        text = re.sub(r"[ \t]+", " ", text)
        text = re.sub(r"\n{3,}", "\n\n", text)
        return text

    def _clean_devanagari(self, text: str) -> str:
        """Remove common Tesseract Devanagari artifacts. Keep Devanagari + punctuation."""
        text = re.sub(r"[^\u0900-\u097F\s।॥,.\-\n0-9]", "", text)
        return text

    def _clean_sinhala(self, text: str) -> str:
        """Keep Sinhala Unicode range + punctuation."""
        text = re.sub(r"[^\u0D80-\u0DFF\s,.\-\n0-9]", "", text)
        return text
