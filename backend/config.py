"""Configuration module - loads environment variables."""

import os
from dotenv import load_dotenv

# Load .env from project root
load_dotenv(dotenv_path="../../.env")

# Database
DATABASE_URL = os.getenv("DATABASE_URL", "sqlite:///./kanban.db")

# JWT
JWT_SECRET = os.getenv("JWT_SECRET", "dev-secret-key")
JWT_ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 30 * 24  # 30 days for demo

# API Keys
OPENROUTER_API_KEY = os.getenv("OPENROUTER_API_KEY", "")
OPENROUTER_MODEL = "openai/gpt-oss-120b"

# Debug
DEBUG = os.getenv("DEBUG", "False").lower() == "true"
