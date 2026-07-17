"""
LinguaBridge — Document ORM Model
"""
import uuid
from datetime import datetime, timezone

from sqlalchemy import Column, String, Integer, DateTime, Text
from sqlalchemy.orm import relationship
from app.db.base import Base


class Document(Base):
    """Represents an uploaded document (image or PDF)."""

    __tablename__ = "documents"

    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    filename = Column(String, nullable=False)
    file_type = Column(String, nullable=False)  # 'image' | 'pdf'
    file_path = Column(Text, nullable=False)
    file_size_bytes = Column(Integer, nullable=True)
    page_count = Column(Integer, default=1)
    source_language = Column(String, nullable=False)  # 'nepali' | 'sinhala'
    user_id = Column(String, nullable=True, index=True)
    device_id = Column(String, nullable=True, index=True)
    created_at = Column(DateTime, nullable=False, default=lambda: datetime.now(timezone.utc))
    updated_at = Column(
        DateTime,
        nullable=False,
        default=lambda: datetime.now(timezone.utc),
        onupdate=lambda: datetime.now(timezone.utc),
    )

    # Relationships
    translations = relationship("Translation", back_populates="document", cascade="all, delete-orphan")
    history = relationship("History", back_populates="document", cascade="all, delete-orphan")

    def __repr__(self) -> str:
        return f"<Document(id={self.id}, filename={self.filename}, type={self.file_type})>"
