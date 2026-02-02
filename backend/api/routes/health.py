"""Health check endpoint for monitoring and deployment verification."""

import time

from fastapi import APIRouter, status

from core.config import get_settings
from core.database import check_mongodb_health
from models.schemas import DatabaseHealth, HealthResponse

router = APIRouter()


@router.get(
    "/health",
    response_model=HealthResponse,
    status_code=status.HTTP_200_OK,
)
async def health_check() -> HealthResponse:
    """Health check endpoint for monitoring and deployment verification."""
    settings = get_settings()

    # Check database health and measure latency
    start_time = time.perf_counter()
    db_connected = await check_mongodb_health()
    latency_ms = (time.perf_counter() - start_time) * 1000 if db_connected else None

    # Determine overall health status
    overall_status = "healthy" if db_connected else "degraded"

    return HealthResponse(
        status=overall_status,
        version="0.1.0",
        environment=settings.environment,
        database=DatabaseHealth(
            connected=db_connected,
            latency_ms=latency_ms,
        ),
    )
