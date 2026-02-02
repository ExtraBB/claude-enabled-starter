"""FastAPI application entry point."""

import logging
from collections.abc import AsyncGenerator
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from api.routes import health
from core.config import get_settings
from core.database import close_db, init_db
from core.logging import setup_logging
from core.middleware import ErrorHandlingMiddleware, LoggingMiddleware

logger = logging.getLogger(__name__)


@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncGenerator[None]:
    """Manage application startup and shutdown."""
    setup_logging()
    logger.info("Starting API...")

    # Initialize MongoDB connection (fail-fast if unavailable)
    await init_db()

    yield

    # Close MongoDB connection during shutdown
    await close_db()
    logger.info("Shutting down API...")


def create_app() -> FastAPI:
    """Create and configure the FastAPI application."""
    settings = get_settings()

    app = FastAPI(
        title="API",
        description="API",
        version="0.1.0",
        lifespan=lifespan,
    )

    # CORS for frontend
    app.add_middleware(
        CORSMiddleware,  # type: ignore[arg-type]
        allow_origins=settings.cors_origins,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    # Custom middleware
    # Note: FastAPI's add_middleware has incomplete type stubs for middleware classes
    app.add_middleware(ErrorHandlingMiddleware)  # type: ignore[arg-type]
    app.add_middleware(LoggingMiddleware)  # type: ignore[arg-type]

    # Routes with API versioning
    app.include_router(health.router, prefix="/api/v1", tags=["health"])

    return app


app = create_app()


if __name__ == "__main__":
    import uvicorn

    settings = get_settings()
    uvicorn.run(
        "main:app",
        host=settings.host,
        port=settings.port,
        reload=settings.debug,
    )
