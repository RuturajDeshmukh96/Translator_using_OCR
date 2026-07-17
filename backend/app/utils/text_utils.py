"""
LinguaBridge — Text Utility Functions
"""
import re


def truncate(text: str, max_length: int = 200, suffix: str = "...") -> str:
    """Truncate text to max_length, adding suffix if truncated."""
    if len(text) <= max_length:
        return text
    return text[: max_length - len(suffix)] + suffix


def word_count(text: str) -> int:
    """Count words in text."""
    return len(text.split()) if text else 0


def sentence_count(text: str) -> int:
    """Estimate sentence count using common sentence separators."""
    if not text:
        return 0
    # Count Devanagari (।), period, exclamation, question mark
    separators = re.findall(r"[।.!?]", text)
    return max(len(separators), 1)


def is_devanagari(text: str) -> bool:
    """Check if text contains significant Devanagari characters."""
    devanagari_chars = re.findall(r"[\u0900-\u097F]", text)
    return len(devanagari_chars) > len(text) * 0.3


def is_sinhala(text: str) -> bool:
    """Check if text contains significant Sinhala characters."""
    sinhala_chars = re.findall(r"[\u0D80-\u0DFF]", text)
    return len(sinhala_chars) > len(text) * 0.3


def detect_language(text: str) -> str:
    """Auto-detect whether text is Nepali or Sinhala."""
    if is_devanagari(text):
        return "nepali"
    elif is_sinhala(text):
        return "sinhala"
    return "unknown"
