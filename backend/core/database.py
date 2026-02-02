"""MongoDB database connection management using Beanie ODM."""

import logging

import beanie
from motor.motor_asyncio import AsyncIOMotorClient
from pymongo.errors import ConnectionFailure, ServerSelectionTimeoutError

from constants.error_ids import (
    ERROR_DB_CLOSE_FAILED,
    ERROR_DB_CONNECTION_FAILED,
    ERROR_DB_HEALTH_CHECK_FAILED,
    ERROR_DB_INIT_UNEXPECTED,
    ERROR_DB_TIMEOUT,
)
from core.config import get_settings

logger = logging.getLogger(__name__)

# Store Motor client reference for health checks and direct operations
_motor_client: AsyncIOMotorClient | None = None


async def init_db() -> None:
    """Initialize Beanie ODM with MongoDB connection.

    Raises:
            ConnectionFailure: If unable to connect to MongoDB.
            ServerSelectionTimeoutError: If MongoDB server selection times out.
    """
    global _motor_client

    settings = get_settings()

    try:
        logger.info(f"Initializing MongoDB connection to {settings.mongodb_database}...")

        # Create Motor client with connection pool configuration
        _motor_client = AsyncIOMotorClient(
            settings.mongodb_url,
            minPoolSize=settings.mongodb_min_pool_size,
            maxPoolSize=settings.mongodb_max_pool_size,
            connectTimeoutMS=settings.mongodb_connection_timeout_ms,
            serverSelectionTimeoutMS=settings.mongodb_server_selection_timeout_ms,
        )

        # Initialize Beanie ODM. Document models will be registered here.
        await beanie.init_beanie(
            database=_motor_client[settings.mongodb_database],  # type: ignore[arg-type] - Motor returns AsyncIOMotorDatabase, Beanie expects Database
            document_models=[],
        )

        # Test the connection
        await _motor_client.admin.command("ping")

        logger.info("MongoDB connection initialized successfully")

    except ConnectionFailure as exc:
        logger.error(
            f"Failed to connect to MongoDB: {exc}",
            extra={"error_id": ERROR_DB_CONNECTION_FAILED},
        )
        raise
    except ServerSelectionTimeoutError as exc:
        logger.error(
            f"MongoDB server selection timeout: {exc}", extra={"error_id": ERROR_DB_TIMEOUT}
        )
        raise
    except Exception as exc:
        logger.error(
            f"Unexpected error initializing MongoDB: {exc}",
            exc_info=True,
            extra={"error_id": ERROR_DB_INIT_UNEXPECTED},
        )
        raise


async def close_db() -> None:
    """Close MongoDB connection and clean up global client reference.

    Must be called during application shutdown to properly release connection pool
    resources. Safe to call multiple times or when client is not initialized.
    """
    global _motor_client

    if _motor_client is not None:
        try:
            logger.info("Closing MongoDB connection...")
            _motor_client.close()
            _motor_client = None
            logger.info("MongoDB connection closed successfully")
        except Exception as exc:
            logger.error(
                f"Failed to close MongoDB connection: {exc}",
                exc_info=True,
                extra={"error_id": ERROR_DB_CLOSE_FAILED},
            )
            _motor_client = None
            raise


def get_motor_client() -> AsyncIOMotorClient | None:
    """Get the Motor client instance.

    Returns:
            AsyncIOMotorClient | None: The Motor client if initialized, None otherwise.
    """
    return _motor_client


async def check_mongodb_health() -> bool:
    """Check MongoDB connection health.

    Returns:
            bool: True if MongoDB is connected and responsive, False otherwise.
    """
    client = get_motor_client()

    if client is None:
        logger.warning(
            "MongoDB health check failed: client not initialized",
            extra={"error_id": ERROR_DB_HEALTH_CHECK_FAILED},
        )
        return False

    try:
        # Ping the database to check connection
        await client.admin.command("ping")
        return True
    except (ConnectionFailure, ServerSelectionTimeoutError) as exc:
        logger.warning(
            f"MongoDB health check failed: {exc}",
            extra={"error_id": ERROR_DB_HEALTH_CHECK_FAILED},
        )
        return False
