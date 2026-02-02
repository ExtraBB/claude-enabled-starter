#!/usr/bin/env bash
set -e

# Colors for output
BLUE='\033[0;34m'
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Detect Docker Compose command
if docker compose version >/dev/null 2>&1; then
    DOCKER_COMPOSE="docker compose"
elif command -v docker-compose >/dev/null 2>&1; then
    DOCKER_COMPOSE="docker-compose"
else
    echo -e "${RED}Error: Docker Compose not found. Please install Docker Compose first.${NC}"
    exit 1
fi

# Verify Docker daemon is running
if ! docker info >/dev/null 2>&1; then
    echo -e "${RED}Error: Docker daemon is not running. Please start Docker first.${NC}"
    exit 1
fi

# Track background processes
BACKEND_PID=""
FRONTEND_PID=""
DOCKER_STARTED_BY_SCRIPT=false

# Cleanup function to stop all services
cleanup() {
  echo -e "\n${BLUE}Shutting down services...${NC}"

  # Stop Docker first (if we started it)
  if [ "$DOCKER_STARTED_BY_SCRIPT" = true ]; then
    echo -e "${RED}Stopping Docker services...${NC}"
    $DOCKER_COMPOSE down --timeout 10 2>/dev/null || true
  fi

  # Stop frontend
  if [ -n "$FRONTEND_PID" ]; then
    echo -e "${RED}Stopping frontend (PID: $FRONTEND_PID)${NC}"
    kill -TERM "$FRONTEND_PID" 2>/dev/null || true
  fi

  # Stop backend
  if [ -n "$BACKEND_PID" ]; then
    echo -e "${RED}Stopping backend (PID: $BACKEND_PID)${NC}"
    kill -TERM "$BACKEND_PID" 2>/dev/null || true
  fi

  exit 0
}

# Set up trap to cleanup on exit
trap cleanup SIGINT SIGTERM EXIT

echo -e "${GREEN}Starting App...${NC}\n"

# Start MongoDB
echo -e "${BLUE}Starting MongoDB...${NC}"

# Check if MongoDB is already running
if $DOCKER_COMPOSE ps mongodb 2>/dev/null | grep -q "Up"; then
    echo -e "${GREEN}MongoDB already running${NC}"
    DOCKER_STARTED_BY_SCRIPT=false
else
    # Start MongoDB container
    if ! $DOCKER_COMPOSE up -d mongodb 2>&1; then
        echo -e "${RED}Error: Failed to start MongoDB. Check logs with: $DOCKER_COMPOSE logs mongodb${NC}"
        exit 1
    fi
    DOCKER_STARTED_BY_SCRIPT=true

    # Wait for health check with timeout
    echo -e "${BLUE}Waiting for MongoDB to be healthy...${NC}"
    max_attempts=30  # 30 * 2 seconds = 60 second timeout
    attempt=0

    while [ $attempt -lt $max_attempts ]; do
        if $DOCKER_COMPOSE ps mongodb 2>/dev/null | grep -q "healthy"; then
            echo -e "${GREEN}MongoDB is ready${NC}"
            break
        fi
        attempt=$((attempt + 1))
        sleep 2
    done

    if [ $attempt -eq $max_attempts ]; then
        echo -e "${RED}Error: MongoDB failed to become healthy after 60 seconds${NC}"
        echo -e "${RED}Check logs with: $DOCKER_COMPOSE logs mongodb${NC}"
        cleanup
        exit 1
    fi
fi

echo ""

# Start backend
echo -e "${BLUE}Starting backend...${NC}"
cd backend
uv run fastapi dev main.py &
BACKEND_PID=$!
cd ..

# Wait a moment for backend to start
sleep 2

# Start frontend
echo -e "${BLUE}Starting frontend...${NC}"
cd frontend
pnpm dev &
FRONTEND_PID=$!
cd ..

echo -e "\n${GREEN}All services started!${NC}"
echo -e "${BLUE}Backend PID: $BACKEND_PID${NC}"
echo -e "${BLUE}Frontend PID: $FRONTEND_PID${NC}"
echo -e "${BLUE}MongoDB: Running (Docker)${NC}"
echo -e "\n${BLUE}Access points:${NC}"
echo -e "  Frontend: http://localhost:5173"
echo -e "  Backend API: http://localhost:8000"
echo -e "  API Docs: http://localhost:8000/docs"
echo -e "\n${BLUE}Optional: Start Mongo Express GUI${NC}"
echo -e "  $DOCKER_COMPOSE --profile gui up -d mongo-express"
echo -e "  Access at: http://localhost:8081"
echo -e "\n${BLUE}Press Ctrl+C to stop all services${NC}\n"

# Wait for all background processes
wait
