# Backend

FastAPI-based API

## Features

- **FastAPI Framework** - Modern, async web framework with auto-generated OpenAPI docs
- **Type-Safe Configuration** - Pydantic settings for environment-based configuration
- **CORS Support** - Configured for frontend integration
- **Error Handling** - Global exception handling middleware
- **Request Logging** - Automatic logging of all requests with timing
- **Health Check** - Monitoring endpoint for deployment verification
- **API Versioning** - All endpoints under `/api/v1` prefix

## Development

### Prerequisites

- Python 3.11+
- uv package manager
- MongoDB (see MongoDB Setup section below)

### MongoDB Setup

**Recommended: Docker Compose**

The easiest way to run MongoDB locally is using Docker Compose from the repository root:

```bash
# From repository root
docker-compose up -d
```

This starts MongoDB 7.0 on `localhost:27017` with persistent data storage.

**Optional: Mongo Express GUI**

Browse and manage your database through a web interface:

```bash
# From repository root
docker-compose --profile gui up -d mongo-express
# Access at http://localhost:8081
```

**Alternative: Manual Installation**

If you prefer to install MongoDB directly:
1. Install MongoDB 7.0+ from https://www.mongodb.com/try/download/community
2. Start the MongoDB service
3. Ensure it's running on `localhost:27017`

**Connection Configuration**

The backend expects MongoDB at `mongodb://localhost:27017` by default. Configure via environment variables:

```bash
# In backend/.env
MONGODB_URL=mongodb://localhost:27017
MONGODB_DATABASE=my_db
```

**Verify Connection**

After starting MongoDB, verify the backend can connect:

```bash
# Start the backend
uv run fastapi dev main.py

# Check health endpoint (includes database status)
curl http://localhost:8000/api/v1/health
```

For more details on MongoDB setup and troubleshooting, see [README.md](../README.md) in the repository root.

### Setup

```bash
# Install dependencies
uv sync

# Copy environment template (optional - uses defaults if not present)
cp .env.example .env
```

### Running the Server

```bash
# Development mode with auto-reload
uv run fastapi dev main.py

# Or with Python directly
uv run python main.py

# Server starts on http://localhost:8000
# Interactive API docs at http://localhost:8000/docs
```

### Quality Checks

**REQUIRED before commits**: Run quality checks to ensure code meets standards.

```bash
# Run linter, formatter, and type checker
./check.sh
```

This script runs:
- **ruff** - Linting and formatting (with auto-fix)
- **ty** - Type checking

### Manual Commands

If you prefer to run tools individually:

```bash
# Format code
uv run ruff format

# Lint code
uv run ruff check

# Type check
uv run ty check
```

### Testing

```bash
# Run all tests
uv run pytest

# Run with verbose output
uv run pytest -v

# Run specific test file
uv run pytest tests/test_health.py
```

## API Endpoints

### Health Check

Check if the API is running and get basic information.

**Request:**
```bash
curl http://localhost:8000/api/v1/health
```

**Response:**
```json
{
  "status": "healthy",
  "version": "0.1.0",
  "environment": "development"
}
```

### Interactive Documentation

FastAPI automatically generates interactive API documentation:

- **Swagger UI**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc
- **OpenAPI JSON**: http://localhost:8000/openapi.json

## Configuration

Configuration is managed through environment variables. See `.env.example` for all available options.

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `ENVIRONMENT` | `development` | Runtime environment (development/production) |
| `DEBUG` | `true` | Enable debug mode and auto-reload |
| `HOST` | `0.0.0.0` | Server host address |
| `PORT` | `8000` | Server port |
| `CORS_ORIGINS` | `["http://localhost:5173"]` | Allowed CORS origins (JSON array) |
| `LOG_LEVEL` | `INFO` | Logging level (DEBUG/INFO/WARNING/ERROR) |

## Project Structure

```
backend/
├── main.py              # FastAPI app entry point
├── api/                 # API layer
│   └── routes/
│       └── health.py    # Health check endpoint
├── core/                # Core functionality
│   ├── config.py        # Settings with pydantic-settings
│   ├── database.py      # Database connection
│   ├── logging.py       # Logging configuration
│   └── middleware.py    # Error handling & request logging
├── models/              # Data models
│   └── schemas.py       # Pydantic models
└── tests/               # Test suite
    ├── conftest.py      # Pytest fixtures
    └── test_health.py   # Health check tests
```

## Code Quality

Quality tools are configured in `pyproject.toml`:
- Ruff uses double quotes and tab indentation (matching frontend Biome config)
- Line length set to 100 characters
- Type checking with ty for full type safety

See `CLAUDE.md` for detailed coding conventions and patterns.
