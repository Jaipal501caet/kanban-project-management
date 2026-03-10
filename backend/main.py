"""FastAPI application for Kanban board."""

from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from fastapi.responses import FileResponse, JSONResponse
from fastapi.security import HTTPBearer
import os
from pathlib import Path
from auth import (
    authenticate_user,
    create_access_token,
    decode_token,
    Token,
    LoginRequest,
    TokenData,
)

app = FastAPI(title="Kanban API", version="0.1.0")
security = HTTPBearer()

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# Dependency to get current user from token
async def get_current_user(credentials = Depends(security)) -> TokenData:
    """Get current user from Bearer token."""
    token = credentials.credentials
    token_data = decode_token(token)
    
    if token_data is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired token",
            headers={"WWW-Authenticate": "Bearer"},
        )
    
    return token_data


# Health check endpoint
@app.get("/api/health")
async def health_check():
    """Health check endpoint."""
    return {"status": "ok", "message": "Kanban API is running"}


# Login endpoint
@app.post("/api/login", response_model=Token)
async def login(credentials: LoginRequest):
    """
    Login endpoint. Returns JWT token for valid credentials.
    Hardcoded credentials for MVP: username='user', password='password'
    """
    if not authenticate_user(credentials.username, credentials.password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid username or password",
        )
    
    access_token = create_access_token(credentials.username)
    return {"access_token": access_token, "token_type": "bearer"}


# Kanban endpoint - protected
@app.get("/api/kanban")
async def get_kanban(current_user: TokenData = Depends(get_current_user)):
    """Get kanban board data for authenticated user."""
    return {
        "username": current_user.username,
        "message": "Kanban data endpoint",
        "status": "ready for Part 5",
    }

# Setup paths
backend_dir = Path(__file__).parent
frontend_dir = backend_dir / "frontend_build"

# Check frontend directory exists
if frontend_dir.exists():
    # Mount _next directory for static assets
    next_dir = frontend_dir / "_next"
    if next_dir.exists():
        app.mount("/_next", StaticFiles(directory=next_dir), name="nextjs-assets")
    
    # Mount public-like assets at root
    index_file = frontend_dir / "index.html"
    
    @app.get("/")
    async def serve_root():
        """Serve root with index.html."""
        if index_file.exists():
            return FileResponse(index_file, media_type="text/html")
        return JSONResponse({"error": "Frontend not found"}, status_code=404)
    
    @app.get("/{path_name:path}")
    async def serve_spa(path_name: str):
        """Serve SPA routes - fallback to index.html for client-side routing."""
        # Don't intercept API routes
        if path_name.startswith("api/"):
            return JSONResponse({"error": "Not found"}, status_code=404)
        
        # Check if file exists directly
        file_path = frontend_dir / path_name
        if file_path.exists() and file_path.is_file():
            return FileResponse(file_path)
        
        # Try with .html extension
        html_path = frontend_dir / f"{path_name}.html"
        if html_path.exists() and html_path.is_file():
            return FileResponse(html_path, media_type="text/html")
        
        # Fallback to index.html for SPA routing
        if index_file.exists():
            return FileResponse(index_file, media_type="text/html")
        
        return JSONResponse({"error": "Not found"}, status_code=404)
else:
    # Fallback if frontend not found
    @app.get("/")
    async def serve_root():
        return JSONResponse({
            "message": "Kanban App",
            "api": "/api/health", 
            "status": "Frontend files not found - building..."
        })

