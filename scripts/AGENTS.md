# Scripts - Start & Stop Server

## Overview

This directory contains platform-specific scripts to start and stop the Dockerized Kanban app. Scripts handle Docker image building, container startup, and cleanup for local development.

## Platform Coverage

- **Windows**: PowerShell (.ps1 files)
- **Mac/Linux**: Bash (.sh files)

## Scripts

### start.ps1 (Windows PowerShell)

**Purpose**: Build Docker image and start the container

**Behavior**:
1. Check if Docker is installed
2. Build Docker image with tag `kanban-app:latest`
3. Stop any existing container named `kanban-app` (cleanup)
4. Start new container with:
   - Port mapping: `8000:8000` (backend)
   - Volume mount: Project root to `/app` in container
   - .env file: Mounted for OPENROUTER_API_KEY
   - Auto-restart: `unless-stopped`
5. Display container status and access URL

**Usage**:
```powershell
.\scripts\start.ps1
```

**Expected Output**:
```
Building Docker image...
[Build output...]
Starting container 'kanban-app'...
Container started successfully!
Access the app at: http://localhost:8000
```

### start.sh (Mac/Linux Bash)

**Purpose**: Build Docker image and start the container (same as Windows)

**Behavior**: 
- Identical to start.ps1 but in bash
- Uses `docker` commands directly
- Checks for bash availability

**Usage**:
```bash
bash scripts/start.sh
# or
./scripts/start.sh  # if executable
```

### stop.ps1 (Windows PowerShell)

**Purpose**: Stop and remove the running container

**Behavior**:
1. Check if container `kanban-app` is running
2. Stop the container (gracefully)
3. Remove the container
4. Confirm cleanup complete

**Usage**:
```powershell
.\scripts\stop.ps1
```

**Expected Output**:
```
Stopping container 'kanban-app'...
Container stopped and removed.
```

### stop.sh (Mac/Linux Bash)

**Purpose**: Stop and remove the running container (same as Windows)

**Behavior**:
- Identical to stop.ps1 but in bash

**Usage**:
```bash
bash scripts/stop.sh
# or
./scripts/stop.sh  # if executable
```

## Requirements

### Before Running Scripts

1. **Docker Desktop** installed and running
   - Windows: Docker Desktop for Windows
   - Mac: Docker Desktop for Mac
   - Linux: Docker Engine

2. **.env file** in project root with:
   ```
   OPENROUTER_API_KEY=your-actual-key
   ```

3. **Proper Permissions**
   - Windows: PowerShell execution policy allows script execution
   - Mac/Linux: Make script executable: `chmod +x scripts/start.sh scripts/stop.sh`

### Docker Requirements

- Docker image builds successfully (see Dockerfile)
- ~2GB disk space for image and container
- Port 8000 available (or modify port mapping in scripts)

## Script Logic Flow

### Start Flow
```
Check Docker installed
  ↓
Build image (kanban-app:latest)
  ↓
Stop existing container (if any)
  ↓
Start new container
  ├─ Mount volumes
  ├─ Map ports
  ├─ Load .env
  ├─ Set auto-restart
  ↓
Display success message with URL
```

### Stop Flow
```
Check if container running
  ↓
Stop container (SIGTERM)
  ↓
Remove container
  ↓
Display success message
```

## Troubleshooting

### Script Won't Run (Windows)
```powershell
# If execution policy blocks script:
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Script Won't Run (Mac/Linux)
```bash
# Make script executable:
chmod +x scripts/start.sh scripts/stop.sh
```

### Docker Not Found
- Ensure Docker Desktop is installed and running
- Check Docker daemon: `docker ps`

### Port 8000 Already in Use
- Modify port mapping in script: Change `8000:8000` to `8001:8000` (example)
- Or stop the other process using port 8000

### Container Fails to Start
- Check logs: `docker logs kanban-app`
- Verify .env file exists and has OPENROUTER_API_KEY
- Ensure Docker image built successfully: `docker images | grep kanban-app`

## Development Workflow

1. **First Time**:
   ```powershell
   .\scripts\start.ps1    # Builds image + starts container
   ```

2. **Code Changes** (backend):
   - Edit Python code
   - Run `.\scripts\start.ps1` again (rebuilds image with new code)

3. **Code Changes** (frontend):
   - Edit NextJS code
   - Frontend is built as part of Docker build
   - Run `.\scripts\start.ps1` again

4. **Stop Development**:
   ```powershell
   .\scripts\stop.ps1     # Cleans up container
   ```

## Upcoming Enhancements

- [ ] Automated logs streaming to terminal
- [ ] Health check monitoring (auto-restart on failure)
- [ ] Rebuild vs. restart options (faster iteration)
- [ ] Environment variable validation before startup
- [ ] Database backup/restore helpers
- [ ] Development vs. production config options