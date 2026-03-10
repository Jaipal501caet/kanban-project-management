# Multi-stage build: Frontend + Backend
FROM node:20-alpine AS frontend-builder

WORKDIR /app/frontend
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci
COPY frontend/ .
RUN npm run build

# Backend stage
FROM python:3.11-slim

WORKDIR /app

# Install uv
RUN pip install --no-cache-dir uv

# Copy backend files
COPY backend/ ./backend/

# Install Python dependencies using uv
WORKDIR /app/backend
RUN uv sync

# Copy built frontend from frontend-builder
COPY --from=frontend-builder /app/frontend/out /app/backend/frontend_build

# Expose port
EXPOSE 8000

# Run FastAPI app
CMD ["uv", "run", "uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
