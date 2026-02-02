"""Tests for database connection module."""

from unittest.mock import AsyncMock, patch

import pytest
from pymongo.errors import ConnectionFailure, ServerSelectionTimeoutError

from core.database import check_mongodb_health, close_db, get_motor_client, init_db


@pytest.mark.anyio
async def test_init_db_success(mock_motor_client, mock_beanie_init):
    """Test successful database initialization."""
    with (
        patch("core.database.AsyncIOMotorClient", return_value=mock_motor_client),
        patch("core.database.beanie.init_beanie", mock_beanie_init),
    ):
        await init_db()

        # Verify Beanie was initialized
        mock_beanie_init.assert_called_once()

        # Verify ping was called to test connection
        mock_motor_client.admin.command.assert_called_once_with("ping")


@pytest.mark.anyio
async def test_init_db_connection_failure(mock_motor_client):
    """Test database initialization with connection failure."""
    mock_motor_client.admin.command = AsyncMock(side_effect=ConnectionFailure("Connection failed"))

    with (
        patch("core.database.AsyncIOMotorClient", return_value=mock_motor_client),
        patch("core.database.beanie.init_beanie", AsyncMock()),
        pytest.raises(ConnectionFailure),
    ):
        await init_db()


@pytest.mark.anyio
async def test_init_db_timeout(mock_motor_client):
    """Test database initialization with timeout."""
    mock_motor_client.admin.command = AsyncMock(side_effect=ServerSelectionTimeoutError("Timeout"))

    with (
        patch("core.database.AsyncIOMotorClient", return_value=mock_motor_client),
        patch("core.database.beanie.init_beanie", AsyncMock()),
        pytest.raises(ServerSelectionTimeoutError),
    ):
        await init_db()


@pytest.mark.anyio
async def test_close_db(mock_motor_client):
    """Test database connection closure."""
    with (
        patch("core.database.AsyncIOMotorClient", return_value=mock_motor_client),
        patch("core.database.beanie.init_beanie", AsyncMock()),
    ):
        await init_db()
        await close_db()

        # Verify client was closed
        mock_motor_client.close.assert_called_once()

        # Verify client is set to None
        assert get_motor_client() is None


@pytest.mark.anyio
async def test_close_db_handles_close_exception():
    """Test that close_db handles exceptions during shutdown and propagates them."""
    from unittest.mock import MagicMock

    mock_client = MagicMock()
    mock_client.close = MagicMock(side_effect=Exception("Close failed"))

    with (
        patch("core.database._motor_client", mock_client),
        pytest.raises(Exception, match="Close failed"),
    ):
        await close_db()

    # Client should still be set to None even if close fails
    assert get_motor_client() is None


def test_get_motor_client_not_initialized():
    """Test getting Motor client when not initialized."""
    with patch("core.database._motor_client", None):
        client = get_motor_client()
        assert client is None


@pytest.mark.anyio
async def test_check_mongodb_health_success(mock_motor_client):
    """Test successful health check."""
    with (
        patch("core.database.AsyncIOMotorClient", return_value=mock_motor_client),
        patch("core.database.beanie.init_beanie", AsyncMock()),
    ):
        await init_db()
        result = await check_mongodb_health()

        assert result is True
        mock_motor_client.admin.command.assert_called_with("ping")


@pytest.mark.anyio
async def test_check_mongodb_health_failure(mock_motor_client):
    """Test health check with connection failure."""
    # First allow init_db to succeed
    mock_motor_client.admin.command = AsyncMock(return_value={"ok": 1})

    with (
        patch("core.database.AsyncIOMotorClient", return_value=mock_motor_client),
        patch("core.database.beanie.init_beanie", AsyncMock()),
    ):
        await init_db()

        # Now set up failure for health check
        mock_motor_client.admin.command = AsyncMock(
            side_effect=ConnectionFailure("Connection failed")
        )

        result = await check_mongodb_health()
        assert result is False


@pytest.mark.anyio
async def test_check_mongodb_health_not_initialized():
    """Test health check when client not initialized."""
    with patch("core.database._motor_client", None):
        result = await check_mongodb_health()
        assert result is False
