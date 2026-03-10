# Windows PowerShell script to start the Kanban app
# Usage: .\scripts\start.ps1

param([switch]$NoBuild = $false)

Write-Host "Kanban App - Start Script (Windows)" -ForegroundColor Cyan
Write-Host ""

# Check Docker
Write-Host "Checking Docker..." -ForegroundColor Yellow
if (-not (Test-Path env:\DOCKER_HOST)) {
    try {
        $null = docker ps
        Write-Host "Docker is available" -ForegroundColor Green
    }
    catch {
        Write-Host "Docker not found or not running" -ForegroundColor Red
        exit 1
    }
}

# Check .env
if (-not (Test-Path ".\.env")) {
    Write-Host ".env file not found" -ForegroundColor Red
    exit 1
}

# Stop existing container
$existing = docker ps -a --filter "name=kanban-app" --format "{{.ID}}" 2>$null
if ($existing) {
    Write-Host "Stopping existing container..." -ForegroundColor Yellow
    docker stop kanban-app -t 5 2>$null
    docker rm kanban-app 2>$null
}

# Build (unless -NoBuild)
if (-not $NoBuild) {
    Write-Host "Building Docker image..." -ForegroundColor Cyan
    docker build -t kanban-app:latest .
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Build failed" -ForegroundColor Red
        exit 1
    }
}

# Start
Write-Host "Starting container..." -ForegroundColor Cyan
docker-compose up -d
Start-Sleep -Seconds 5

# Check
$running = docker ps --filter "name=kanban-app" --format "{{.ID}}"
if ($running) {
    Write-Host "Container started successfully" -ForegroundColor Green
    Write-Host ""
    Write-Host "Access at: http://localhost:8000" -ForegroundColor Cyan
    Write-Host "Stop with: .\scripts\stop.ps1" -ForegroundColor Gray
}
else {
    Write-Host "Container failed to start" -ForegroundColor Red
    docker logs kanban-app
    exit 1
}
