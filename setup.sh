#!/usr/bin/env bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== Database Development Setup ===${NC}\n"

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to check version
check_version() {
    local cmd=$1
    local version_cmd=$2
    local name=$3

    if command_exists "$cmd"; then
        local version=$($version_cmd 2>&1 | head -n 1)
        echo -e "${GREEN}✓${NC} $name: $version"
        return 0
    else
        echo -e "${RED}✗${NC} $name: not found"
        return 1
    fi
}

# Check prerequisites
echo -e "${YELLOW}Checking prerequisites...${NC}\n"

all_deps_ok=true

check_version "node" "node --version" "Node.js" || all_deps_ok=false
check_version "pnpm" "pnpm --version" "pnpm" || all_deps_ok=false
check_version "python3" "python3 --version" "Python" || all_deps_ok=false
check_version "uv" "uv --version" "uv" || all_deps_ok=false
check_version "docker" "docker --version" "Docker" || all_deps_ok=false

# Check for docker compose (plugin) or docker-compose (standalone)
if docker compose version >/dev/null 2>&1; then
    DOCKER_COMPOSE="docker compose"
    version=$(docker compose version 2>&1 | head -n 1)
    echo -e "${GREEN}✓${NC} Docker Compose: $version"
elif command_exists "docker-compose"; then
    DOCKER_COMPOSE="docker-compose"
    version=$(docker-compose --version 2>&1 | head -n 1)
    echo -e "${GREEN}✓${NC} Docker Compose (legacy): $version"
else
    echo -e "${RED}✗${NC} Docker Compose: not found"
    all_deps_ok=false
fi

echo ""

if [ "$all_deps_ok" = false ]; then
    echo -e "${RED}Missing required dependencies. Please install them first.${NC}"
    echo -e "See README.md for installation instructions."
    exit 1
fi

# Install frontend dependencies
echo -e "${YELLOW}Installing frontend dependencies...${NC}"
cd frontend
pnpm install
cd ..
echo -e "${GREEN}✓${NC} Frontend dependencies installed\n"

# Install backend dependencies
echo -e "${YELLOW}Installing backend dependencies...${NC}"
cd backend
uv sync
cd ..
echo -e "${GREEN}✓${NC} Backend dependencies installed\n"

# Setup environment files
echo -e "${YELLOW}Setting up environment files...${NC}\n"

setup_env_file() {
    local example_file=$1
    local env_file=$2
    local component=$3

    if [ -f "$env_file" ]; then
        echo -e "${BLUE}ℹ${NC} $component .env file already exists, skipping..."
    else
        echo -e "${YELLOW}→${NC} Creating $component .env file from template..."
        cp "$example_file" "$env_file"
        echo -e "${GREEN}✓${NC} Created $env_file"
    fi
}

setup_env_file "frontend/.env.example" "frontend/.env" "Frontend"
setup_env_file "backend/.env.example" "backend/.env" "Backend"

echo ""

# MongoDB setup
echo -e "${YELLOW}MongoDB Setup${NC}\n"

# Check if running interactively
if [ -t 0 ]; then
    read -p "Would you like to start MongoDB via Docker now? (y/n) " start_mongo
else
    echo "Non-interactive mode detected, skipping MongoDB auto-start"
    start_mongo="n"
fi

if [ "$start_mongo" = "y" ] || [ "$start_mongo" = "Y" ]; then
    echo -e "${YELLOW}Starting MongoDB...${NC}"
    $DOCKER_COMPOSE up -d mongodb

    echo -e "${YELLOW}Waiting for MongoDB to be ready...${NC}"
    max_attempts=30
    attempt=0
    while [ $attempt -lt $max_attempts ]; do
        if $DOCKER_COMPOSE ps mongodb 2>/dev/null | grep -q "healthy"; then
            echo -e "${GREEN}✓${NC} MongoDB is running and healthy\n"
            break
        fi
        attempt=$((attempt + 1))
        sleep 2
    done

    if [ $attempt -eq $max_attempts ]; then
        echo -e "${YELLOW}⚠${NC} MongoDB may still be starting. Check with: $DOCKER_COMPOSE ps\n"
    fi
else
    echo -e "${BLUE}ℹ${NC} Skipped MongoDB startup. Start it later with: $DOCKER_COMPOSE up -d\n"
fi

# Success message
echo -e "${GREEN}=== Setup Complete! ===${NC}\n"
echo "Next steps:"
echo "  1. Start MongoDB (if not already running): $DOCKER_COMPOSE up -d"
echo "  2. Start the development servers: ./up.sh"
echo "  3. Access the application:"
echo "     - Frontend: http://localhost:5173"
echo "     - Backend API: http://localhost:8000"
echo "     - API Docs: http://localhost:8000/docs"
echo ""
echo "Optional: Start Mongo Express GUI for database browsing:"
echo "  $DOCKER_COMPOSE --profile gui up -d mongo-express"
echo "  Access at: http://localhost:8081"
echo ""
echo "See README.md for more details."
