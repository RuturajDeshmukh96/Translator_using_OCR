"""
LinguaBridge — History ORM Model
"""
import uuid
from datetime import datetime, timezone

from sqlalchemy import Column, String, Integer, DateTime, Text, Boolean, ForeignKey
from sqlalchemy.orm import relationship
from app.db.base import Base


class History(Base):
    """Represents a saved translation history entry."""

    __tablename__ = "history"

    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    document_id = Column(String, ForeignKey("documents.id", ondelete="CASCADE"), nullable=False)
    title = Column(String, nullable=True)  # Auto-generated from first 50 chars
    preview_text = Column(Text, nullable=True)  # First 200 chars of translation
    source_language = Column(String, nullable=False)
    page_count = Column(Integer, default=1)
    user_id = Column(String, nullable=True, index=True)
    device_id = Column(String, nullable=True, index=True)
    is_starred = Column(Boolean, default=False)
    created_at = Column(DateTime, nullable=False, default=lambda: datetime.now(timezone.utc))

    # Relationships
    document = relationship("Document", back_populates="history")

    def __repr__(self) -> str:
        return f"<History(id={self.id}, title={self.title}, starred={self.is_starred})>"
