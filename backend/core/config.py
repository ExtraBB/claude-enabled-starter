"""Configuration management using pydantic-settings."""

from functools import lru_cache
from typing import Literal

from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Application settings loaded from environment variables."""

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )

    # Environment
    environment: Literal["development", "production"] = "development"
    debug: bool = Field(default=True)

    # Server
    host: str = Field(default="0.0.0.0")
    port: int = Field(default=8000)

    # CORS - Frontend running on port 5173
    cors_origins: list[str] = Field(default=["http://localhost:5173"])

    # Logging
    log_level: str = Field(default="INFO")

    # MongoDB
    mongodb_url: str = Field(default="mongodb://localhost:27017")
    mongodb_database: str = Field(default="my_db")
    mongodb_min_pool_size: int = Field(default=10)
    mongodb_max_pool_size: int = Field(default=100)
    mongodb_connection_timeout_ms: int = Field(default=5000)
    mongodb_server_selection_timeout_ms: int = Field(default=5000)


@lru_cache
def get_settings() -> Settings:
    """Get cached settings instance."""
    return Settings()
