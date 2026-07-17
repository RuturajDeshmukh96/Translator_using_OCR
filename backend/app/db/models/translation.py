"""
LinguaBridge — Translation ORM Model
"""
import uuid
from datetime import datetime, timezone

from sqlalchemy import Column, String, Integer, Float, DateTime, Text, ForeignKey
from sqlalchemy.orm import relationship
from app.db.base import Base


class Translation(Base):
    """Represents a single page translation result."""

    __tablename__ = "translations"

    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    document_id = Column(String, ForeignKey("documents.id", ondelete="CASCADE"), nullable=False)
    page_number = Column(Integer, default=1)
    raw_ocr_text = Column(Text, nullable=True)
    cleaned_text = Column(Text, nullable=True)
    translated_text = Column(Text, nullable=True)
    ocr_confidence = Column(Float, nullable=True)  # 0.0 to 1.0
    translation_model = Column(String, nullable=True)
    processing_time_ms = Column(Integer, nullable=True)
    status = Column(String, nullable=False, default="pending")  # pending|processing|done|failed
    error_message = Column(Text, nullable=True)
    created_at = Column(DateTime, nullable=False, default=lambda: datetime.now(timezone.utc))
    updated_at = Column(
        DateTime,
        nullable=False,
        default=lambda: datetime.now(timezone.utc),
        onupdate=lambda: datetime.now(timezone.utc),
    )

    # Relationships
    document = relationship("Document", back_populates="translations")

    def __repr__(self) -> str:
        return f"<Translation(id={self.id}, doc={self.document_id}, page={self.page_number}, status={self.status})>"
