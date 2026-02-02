"""Logging configuration for the application."""

import logging
import sys

from core.config import get_settings


def setup_logging() -> None:
    """Configure logging for the application."""
    settings = get_settings()

    # Configure root logger
    logging.basicConfig(
        level=settings.log_level,
        format="%(asctime)s - %(name)s - %(levelname)s - %(message)s",
        handlers=[logging.StreamHandler(sys.stdout)],
    )

    # Set uvicorn loggers to same level
    logging.getLogger("uvicorn").setLevel(settings.log_level)
    logging.getLogger("uvicorn.access").setLevel(settings.log_level)
    logging.getLogger("uvicorn.error").setLevel(settings.log_level)
