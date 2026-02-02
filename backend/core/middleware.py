"""Custom middleware for error handling and request logging."""

import logging
import time
from collections.abc import Awaitable, Callable

from fastapi import Request, Response, status
from fastapi.responses import JSONResponse
from pymongo.errors import ConnectionFailure, OperationFailure, ServerSelectionTimeoutError
from starlette.middleware.base import BaseHTTPMiddleware

from constants.error_ids import (
    ERROR_DB_OPERATION_FAILED,
    ERROR_DB_UNAVAILABLE,
    ERROR_INTERNAL_SERVER,
)

logger = logging.getLogger(__name__)


class ErrorHandlingMiddleware(BaseHTTPMiddleware):
    """Middleware to catch and handle all exceptions globally."""

    async def dispatch(
        self, request: Request, call_next: Callable[[Request], Awaitable[Response]]
    ) -> Response:
        """Process request and handle MongoDB-specific exceptions.

        Maps MongoDB exceptions to appropriate HTTP responses:
        - ConnectionFailure/ServerSelectionTimeoutError -> 503 Service Unavailable
        - OperationFailure -> 500 Internal Server Error
        - Other exceptions -> 500 Internal Server Error

        Note: FastAPI handles validation errors (Pydantic) automatically.
        """
        try:
            return await call_next(request)
        except (ConnectionFailure, ServerSelectionTimeoutError) as exc:
            logger.error(
                f"Database connection error: {exc}",
                exc_info=True,
                extra={"error_id": ERROR_DB_UNAVAILABLE},
            )
            return JSONResponse(
                status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                content={"detail": "Database connection unavailable"},
            )
        except OperationFailure as exc:
            logger.error(
                f"Database operation error: {exc}",
                exc_info=True,
                extra={"error_id": ERROR_DB_OPERATION_FAILED},
            )
            return JSONResponse(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                content={"detail": "Database operation failed"},
            )
        except Exception as exc:
            logger.error(
                f"Unexpected error: {exc}",
                exc_info=True,
                extra={"error_id": ERROR_INTERNAL_SERVER},
            )
            return JSONResponse(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                content={"detail": "Internal server error"},
            )


class LoggingMiddleware(BaseHTTPMiddleware):
    """Middleware to log all requests and responses."""

    async def dispatch(
        self, request: Request, call_next: Callable[[Request], Awaitable[Response]]
    ) -> Response:
        """Log request details and timing."""
        start_time = time.time()

        logger.info(f"Request: {request.method} {request.url.path}")

        response = await call_next(request)

        duration = time.time() - start_time
        logger.info(f"Response: {response.status_code} (took {duration:.3f}s)")

        return response
