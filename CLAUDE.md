# CLAUDE.md

Global guidance for Claude Code when working in this repository.

## Repository Overview

- **frontend/** - React + Vite web application
- **backend/** - FastAPI Python application

## Component-Specific Documentation

For detailed guidance, refer to the appropriate CLAUDE.md file:

- **`frontend/CLAUDE.md`** - React development, component architecture, shadcn/ui usage
- **`backend/CLAUDE.md`** - FastAPI patterns, Python conventions, type checking

## Global Rules

### Testing Requirements

**CRITICAL**: Write tests for all new code:

- **Frontend**: Write component tests and unit tests for new features
- **Backend**: Write unit tests and integration tests for new endpoints and business logic
- **Coverage**: Aim for comprehensive test coverage of new functionality
- **Test-Driven Development**: Consider writing tests before implementation when appropriate

Tests should cover:
- Happy path scenarios
- Edge cases and error conditions
- Input validation
- Business logic correctness

### Quality Checks Before Commits

**CRITICAL**: Always run quality checks before committing changes:

- **Frontend**: `cd frontend && pnpm check` (Biome linting/formatting)
- **Backend**: `cd backend && ./check.sh` (ruff + ty)

### Code Style Consistency

Both frontend and backend use consistent formatting:
- **Indentation**: spaces
- **Quotes**: Double quotes
- **Line length**: 100 characters

### File Organization

- Keep components isolated (frontend, backend, data are separate projects)
- Each component has its own dependencies and tooling
- Don't mix concerns across boundaries

### Development Workflow

1. Read the component-specific CLAUDE.md for detailed guidance
2. Make changes following component conventions
3. Run quality checks before committing
4. Keep commits focused and well-described