#!/bin/bash

# Mac/Linux Bash script to start the Kanban app
# Usage: bash scripts/start.sh or ./scripts/start.sh

set -e

echo "================================"
echo "Kanban App - Start Script"
echo "Platform: Mac/Linux (Bash)"
echo "================================"
echo ""

# Parse arguments
NO_BUILD=false
while [[ $# -gt 0 ]]; do
    case $1 in
        --no-build)
            NO_BUILD=true
            shift
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: ./scripts/start.sh [--no-build]"
            exit 1
            ;;
    esac
done

# Check if Docker is installed
echo "Checking Docker installation..."
if ! command -v docker &> /dev/null; then
    echo "✗ Docker not found. Please install Docker and try again."
    exit 1
fi
DOCKER_VERSION=$(docker --version)
echo "✓ Docker found: $DOCKER_VERSION"

# Check if Docker daemon is running
echo "Checking Docker daemon..."
if ! docker ps &> /dev/null; then
    echo "✗ Docker daemon is not running. Please start Docker and try again."
    exit 1
fi
echo "✓ Docker daemon is running"

# Check if .env file exists
echo "Checking .env file..."
if [ ! -f .env ]; then
    echo "✗ .env file not found. Please create .env with OPENROUTER_API_KEY"
    exit 1
fi
echo "✓ .env file found"

# Stop existing container (if any)
echo ""
echo "Checking for existing container..."
if docker ps -a --filter "name=kanban-app" --format "{{.ID}}" | grep -q .; then
    echo "Stopping existing container..."
    docker stop kanban-app -t 5 > /dev/null 2>&1 || true
    docker rm kanban-app > /dev/null 2>&1 || true
    echo "✓ Existing container removed"
fi

# Build image (unless --no-build flag is set)
if [ "$NO_BUILD" != "true" ]; then
    echo ""
    echo "Building Docker image..."
    docker build -t kanban-app:latest .
    if [ $? -ne 0 ]; then
        echo "✗ Docker build failed"
        exit 1
    fi
    echo "✓ Docker image built successfully"
fi

# Start container
echo ""
echo "Starting Docker container..."
docker-compose up -d
if [ $? -ne 0 ]; then
    echo "✗ Failed to start container"
    exit 1
fi

# Wait for container to be ready
echo ""
echo "Waiting for application to start..."
sleep 3

# Check if container is running
CONTAINER_STATUS=$(docker ps --filter "name=kanban-app" --format "{{.Status}}" | head -n 1)
if [ -n "$CONTAINER_STATUS" ]; then
    echo "✓ Container is running"
else
    echo "✗ Container failed to start. Check logs:"
    docker logs kanban-app
    exit 1
fi

# Test health endpoint
echo ""
echo "Testing API health endpoint..."
if python3 -c "import urllib.request as r; resp = r.urlopen('http://localhost:8000/api/health'); print(resp.read().decode())" 2> /dev/null; then
    echo "✓ API is responding"
else
    echo "⚠ Could not reach API (may still be starting)"
fi

echo ""
echo "================================"
echo "✓ Kanban app started successfully!"
echo "================================"
echo ""
echo "Access the app at: http://localhost:8000"
echo ""
echo "To stop the app, run:"
echo "  ./scripts/stop.sh"
echo ""
echo "To view logs, run:"
echo "  docker logs -f kanban-app"
echo ""
