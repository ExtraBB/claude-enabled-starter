#!/usr/bin/env bash
# Quality check script for backend
set -e

echo "Running ruff linter and formatter..."
uv run ruff format
uv run ruff check

echo "Running type checker (ty)..."
uv run ty check

echo "✓ All quality checks passed!"
