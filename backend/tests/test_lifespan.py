"""Tests for application lifespan management."""

from unittest.mock import AsyncMock, patch

import pytest
from pymongo.errors import ConnectionFailure

from main import lifespan


@pytest.mark.anyio
async def test_lifespan_fails_when_database_unavailable():
    """Test that application startup fails when database connection cannot be established."""
    from fastapi import FastAPI

    app = FastAPI()

    # Mock init_db to raise ConnectionFailure
    with (
        patch("main.init_db", side_effect=ConnectionFailure("Database unavailable")),
        pytest.raises(ConnectionFailure, match="Database unavailable"),
    ):
        async with lifespan(app):
            pass  # Should never reach here


@pytest.mark.anyio
async def test_lifespan_closes_db_on_shutdown():
    """Test that database connection is closed during application shutdown."""
    from fastapi import FastAPI

    app = FastAPI()

    # Mock both init_db and close_db
    with (
        patch("main.init_db", new_callable=AsyncMock) as mock_init,
        patch("main.close_db", new_callable=AsyncMock) as mock_close,
    ):
        # Run the lifespan context
        async with lifespan(app):
            # Verify init was called during startup
            mock_init.assert_called_once()

        # Verify close was called during shutdown
        mock_close.assert_called_once()


@pytest.mark.anyio
async def test_lifespan_does_not_call_close_if_init_fails():
    """Test that close_db is NOT called if init_db fails."""
    from fastapi import FastAPI

    app = FastAPI()

    # Mock init_db to fail, close_db should succeed if called
    with (
        patch("main.init_db", side_effect=ConnectionFailure("Init failed")),
        patch("main.close_db", new_callable=AsyncMock) as mock_close,
    ):
        # The lifespan should fail during startup
        with pytest.raises(ConnectionFailure):
            async with lifespan(app):
                pass

        # close_db should NOT have been called because init failed before yield
        mock_close.assert_not_called()
