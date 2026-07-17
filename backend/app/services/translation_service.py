"""
Translation Service — MarianMT (Helsinki-NLP) for Nepali and Sinhala to English.
Handles chunking for long texts and async model loading.
"""
import asyncio
import time
from transformers import AutoModelForSeq2SeqLM, AutoTokenizer
import torch
from loguru import logger
from app.config import settings

MODEL_CONFIGS = {
    "nepali": {
        "src_lang": "npi_Deva",
        "tgt_lang": "eng_Latn",
    },
    "sinhala": {
        "src_lang": "sin_Sinh",
        "tgt_lang": "eng_Latn",
    },
    "srilanka": {
        "src_lang": "sin_Sinh",
        "tgt_lang": "eng_Latn",
    },
}


class TranslationService:
    """ML-based translation using a single NLLB-200 model."""

    _model: AutoModelForSeq2SeqLM = None
    _tokenizer: AutoTokenizer = None

    async def preload_models(self):
        """Load NLLB-200 model at startup."""
        try:
            self._load_model()
        except Exception as e:
            import traceback
            logger.error(f"Failed to load NLLB-200 model: {e}\n{traceback.format_exc()}")

    def _load_model(self):
        """Synchronously download and load the NLLB-200 model."""
        if TranslationService._model is not None:
            return

        model_name = settings.NLLB_MODEL
        logger.info(f"Loading NLLB-200 model: {model_name}")

        # Assign directly to class variables to ensure all instances share them
        TranslationService._tokenizer = AutoTokenizer.from_pretrained(
            model_name, cache_dir=settings.MODELS_DIR
        )
        TranslationService._model = AutoModelForSeq2SeqLM.from_pretrained(
            model_name, cache_dir=settings.MODELS_DIR
        )
        TranslationService._model.eval()
        
        logger.info("NLLB-200 model loaded successfully")

    def is_model_loaded(self, language: str) -> bool:
        """Check if the model and tokenizer are loaded."""
        return TranslationService._model is not None and TranslationService._tokenizer is not None

    async def translate(self, text: str, source_language: str) -> dict:
        """Translate text to English. Handles chunking automatically."""
        loop = asyncio.get_event_loop()
        result = await loop.run_in_executor(
            None, self._translate_sync, text, source_language
        )
        return result

    def _translate_sync(self, text: str, source_language: str) -> dict:
        """Synchronous translation with chunking for long texts."""
        start = time.time()

        if TranslationService._model is None or TranslationService._tokenizer is None:
            raise RuntimeError("NLLB-200 model not loaded")

        config = MODEL_CONFIGS.get(source_language)
        if not config:
            raise ValueError(f"Unsupported language for translation: {source_language}")

        src_lang = config["src_lang"]
        tgt_lang = config["tgt_lang"]

        # Split into chunks to handle long texts
        chunks = self._chunk_text(text, max_tokens=settings.MAX_TRANSLATION_CHUNK)
        translated_chunks = []

        for i, chunk in enumerate(chunks):
            if not chunk.strip():
                continue
            logger.debug(f"Translating chunk {i + 1}/{len(chunks)} ({len(chunk)} chars)")

            # Set source language for NLLB
            TranslationService._tokenizer.src_lang = src_lang
            
            inputs = TranslationService._tokenizer(
                [chunk],
                return_tensors="pt",
                padding=True,
                truncation=True,
                max_length=settings.MAX_TRANSLATION_CHUNK,
            )
            
            # Target language code for NLLB
            forced_bos_token_id = TranslationService._tokenizer.convert_tokens_to_ids(tgt_lang)
            
            with torch.no_grad():
                translated_ids = TranslationService._model.generate(
                    **inputs,
                    forced_bos_token_id=forced_bos_token_id,
                    max_new_tokens=settings.MAX_TRANSLATION_CHUNK,
                    num_beams=5,
                    length_penalty=1.2,
                    repetition_penalty=1.5,
                    no_repeat_ngram_size=3,
                    early_stopping=True
                )
            translated = TranslationService._tokenizer.batch_decode(
                translated_ids, skip_special_tokens=True
            )
            translated_chunks.append(translated[0])

        full_translation = " ".join(translated_chunks)
        elapsed_ms = int((time.time() - start) * 1000)

        logger.info(
            f"Translation complete: {len(chunks)} chunks, {elapsed_ms}ms "
            f"({source_language} [{src_lang}] → English [{tgt_lang}])"
        )

        return {
            "translated_text": full_translation,
            "source_language": source_language,
            "model_used": settings.NLLB_MODEL,
            "processing_time_ms": elapsed_ms,
            "chunks_processed": len(chunks),
        }

    def _chunk_text(self, text: str, max_tokens: int) -> list[str]:
        """Split text into sentences, then batch into max_token chunks."""
        # Try Devanagari sentence separator first, then period
        sentences = text.replace("\n", " ").split("।")
        if len(sentences) <= 1:
            sentences = text.split(".")

        chunks = []
        current = []
        current_len = 0

        for sentence in sentences:
            tokens = sentence.split()
            if current_len + len(tokens) > max_tokens:
                if current:
                    chunks.append(" ".join(current))
                current = tokens
                current_len = len(tokens)
            else:
                current.extend(tokens)
                current_len += len(tokens)

        if current:
            chunks.append(" ".join(current))

        return chunks if chunks else [text]
