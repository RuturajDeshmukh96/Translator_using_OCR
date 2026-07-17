"""
LinguaBridge — Database Seeding Script
Creates tables and inserts sample history data.
"""
import asyncio
import sys
import os

sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from sqlalchemy.orm import Session
from loguru import logger

from app.db.session import SessionLocal, create_all_tables
from app.db.models.document import Document
from app.db.models.translation import Translation
from app.db.models.history import History

async def seed():
    """Create tables if they don't exist and insert sample data if empty."""
    await create_all_tables()
    
    db = SessionLocal()
    try:
        if db.query(Document).count() > 0:
            logger.info("Database already seeded. Skipping.")
            return

        logger.info("Seeding database with sample history...")
        
        # Add sample document
        doc = Document(
            filename="sample_nepali_letter.png",
            file_type="image",
            file_path="/dummy/path/sample.png",
            file_size_bytes=102400,
            page_count=1,
            source_language="nepali"
        )
        db.add(doc)
        db.commit()
        db.refresh(doc)
        
        # Add sample translation
        trans = Translation(
            document_id=doc.id,
            page_number=1,
            raw_ocr_text="नमस्ते। यो एउटा परीक्षण हो।",
            cleaned_text="नमस्ते। यो एउटा परीक्षण हो।",
            translated_text="Hello. This is a test.",
            ocr_confidence=0.95,
            translation_model="Helsinki-NLP/opus-mt-ne-en",
            processing_time_ms=450,
            status="done"
        )
        db.add(trans)
        db.commit()
        
        # Add sample history
        hist = History(
            document_id=doc.id,
            title="Hello.",
            preview_text="Hello. This is a test.",
            source_language="nepali",
            page_count=1,
            is_starred=True
        )
        db.add(hist)
        db.commit()
        
        logger.info("✅ Database seeded successfully.")
        
    finally:
        db.close()

if __name__ == "__main__":
    asyncio.run(seed())
