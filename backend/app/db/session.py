"""
LinguaBridge — Database Engine & Session Factory
"""
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from loguru import logger

from app.config import settings
from app.db.base import Base

# Import all models so Base knows about them
import app.db.models.document  # noqa: F401
import app.db.models.translation  # noqa: F401
import app.db.models.history  # noqa: F401

engine = create_engine(
    settings.DB_URL,
    connect_args={"check_same_thread": False},  # Required for SQLite
    echo=settings.DEBUG,
)

SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


async def create_all_tables():
    """Create all database tables from ORM models."""
    logger.info("Creating database tables...")
    Base.metadata.create_all(bind=engine)
    logger.info("Database tables ready.")
