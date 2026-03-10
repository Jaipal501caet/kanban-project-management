#!/bin/bash

# Mac/Linux Bash script to stop the Kanban app
# Usage: bash scripts/stop.sh or ./scripts/stop.sh

set -e

echo "================================"
echo "Kanban App - Stop Script"
echo "Platform: Mac/Linux (Bash)"
echo "================================"
echo ""

# Check if Docker is installed
echo "Checking Docker installation..."
if ! command -v docker &> /dev/null; then
    echo "✗ Docker not found"
    exit 1
fi
echo "✓ Docker found"

# Check if container exists
echo "Checking for container..."
CONTAINER_ID=$(docker ps -a --filter "name=kanban-app" --format "{{.ID}}" | head -n 1)

if [ -z "$CONTAINER_ID" ]; then
    echo "⚠ Container 'kanban-app' not found"
    echo ""
    echo "Nothing to stop."
    exit 0
fi

# Check if container is running
RUNNING_ID=$(docker ps --filter "name=kanban-app" --format "{{.ID}}" | head -n 1)

if [ -n "$RUNNING_ID" ]; then
    echo "✓ Container is running"
    
    # Stop container
    echo ""
    echo "Stopping container..."
    docker stop kanban-app -t 10
    if [ $? -eq 0 ]; then
        echo "✓ Container stopped"
    else
        echo "⚠ Error stopping container"
    fi
else
    echo "Container exists but is not running"
fi

# Remove container
echo "Removing container..."
docker rm kanban-app
if [ $? -eq 0 ]; then
    echo "✓ Container removed"
else
    echo "⚠ Error removing container"
fi

echo ""
echo "================================"
echo "✓ Kanban app stopped successfully!"
echo "================================"
echo ""
echo "To start the app again, run:"
echo "  ./scripts/start.sh"
echo ""
