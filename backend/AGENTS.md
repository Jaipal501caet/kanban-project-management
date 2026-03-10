# Backend - FastAPI Server

## Overview

This is a Python FastAPI backend server for the Project Management Kanban app. It handles:
- User authentication (JWT tokens with hardcoded credentials for MVP)
- API endpoints for Kanban board CRUD operations
- SQLite database with auto-schema creation
- Static file serving for the built NextJS frontend
- AI/OpenRouter integration for chat and structured outputs

## Architecture

### Tech Stack
- **Framework**: FastAPI (latest, async)
- **Database**: SQLite with SQLAlchemy ORM
- **Package Manager**: uv (Python package management)
- **API Auth**: JWT tokens (httpOnly cookies)
- **AI Integration**: OpenRouter API client (openai/gpt-oss-120b model)
- **CORS**: Enabled for frontend requests
- **File Serving**: Static file serving for NextJS build artifacts

### Project Structure

```
backend/
├── main.py                 # FastAPI app, routes, middleware
├── models.py              # SQLAlchemy models (User, Board, Column, Card)
├── schemas.py             # Pydantic schemas (request/response models)
├── database.py            # Database connection, session management, auto-init
├── auth.py                # JWT token creation, validation, hardcoded user check
├── ai.py                  # OpenRouter client, structured output validation
├── config.py              # Configuration (DB path, API keys from .env)
├── requirements.txt       # Python dependencies (or pyproject.toml with uv)
└── __init__.py           # Package initialization
```

## Database Schema

### Tables

**users**
- `id` (INTEGER, PK)
- `username` (STRING, UNIQUE)
- `password_hash` (STRING) - Note: Hardcoded for MVP, not production hashing
- `created_at` (DATETIME)

**boards**
- `id` (INTEGER, PK)
- `user_id` (INTEGER, FK → users.id)
- `name` (STRING)
- `created_at` (DATETIME)
- `updated_at` (DATETIME)

**columns**
- `id` (INTEGER, PK)
- `board_id` (INTEGER, FK → boards.id)
- `name` (STRING)
- `position` (INTEGER)
- `created_at` (DATETIME)
- `updated_at` (DATETIME)

**cards**
- `id` (INTEGER, PK)
- `column_id` (INTEGER, FK → columns.id)
- `title` (STRING)
- `description` (TEXT, nullable)
- `position` (INTEGER)
- `created_at` (DATETIME)
- `updated_at` (DATETIME)

**Relationships**:
- User → Boards (1-to-many, cascade delete)
- Board → Columns (1-to-many, cascade delete)
- Column → Cards (1-to-many, cascade delete)

## API Endpoints

### Authentication
- `POST /api/login` - Login with username/password, returns JWT token
- `POST /api/logout` - Clear session
- `GET /api/me` - Get current user info

### Boards
- `GET /api/boards` - Get user's board(s)
- `GET /api/boards/{board_id}` - Full board with columns and cards
- `PUT /api/boards/{board_id}` - Update board name

### Columns
- `PUT /api/boards/{board_id}/columns/{column_id}` - Rename column

### Cards
- `POST /api/boards/{board_id}/cards` - Create card in a column
- `PUT /api/boards/{board_id}/cards/{card_id}` - Update card (title, description)
- `DELETE /api/boards/{board_id}/cards/{card_id}` - Delete card
- `POST /api/boards/{board_id}/cards/{card_id}/move` - Move card to column/position

### AI/Chat
- `POST /api/ai/test` - Simple test endpoint ("What is 2+2?")
- `POST /api/chat` - Chat with context of board + conversation history
  - Request: `{ user_id, board_id, question, history }`
  - Response: `{ response: string, board_updates: {...} }`

### Health
- `GET /api/health` - Simple health check, returns `{"status": "ok"}`

## Configuration

### Environment Variables (from .env in project root)

```
DATABASE_URL=sqlite:///./kanban.db
OPENROUTER_API_KEY=<your-key>
JWT_SECRET=<generated-or-hardcoded>
DEBUG=True  # For development
```

### Database Initialization
- Database automatically created on first startup if it doesn't exist
- Schema auto-generated from SQLAlchemy models
- Initial default board created for hardcoded user

## Authentication Flow

1. **Login**: POST /api/login with username="user", password="password"
   - Validates hardcoded credentials
   - Returns JWT token in httpOnly cookie
   - Token includes user_id

2. **Protected Routes**: All /api endpoints require valid JWT
   - Extracted from cookies or Authorization header
   - Validates signature and expiration
   - On invalid/expired: returns 401 Unauthorized

3. **Logout**: POST /api/logout clears cookie

## AI Integration

### OpenRouter Client
- Uses openai/gpt-oss-120b model
- Maintains conversation history
- Sends Kanban board JSON as context
- Receives structured output with optional board updates

### Structured Output Schema
```json
{
  "response": "Text response to user",
  "board_updates": {
    "cards_created": [
      { "column_id": "...", "title": "...", "description": "..." }
    ],
    "cards_updated": [
      { "id": "...", "title": "...", "description": "..." }
    ],
    "cards_deleted": ["card_id_1", "card_id_2"],
    "columns_updated": [
      { "id": "...", "name": "..." }
    ]
  }
}
```

## Development

### Prerequisites
- Python 3.11+
- uv (install with `pip install uv` or from https://github.com/astral-sh/uv)

### Setup
```bash
cd backend
uv sync              # Install dependencies from pyproject.toml
uv run main.py      # Run dev server (auto-reload enabled)
```

### Testing
```bash
uv run pytest        # Run all tests
uv run pytest -v    # Verbose output
uv run pytest --cov # Coverage report
```

## Dependencies (via uv/pyproject.toml)

- fastapi - Web framework
- uvicorn - ASGI server
- sqlalchemy - ORM
- python-jose - JWT handling
- passlib - Password hashing (used selectively)
- pydantic - Data validation
- python-dotenv - .env loading
- httpx - Async HTTP client for OpenRouter
- pytest - Testing framework
- pytest-asyncio - Async test support

## Coding Standards

1. **Keep it Simple**: No over-engineering; straightforward endpoints and models
2. **Async**: Use async/await throughout FastAPI for performance
3. **Type Hints**: Full type hints; no `Any` types
4. **Error Handling**: Proper HTTP status codes (400, 401, 403, 404, 500)
5. **Validation**: Pydantic schemas for all request/response bodies
6. **Testing**: Unit tests for all endpoints; integration tests for full flows
7. **Database**: SQLAlchemy models; no raw SQL
8. **Security**: JWT tokens; no hardcoded secrets in code (use .env)

## Migration Path

- **Part 2**: Basic scaffolding with /api/health
- **Part 4**: Add authentication endpoints
- **Part 5**: Finalize database schema
- **Part 6**: Implement full CRUD endpoints
- **Part 7**: Connect to frontend API calls
- **Part 8-9**: Add AI/OpenRouter integration
- **Part 10**: Real-time board updates from AI