"""Pydantic schemas for API request/response models."""

from typing import Literal

from pydantic import BaseModel, Field


class DatabaseHealth(BaseModel):
    """Database health status model."""

    connected: bool = Field(description="Whether database is connected")
    latency_ms: float | None = Field(description="Database ping latency in milliseconds")


class HealthResponse(BaseModel):
    """Health check response model."""

    status: Literal["healthy", "degraded", "unhealthy"] = Field(description="Service health status")
    version: str = Field(description="API version")
    environment: str = Field(description="Runtime environment")
    database: DatabaseHealth = Field(description="Database health status")
