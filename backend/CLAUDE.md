# Backend CLAUDE.md

Backend-specific guidance for Claude Code when working in the `backend/` directory.

## Overview

This is the API backend, built with FastAPI and Python 3.14. Currently in early development stage.

## Technology Stack

- **Python**: 3.14+
- **Framework**: FastAPI with standard extensions
- **Package Manager**: uv
- **Type Checking**: ty
- **Linting/Formatting**: ruff
- **Dependency Management**: pyproject.toml with dependency groups

## Development Commands

All commands should be run from the `backend/` directory:

```bash
# Install dependencies
uv sync

# Run quality checks (REQUIRED before commits)
./check.sh

# Run individual tools
uv run ruff format    # Format code
uv run ruff check     # Lint code
uv run ty check       # Type check

# Run the application (when implemented)
uv run fastapi dev main.py
```

## Code Quality Standards

### Ruff Configuration

- **Line length**: 100 characters
- **Quote style**: Double quotes
- **Indentation**: Tabs (matching frontend Biome config)
- **Import sorting**: Enabled (isort rules)
- **Enabled linters**:
  - pycodestyle (E, W)
  - pyflakes (F)
  - isort (I)
  - pep8-naming (N)
  - pyupgrade (UP)
  - flake8-bugbear (B)
  - flake8-comprehensions (C4)
  - flake8-simplify (SIM)

### Type Checking with ty

- All code should be properly typed
- Use Python 3.14 type hints
- Avoid `Any` types where possible
- Type check passes before commits

### Before Committing

**CRITICAL**: Always run `./check.sh` before committing any backend code. This ensures:
1. Code is properly formatted
2. No linting violations
3. Type checking passes

## Code Organization

When the backend grows, follow this structure:

```
backend/
├── main.py              # FastAPI app entry point
├── api/                 # API routes and endpoints
│   ├── routes/         # Route handlers
│   └── deps.py         # Dependency injection
├── core/               # Core functionality
│   ├── config.py       # Configuration
│   └── security.py     # Security utilities
├── models/             # Data models
│   ├── domain/         # Domain models
│   └── schemas.py      # Pydantic schemas
├── services/           # Business logic
├── db/                 # Database layer
│   ├── repositories/   # Data access
│   └── migrations/     # Database migrations
└── tests/              # Test files
    ├── unit/
    ├── integration/
    └── conftest.py
```

## Coding Conventions

### Naming

- **Functions/variables**: `snake_case`
- **Classes**: `PascalCase`
- **Constants**: `UPPER_SNAKE_CASE`
- **Private members**: Leading underscore `_private`
- **Type variables**: Single capital letter or PascalCase (e.g., `T`, `ModelT`)

### FastAPI Patterns

```python
# Route handlers should be async when possible
@router.get("/items/{item_id}")
async def get_item(item_id: str) -> ItemSchema:
	"""Get a single item by ID."""
	return await item_service.get_by_id(item_id)

# Use Pydantic models for request/response
class ItemCreate(BaseModel):
	"""Schema for creating a item."""
	title: str

# Dependency injection for reusable logic
async def get_current_user(token: str = Depends(oauth2_scheme)) -> User:
	"""Dependency to get the current authenticated user."""
	...
```

### Error Handling

```python
from fastapi import HTTPException, status

# Use FastAPI HTTPException for API errors
if not item:
	raise HTTPException(
		status_code=status.HTTP_404_NOT_FOUND,
		detail="item not found"
	)

# Custom exception classes for domain logic
class ItemNotFoundError(Exception):
	"""Raised when a item cannot be found."""
	pass
```

### Type Hints

```python
# Use modern Python 3.14 syntax
def process_items(items: list[item]) -> dict[str, Item]:
	"""Process items and return a mapping."""
	return {r.id: r for r in items}

# Use Optional for nullable values (or X | None)
def find_item(item_id: str) -> Item | None:
	"""Find a item by ID, returns None if not found."""
	...

# Type async functions properly
async def fetch_data() -> list[dict[str, Any]]:
	"""Fetch data asynchronously."""
	...
```

## Testing

When tests are added:

```bash
# Run tests
uv run pytest

# Run with coverage
uv run pytest --cov=. --cov-report=term-missing

# Run specific test file
uv run pytest tests/unit/test_items.py
```

## Important Notes

- **Quality checks are mandatory**: Never commit without running `./check.sh`
- **Type hints required**: All functions should have proper type annotations
- **FastAPI async**: Prefer async/await for I/O operations
- **Dependency injection**: Use FastAPI's dependency system for shared logic
- **Error handling**: Use appropriate HTTP status codes and clear error messages
- **Documentation**: FastAPI auto-generates docs from docstrings - keep them accurate
- **Security**: Follow FastAPI security best practices for authentication/authorization
