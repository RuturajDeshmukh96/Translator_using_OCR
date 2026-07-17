"""
Storage Service — File I/O and database CRUD for documents, translations, and history.
"""
import os
import uuid
import shutil
from datetime import datetime, timezone
from pathlib import Path
from typing import Optional

from sqlalchemy.orm import Session
from loguru import logger

from app.config import settings
from app.db.models.document import Document
from app.db.models.translation import Translation
from app.db.models.history import History


class StorageService:
    """Handle file storage and database interactions."""

    def save_uploaded_file(
        self,
        file_bytes: bytes,
        filename: str,
        file_type: str,
        source_language: str,
        db: Session,
        page_count: int = 1,
        user_id: Optional[str] = None,
        device_id: Optional[str] = None,
    ) -> Document:
        """Save an uploaded file to disk and create a document record."""
        doc_id = str(uuid.uuid4())
        upload_dir = Path(settings.UPLOAD_DIR) / doc_id
        upload_dir.mkdir(parents=True, exist_ok=True)

        file_path = upload_dir / filename
        file_path.write_bytes(file_bytes)

        document = Document(
            id=doc_id,
            filename=filename,
            file_type=file_type,
            file_path=str(file_path),
            file_size_bytes=len(file_bytes),
            page_count=page_count,
            source_language=source_language,
            user_id=user_id,
            device_id=device_id,
        )
        db.add(document)
        db.commit()
        db.refresh(document)

        logger.info(f"Saved document: {doc_id} ({filename}, {file_type})")
        return document

    def get_document(self, db: Session, document_id: str) -> Optional[Document]:
        """Retrieve a document by ID."""
        return db.query(Document).filter(Document.id == document_id).first()

    def save_translation(
        self,
        db: Session,
        document_id: str,
        page_number: int,
        raw_text: str,
        cleaned_text: str,
        translated_text: str,
        ocr_confidence: float,
        model_used: str,
        processing_time_ms: int,
    ) -> Translation:
        """Save a translation result to the database."""
        translation = Translation(
            id=str(uuid.uuid4()),
            document_id=document_id,
            page_number=page_number,
            raw_ocr_text=raw_text,
            cleaned_text=cleaned_text,
            translated_text=translated_text,
            ocr_confidence=ocr_confidence,
            translation_model=model_used,
            processing_time_ms=processing_time_ms,
            status="done",
        )
        db.add(translation)
        db.commit()
        db.refresh(translation)

        logger.debug(f"Saved translation for doc {document_id}, page {page_number}")
        return translation

    def get_translations_for_document(
        self, db: Session, document_id: str
    ) -> list[Translation]:
        """Get all translations for a document."""
        return (
            db.query(Translation)
            .filter(Translation.document_id == document_id)
            .order_by(Translation.page_number)
            .all()
        )

    def save_history(
        self,
        db: Session,
        document_id: str,
        title: Optional[str] = None,
        user_id: Optional[str] = None,
        device_id: Optional[str] = None,
    ) -> History:
        """Save a document to history. Auto-generates title from translation."""
        document = self.get_document(db, document_id)
        if not document:
            raise ValueError(f"Document not found: {document_id}")

        translations = self.get_translations_for_document(db, document_id)

        # Auto-generate title from first 50 chars of first translation
        if not title and translations:
            first_translated = translations[0].translated_text or ""
            title = first_translated[:50].strip() + ("..." if len(first_translated) > 50 else "")

        # Generate preview from first 200 chars
        preview_text = ""
        if translations:
            first_translated = translations[0].translated_text or ""
            preview_text = first_translated[:200]

        history = History(
            id=str(uuid.uuid4()),
            document_id=document_id,
            title=title or "Untitled",
            preview_text=preview_text,
            source_language=document.source_language,
            page_count=document.page_count,
            user_id=user_id or document.user_id,
            device_id=device_id or document.device_id,
        )
        db.add(history)
        db.commit()
        db.refresh(history)

        logger.info(f"Saved history: {history.id} for document {document_id}")
        return history

    def get_history_list(
        self,
        db: Session,
        page: int = 1,
        limit: int = 20,
        language: Optional[str] = None,
        starred: Optional[bool] = None,
        user_id: Optional[str] = None,
        device_id: Optional[str] = None,
    ) -> tuple[list[History], int]:
        """Get paginated history list with optional filters."""
        query = db.query(History)

        if language:
            query = query.filter(History.source_language == language)
        if starred is not None:
            query = query.filter(History.is_starred == starred)
        if user_id:
            query = query.filter(History.user_id == user_id)
        if device_id:
            query = query.filter(History.device_id == device_id)

        total = query.count()
        items = (
            query.order_by(History.created_at.desc())
            .offset((page - 1) * limit)
            .limit(limit)
            .all()
        )

        return items, total

    def get_history_detail(self, db: Session, history_id: str) -> Optional[History]:
        """Get a single history entry by ID."""
        return db.query(History).filter(History.id == history_id).first()

    def delete_history(self, db: Session, history_id: str) -> bool:
        """Delete a history entry."""
        history = db.query(History).filter(History.id == history_id).first()
        if not history:
            return False
        db.delete(history)
        db.commit()
        logger.info(f"Deleted history: {history_id}")
        return True

    def toggle_star(self, db: Session, history_id: str) -> Optional[History]:
        """Toggle the starred status of a history entry."""
        history = db.query(History).filter(History.id == history_id).first()
        if not history:
            return None
        history.is_starred = not history.is_starred
        db.commit()
        db.refresh(history)
        return history

    def delete_upload(self, document_id: str):
        """Remove uploaded files from disk."""
        upload_dir = Path(settings.UPLOAD_DIR) / document_id
        if upload_dir.exists():
            shutil.rmtree(upload_dir)
            logger.debug(f"Cleaned up upload dir: {upload_dir}")
