"""
LinguaBridge — Structured Logging Setup with Loguru
"""
import sys
from loguru import logger


def setup_logging():
    """Configure Loguru for structured, colorized logging."""
    # Remove default handler
    logger.remove()

    # Console handler with colorized output (safe for Windows)
    logger.add(
        sys.stderr,
        level="DEBUG",
        format=(
            "<green>{time:YYYY-MM-DD HH:mm:ss}</green> | "
            "<level>{level: <8}</level> | "
            "<cyan>{name}</cyan>:<cyan>{function}</cyan>:<cyan>{line}</cyan> - "
            "<level>{message}</level>"
        ),
        colorize=True,
        enqueue=True, # Thread-safe
    )

    # File handler for persistent logs
    logger.add(
        "logs/linguabridge_{time:YYYY-MM-DD}.log",
        rotation="10 MB",
        retention="30 days",
        compression="zip",
        level="INFO",
        format=(
            "{time:YYYY-MM-DD HH:mm:ss} | {level: <8} | "
            "{name}:{function}:{line} — {message}"
        ),
    )

    logger.info("Logging initialized")
