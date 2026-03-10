# Windows PowerShell script to stop the Kanban app
# Usage: .\scripts\stop.ps1

Write-Host "Kanban App - Stop Script (Windows)" -ForegroundColor Cyan
Write-Host ""

# Check if container exists
$container = docker ps -a --filter "name=kanban-app" --format "{{.ID}}" 2>$null
if (-not $container) {
    Write-Host "Container not found" -ForegroundColor Yellow
    exit 0
}

# Check if running
$running = docker ps --filter "name=kanban-app" --format "{{.ID}}" 2>$null
if ($running) {
    Write-Host "Stopping container..." -ForegroundColor Yellow
    docker stop kanban-app -t 10 2>$null
}

# Remove
Write-Host "Removing container..." -ForegroundColor Yellow
docker rm kanban-app 2>$null

Write-Host "Container stopped and removed" -ForegroundColor Green
Write-Host ""
Write-Host "Start with: .\scripts\start.ps1" -ForegroundColor Gray
