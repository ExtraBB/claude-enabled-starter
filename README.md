# Claude enabled starter

A full starter project set up for an AI assisted workflow with Linear. 

## Table of Contents

- [Quick Start](#quick-start)
- [Prerequisites](#prerequisites)
- [Development Scripts](#development-scripts)
- [Detailed Setup](#detailed-setup)
- [Running the Application](#running-the-application)
- [Development Workflow](#development-workflow)
- [Troubleshooting](#troubleshooting)
- [Architecture Overview](#architecture-overview)
- [Component Documentation](#component-documentation)

## Quick Start

Three commands to get started:

```bash
# 1. Clone and setup
git clone <repository-url>
./setup.sh

# 2. Start MongoDB
docker-compose up -d

# 3. Start development servers
./up.sh
```

Access the application:
- **Frontend**: http://localhost:5173
- **Backend API**: http://localhost:8000
- **API Docs**: http://localhost:8000/docs

## Prerequisites

### Required Tools

Install these tools before setting up the project:

**Node.js and pnpm** (Frontend)
- Node.js 18+ ([download](https://nodejs.org/))
- pnpm 8+ (install via `npm install -g pnpm`)

**Python and uv** (Backend)
- Python 3.11+ ([download](https://www.python.org/downloads/))
- uv ([install guide](https://github.com/astral-sh/uv#installation))

**Docker** (Database)
- Docker Desktop or Docker Engine ([download](https://www.docker.com/products/docker-desktop))
- Docker Compose (included with Docker Desktop)

**Git**
- Git 2.0+ ([download](https://git-scm.com/downloads))

### Optional Tools

**Claude CLI** (Linear workflow automation)
- Required only for `linear-start.sh` and `linear-finish.sh` scripts
- Install: https://github.com/anthropics/claude-code

## Development Scripts

The repository includes several shell scripts to streamline development workflows:

### setup.sh - Initial Development Environment Setup

**Purpose**: One-time setup script that configures your development environment.

**What it does**:
- Checks all prerequisites (Node.js, pnpm, Python, uv, Docker, Docker Compose)
- Installs frontend dependencies via `pnpm install`
- Installs backend dependencies via `uv sync`
- Creates `.env` files from templates (interactive prompts)
- Optionally starts MongoDB container with health verification

**Usage**:
```bash
./setup.sh
```

**Interactive prompts**:
- Asks if you want to start MongoDB immediately
- Waits for MongoDB health check (up to 60 seconds)

**When to use**: Run once after cloning the repository, or after cleaning all dependencies.

### up.sh - Start Development Servers

**Purpose**: Starts all development services (MongoDB, backend, frontend) in a single terminal.

**What it does**:
- Detects whether to use `docker compose` or `docker-compose` command
- Verifies Docker daemon is running
- Starts or checks MongoDB container status with health verification
- Starts backend FastAPI server (`uv run fastapi dev main.py`)
- Starts frontend Vite dev server (`pnpm dev`)
- Tracks all process PIDs for graceful shutdown
- Handles Ctrl+C to stop all services cleanly

**Usage**:
```bash
./up.sh
```

**Access points**:
- Frontend: http://localhost:5173
- Backend API: http://localhost:8000
- API Documentation: http://localhost:8000/docs

**Stopping services**: Press `Ctrl+C` in the terminal. All services will shut down gracefully.

**When to use**: Every time you want to run the application for development. This is the recommended way to start all services.

### linear-start.sh - Implement a Linear issue in a seperate git worktree

**Purpose**: Creates an isolated git worktree for developing a Linear ticket and launches Claude Code with the implementation skill.

**What it does**:
1. Validates ticket ID format and normalizes it
2. Checks prerequisites (git, Claude CLI)
3. Fetches latest changes from origin
4. Determines the default branch automatically
5. Creates a worktree at `../.worktrees/worktree-<ticket-id>/`
6. Copies Claude settings to the worktree
7. Launches Claude Code with `/linear-implement <ticket-id>` skill

**Usage**:
```bash
./linear-start.sh <ticket-id>
```

**Ticket ID formats**:
- Full format: `LIN-123`, `EXT-9` (case-insensitive)
- Number only: `123` (automatically becomes `lin-123`)

**Examples**:
```bash
./linear-start.sh LIN-123    # Full format
./linear-start.sh EXT-9      # Different prefix
./linear-start.sh 123        # Defaults to lin-123
```

**Worktree location**: Creates worktrees in `../.worktrees/worktree-<ticket-id>/` (parallel to the main repository)

**What happens next**: Claude Code launches in plan mode with the Linear ticket context, ready to implement the changes.

**Prerequisites**: Requires Claude CLI to be installed and configured.

### linear-finish.sh - Clean Up After PR Merge

**Purpose**: Removes worktree and branches after a pull request has been merged.

**What it does**:
1. Removes the worktree directory at `../.worktrees/worktree-<ticket-id>/`
2. Deletes the local feature branch (with automatic checkout to default branch if needed)
3. Optionally deletes the remote branch (with `--delete-remote` flag)
4. Optionally marks the Linear issue as Done (interactive prompt)

**Usage**:
```bash
./linear-finish.sh <ticket-id>                # Clean up local only
./linear-finish.sh <ticket-id> --delete-remote # Also delete remote branch
```

**Examples**:
```bash
./linear-finish.sh LIN-123                # Remove worktree and local branch
./linear-finish.sh EXT-9 --delete-remote  # Also delete from origin
```

**Interactive confirmations**:
- Confirms cleanup plan before proceeding
- Asks if you want to mark the Linear issue as Done

**Branch detection**: Automatically finds branches matching patterns:
- `feature/<ticket-id>-*`
- `fix/<ticket-id>-*`

**When to use**: After your pull request has been merged to the main branch.

**View active worktrees**: Run `git worktree list` to see all current worktrees before cleanup.

## Detailed Setup

### Step 1: Clone Repository

```bash
git clone <repository-url> 
```

### Step 2: Install Dependencies

**Option A: Automated Setup (Recommended)**

```bash
./setup.sh
```

This script will:
- Check all prerequisites
- Install frontend and backend dependencies
- Create `.env` files from templates
- Optionally start MongoDB

**Option B: Manual Setup**

```bash
# Frontend dependencies
cd frontend
pnpm install
cd ..

# Backend dependencies
cd backend
uv sync
cd ..
```

### Step 3: Environment Configuration

Environment files control application settings. Each component has its own configuration.

**Frontend Configuration** (`frontend/.env`)

```bash
cp frontend/.env.example frontend/.env
```

Default values work for local development. Edit if needed:
- `VITE_API_URL`: Backend API URL (default: `http://localhost:8000`)
- `VITE_API_VERSION`: API version (default: `v1`)

**Backend Configuration** (`backend/.env`)

```bash
cp backend/.env.example backend/.env
```

Key settings:
- `MONGODB_URL`: MongoDB connection string (default: `mongodb://localhost:27017`)
- `MONGODB_DATABASE`: Database name (default: `rmy_db`)
- `CORS_ORIGINS`: Allowed origins (default includes `http://localhost:5173`)

See `backend/.env.example` for all available options.

### Step 4: MongoDB Setup

**Option A: Docker (Recommended)**

Start MongoDB using Docker Compose:

```bash
docker-compose up -d
```

This starts:
- MongoDB 7.0 on port 27017
- Persistent data storage (survives container restarts)

Optional: Start Mongo Express GUI for database browsing:

```bash
docker-compose --profile gui up -d mongo-express
```

Access at http://localhost:8081

**Option B: Manual Installation**

If you prefer to install MongoDB directly:

1. Install MongoDB 7.0+ from https://www.mongodb.com/try/download/community
2. Start MongoDB service
3. Ensure it's running on `localhost:27017`
4. Update `backend/.env` if using a different connection string

**Verify MongoDB Connection**

```bash
# Check MongoDB is running
docker-compose ps

# Or if installed manually
mongosh --eval "db.runCommand({ ping: 1 })"
```

Backend health check also verifies MongoDB connection:

```bash
curl http://localhost:8000/health
```

### Step 5: Verification

Run quality checks to ensure everything is set up correctly:

```bash
# Frontend checks (linting/formatting)
cd frontend
pnpm check
cd ..

# Backend checks (ruff + type checking)
cd backend
./check.sh
cd ..
```

## Running the Application

### Recommended: Use the up.sh Script

The `up.sh` script starts both frontend and backend in a single terminal:

```bash
./up.sh
```

This runs:
- Frontend dev server on port 5173
- Backend API server on port 8000

Press `Ctrl+C` to stop both servers.

### Alternative: Run Components Individually

**Terminal 1 - Frontend:**

```bash
cd frontend
pnpm dev
```

**Terminal 2 - Backend:**

```bash
cd backend
uv run uvicorn app.main:app --reload --port 8000
```

### Accessing the Application

- **Frontend**: http://localhost:5173
- **Backend API**: http://localhost:8000
- **API Documentation**: http://localhost:8000/docs (Swagger UI)
- **Alternative API Docs**: http://localhost:8000/redoc (ReDoc)
- **Mongo Express** (if enabled): http://localhost:8081

## Development Workflow

### Making Changes

1. **Create a feature branch** (see `CLAUDE.md` for git workflow)

   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make your changes** following component-specific guidelines:
   - Frontend: See `frontend/CLAUDE.md`
   - Backend: See `backend/CLAUDE.md`

3. **Write tests** for new functionality (see Testing section)

4. **Run quality checks** before committing

### Quality Checks

**Critical: Always run these before committing**

```bash
# Frontend
cd frontend
pnpm check  # Runs Biome linting and formatting
cd ..

# Backend
cd backend
./check.sh  # Runs ruff and type checking
cd ..
```

Fix any issues before committing. These checks ensure code quality and consistency.

### Testing

**Frontend Testing**

```bash
cd frontend
pnpm test        # Run tests
pnpm test:watch  # Run tests in watch mode
pnpm coverage    # Generate coverage report
```

**Backend Testing**

```bash
cd backend
uv run pytest                    # Run all tests
uv run pytest tests/unit         # Run unit tests only
uv run pytest tests/integration  # Run integration tests only
uv run pytest --cov             # Generate coverage report
```

**Test Coverage Expectations**
- Write tests for all new features
- Cover happy path and edge cases
- Test error handling and validation
- Aim for comprehensive coverage of business logic

### Hot Reload

Both frontend and backend support hot reload during development:

- **Frontend**: Vite automatically reloads on file changes
- **Backend**: FastAPI with `--reload` flag restarts on Python file changes

No need to manually restart servers while developing.

### Database Management

**View Database Contents**

```bash
# Using Mongo Express GUI
docker-compose --profile gui up -d mongo-express
# Access at http://localhost:8081

# Using mongosh CLI
docker-compose exec mongodb mongosh mydb
```

**Reset Database**

```bash
# Stop and remove containers, including volumes
docker-compose down -v

# Start fresh
docker-compose up -d
```

**Backup Database**

```bash
docker-compose exec mongodb mongodump --out=/data/backup
docker cp my-mongodb:/data/backup ./backup
```

## Troubleshooting

### MongoDB Connection Issues

**Symptom**: Backend fails with "MongoDB connection error"

**Solutions**:

1. Check MongoDB is running:
   ```bash
   docker-compose ps
   ```

2. Verify MongoDB health:
   ```bash
   docker-compose exec mongodb mongosh --eval "db.runCommand({ ping: 1 })"
   ```

3. Check connection string in `backend/.env`:
   ```
   MONGODB_URI=mongodb://localhost:27017
   ```

4. Restart MongoDB:
   ```bash
   docker-compose restart mongodb
   ```

5. Check Docker logs:
   ```bash
   docker-compose logs mongodb
   ```

### Port Conflicts

**Symptom**: "Port already in use" error

**Solutions**:

1. Check what's using the port:
   ```bash
   # macOS/Linux
   lsof -i :5173  # Frontend
   lsof -i :8000  # Backend
   lsof -i :27017 # MongoDB
   ```

2. Stop the conflicting process or change ports:
   - Frontend: Edit `frontend/vite.config.ts` → `server.port`
   - Backend: Use `--port` flag: `uvicorn app.main:app --port 8001`
   - MongoDB: Edit `docker-compose.yml` → `ports` (e.g., `"27018:27017"`)

### Dependency Issues

**Frontend**: "Package not found" or version conflicts

```bash
cd frontend
rm -rf node_modules pnpm-lock.yaml
pnpm install
```

**Backend**: "Module not found" or import errors

```bash
cd backend
rm -rf .venv uv.lock
uv sync
```

### Docker Issues

**Symptom**: "Cannot connect to Docker daemon"

**Solutions**:

1. Start Docker Desktop (macOS/Windows)
2. Or start Docker service (Linux):
   ```bash
   sudo systemctl start docker
   ```

**Symptom**: "Permission denied" errors

```bash
# Add user to docker group (Linux)
sudo usermod -aG docker $USER
# Log out and back in for changes to take effect
```

### Quality Check Failures

**Biome issues** (Frontend):

```bash
cd frontend
pnpm check --write  # Auto-fix formatting issues
```

**Ruff issues** (Backend):

```bash
cd backend
uv run ruff check --fix     # Auto-fix linting issues
uv run ruff format         # Auto-format code
```

### Clean Start

If all else fails, reset everything:

```bash
# Stop services
docker-compose down -v

# Clean dependencies
rm -rf frontend/node_modules frontend/pnpm-lock.yaml
rm -rf backend/.venv backend/uv.lock

# Re-run setup
./setup.sh
docker-compose up -d
./up.sh
```

## Architecture Overview

### Component Structure

```
repo/
├── frontend/          # React + Vite web application
│   ├── src/           # React components and logic
│   ├── .env           # Frontend configuration (git-ignored)
│   └── CLAUDE.md      # Frontend development guidelines
├── backend/           # FastAPI Python API
│   ├── app/           # API routes and business logic
│   ├── tests/         # Backend tests
│   ├── .env           # Backend configuration (git-ignored)
│   └── CLAUDE.md      # Backend development guidelines
└── docker-compose.yml # MongoDB development setup
```

### Technology Stack

**Frontend**
- React 18 with TypeScript
- Vite for build tooling and dev server
- shadcn/ui for UI components
- Biome for linting and formatting

**Backend**
- FastAPI for REST API
- Motor for async MongoDB operations
- Pydantic for data validation
- Ruff for linting and formatting
- pytest for testing

**Database**
- MongoDB 7.0
- Motor (async Python driver)
- Mongo Express for GUI (optional)

### Development Principles

From `CLAUDE.md`:

- **Component Isolation**: Frontend, backend, and data are separate projects
- **Quality First**: Run quality checks before every commit
- **Test Coverage**: Write tests for all new code
- **Consistency**: Double quotes, 100-char lines, spaces for indentation
- **Simplicity**: Avoid over-engineering (YAGNI principle)

### Port Reference

| Service | Port | URL |
|---------|------|-----|
| Frontend Dev Server | 5173 | http://localhost:5173 |
| Backend API | 8000 | http://localhost:8000 |
| MongoDB | 27017 | mongodb://localhost:27017 |
| Mongo Express GUI | 8081 | http://localhost:8081 |

## Component Documentation

- **[Frontend README](frontend/README.md)** - React app setup and development
- **[Backend README](backend/README.md)** - FastAPI setup and MongoDB configuration
- **[CLAUDE.md](CLAUDE.md)** - Git workflow and contribution guidelines

## Additional Resources

- **Component-specific CLAUDE.md files**: Detailed development guidelines for each component
  - Frontend: `frontend/CLAUDE.md`
  - Backend: `backend/CLAUDE.md`

## Getting Help

If you encounter issues not covered here:

1. Check the [Troubleshooting](#troubleshooting) section above
2. Review component-specific READMEs for detailed information
3. Check Docker/MongoDB logs for error details
4. Ensure all prerequisites are correctly installed
5. Try a clean start (see Troubleshooting section)
