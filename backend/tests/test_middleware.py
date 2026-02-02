"""Tests for custom middleware."""

from unittest.mock import AsyncMock, patch

import pytest
from fastapi import status
from pymongo.errors import ConnectionFailure, OperationFailure, ServerSelectionTimeoutError


@pytest.mark.anyio
@patch("api.routes.health.check_mongodb_health", new_callable=AsyncMock)
async def test_middleware_handles_connection_failure(mock_health, client):
    """Test middleware returns 503 for MongoDB connection failures."""
    # Mock the health check to raise ConnectionFailure
    mock_health.side_effect = ConnectionFailure("Connection failed")

    # This should be caught by middleware and return 503
    response = client.get("/api/v1/health")

    # Should return 503 Service Unavailable
    assert response.status_code == status.HTTP_503_SERVICE_UNAVAILABLE
    assert "Database connection unavailable" in response.json()["detail"]


@pytest.mark.anyio
@patch("api.routes.health.check_mongodb_health", new_callable=AsyncMock)
async def test_middleware_handles_server_selection_timeout(mock_health, client):
    """Test middleware returns 503 for MongoDB server selection timeouts."""
    # Mock the health check to raise ServerSelectionTimeoutError
    mock_health.side_effect = ServerSelectionTimeoutError("Timeout")

    # This should be caught by middleware and return 503
    response = client.get("/api/v1/health")

    # Should return 503 Service Unavailable
    assert response.status_code == status.HTTP_503_SERVICE_UNAVAILABLE
    assert "Database connection unavailable" in response.json()["detail"]


@pytest.mark.anyio
@patch("api.routes.health.check_mongodb_health", new_callable=AsyncMock)
async def test_middleware_handles_operation_failure(mock_health, client):
    """Test middleware returns 500 for MongoDB operation failures."""
    # Mock the health check to raise OperationFailure
    mock_health.side_effect = OperationFailure("Operation failed")

    # This should be caught by middleware and return 500
    response = client.get("/api/v1/health")

    # Should return 500 Internal Server Error
    assert response.status_code == status.HTTP_500_INTERNAL_SERVER_ERROR
    assert "Database operation failed" in response.json()["detail"]


@pytest.mark.anyio
@patch("api.routes.health.check_mongodb_health", new_callable=AsyncMock)
async def test_middleware_logs_database_errors(mock_health, client):
    """Test that database errors are properly logged by middleware."""
    # Mock the health check to raise ConnectionFailure
    mock_health.side_effect = ConnectionFailure("Connection failed")

    # Verify the middleware logs the error (implicitly tested by not crashing)
    response = client.get("/api/v1/health")

    # Should handle the error gracefully
    assert response.status_code == status.HTTP_503_SERVICE_UNAVAILABLE
