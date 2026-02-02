"""Tests for health check endpoint."""

from unittest.mock import AsyncMock, patch

from fastapi import status


@patch("api.routes.health.check_mongodb_health", new_callable=AsyncMock)
def test_health_check_returns_200(mock_health, client):
    """Test that health check endpoint returns 200 OK."""
    mock_health.return_value = True

    response = client.get("/api/v1/health")
    assert response.status_code == status.HTTP_200_OK


@patch("api.routes.health.check_mongodb_health", new_callable=AsyncMock)
def test_health_check_response_structure(mock_health, client):
    """Test that health check response has correct structure."""
    mock_health.return_value = True

    response = client.get("/api/v1/health")
    data = response.json()

    assert "status" in data
    assert "version" in data
    assert "environment" in data
    assert "database" in data
    assert "connected" in data["database"]
    assert "latency_ms" in data["database"]


@patch("api.routes.health.check_mongodb_health", new_callable=AsyncMock)
def test_health_check_response_values_healthy(mock_health, client):
    """Test that health check response contains expected values when healthy."""
    mock_health.return_value = True

    response = client.get("/api/v1/health")
    data = response.json()

    assert data["status"] == "healthy"
    assert data["version"] == "0.1.0"
    assert data["environment"] in ["development", "production"]
    assert data["database"]["connected"] is True
    assert isinstance(data["database"]["latency_ms"], (int, float))


@patch("api.routes.health.check_mongodb_health", new_callable=AsyncMock)
def test_health_check_response_values_degraded(mock_health, client):
    """Test that health check response shows degraded when database disconnected."""
    mock_health.return_value = False

    response = client.get("/api/v1/health")
    data = response.json()

    assert data["status"] == "degraded"
    assert data["database"]["connected"] is False
    assert data["database"]["latency_ms"] is None


@patch("api.routes.health.check_mongodb_health", new_callable=AsyncMock)
def test_health_check_field_types(mock_health, client):
    """Test that health check response fields have correct types."""
    mock_health.return_value = True

    response = client.get("/api/v1/health")
    data = response.json()

    assert isinstance(data["status"], str)
    assert isinstance(data["version"], str)
    assert isinstance(data["environment"], str)
    assert isinstance(data["database"]["connected"], bool)


@patch("api.routes.health.check_mongodb_health", new_callable=AsyncMock)
def test_health_check_database_latency_present(mock_health, client):
    """Test that latency is present when database is connected."""
    mock_health.return_value = True

    response = client.get("/api/v1/health")
    data = response.json()

    assert data["database"]["latency_ms"] is not None
    assert data["database"]["latency_ms"] >= 0


@patch("api.routes.health.check_mongodb_health", new_callable=AsyncMock)
def test_health_check_database_latency_null_when_disconnected(mock_health, client):
    """Test that latency is null when database is disconnected."""
    mock_health.return_value = False

    response = client.get("/api/v1/health")
    data = response.json()

    assert data["database"]["latency_ms"] is None
