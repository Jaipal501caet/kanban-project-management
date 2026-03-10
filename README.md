# Kanban Project Management MVP

A full-stack project management application with Kanban board, user authentication, and AI-powered features.

## Features

- User authentication with JWT tokens (hardcoded user/password for MVP)
- Interactive Kanban board with 5 columns (Backlog, Discovery, In Progress, Review, Done)
- Drag-and-drop card management
- Real-time column renaming
- Card creation, editing, and deletion
- Responsive design with Tailwind CSS
- FastAPI backend with SQLAlchemy ORM
- NextJS frontend with React 19

## Tech Stack

**Frontend**
- Next.js 16.1.6 with TypeScript
- React 19
- Tailwind CSS
- dnd-kit for drag-and-drop
- Vitest for unit tests

**Backend**
- Python 3.11
- FastAPI 0.104.1
- SQLAlchemy ORM
- JWT authentication (python-jose)
- UV package manager

**Infrastructure**
- Docker with multi-stage build
- Docker Compose for orchestration
- SQLite database (auto-created)
- Uvicorn application server

## Quick Start

### Prerequisites

- Docker: https://www.docker.com/products/docker-desktop
- Git

### Installation & Running

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd pm
   ```

2. **Set up environment variables**
   ```bash
   cp .env.example .env
   ```
   Edit `.env` and add your OPENROUTER_API_KEY if you plan to use AI features.

3. **Start the application**

   **Windows (PowerShell):**
   ```powershell
   .\scripts\start.ps1
   ```

   **Mac/Linux (Bash):**
   ```bash
   ./scripts/start.sh
   ```

4. **Access the application**
   - Open browser: http://localhost:8000
   - Default credentials: username `user` / password `password`

5. **Stop the application**

   **Windows:**
   ```powershell
   .\scripts\stop.ps1
   ```

   **Mac/Linux:**
   ```bash
   ./scripts/stop.sh
   ```

## Project Structure

```
.
├── backend/                 # FastAPI backend
│   ├── main.py             # Application entry point
│   ├── auth.py             # Authentication utilities
│   ├── config.py           # Configuration and environment
│   └── pyproject.toml      # Python dependencies
├── frontend/               # Next.js frontend
│   ├── src/
│   │   ├── app/           # Next.js app directory
│   │   │   ├── page.tsx   # Root page (login/redirect)
│   │   │   └── kanban/    # Protected kanban route
│   │   └── components/    # React components
│   │       ├── LoginPage.tsx
│   │       ├── KanbanBoard.tsx
│   │       └── KanbanColumn.tsx
│   └── package.json       # Node dependencies
├── scripts/               # Start/stop scripts
│   ├── start.ps1         # Windows startup
│   ├── start.sh          # Mac/Linux startup
│   ├── stop.ps1          # Windows shutdown
│   └── stop.sh           # Mac/Linux shutdown
├── docs/                 # Documentation
├── Dockerfile            # Multi-stage Docker build
├── docker-compose.yml    # Docker Compose config
└── .env                  # Environment variables
```

## How It Works

### Authentication Flow

1. User opens http://localhost:8000
2. Frontend checks localStorage for JWT token
3. If no token exists, shows login page
4. User enters credentials (user/password)
5. Frontend calls POST /api/login with credentials
6. Backend validates and returns JWT token
7. Frontend stores token in localStorage
8. Frontend navigates to /kanban (protected route)
9. Kanban board loads and shows user's data

### API Endpoints

**Public Endpoints:**
- `GET /api/health` - Health check, no auth required
- `POST /api/login` - Login endpoint (returns JWT token)

**Protected Endpoints (require Bearer token):**
- `GET /api/kanban` - Get kanban board data
- `GET /{path}` - Frontend SPA routing (serves index.html for client-side routing)

**Token Usage:**
```
Authorization: Bearer <jwt_token>
```

### Database

- SQLite database located at `kanban.db` (created automatically)
- Persists to container volume
- Reset by stopping and removing container volumes

## Environment Variables

Create a `.env` file in the project root:

```env
# Backend
DATABASE_URL=sqlite:///./kanban.db
JWT_SECRET=your-secret-key-here
DEBUG=True

# AI Integration (optional, for future features)
OPENROUTER_API_KEY=sk-or-v1-...
OPENROUTER_MODEL=openai/gpt-oss-120b
```

**Note:** For MVP, hardcoded credentials are used:
- username: `user`
- password: `password`

## Development

### Frontend Development

```bash
cd frontend
npm install
npm run dev        # Start dev server on port 3000
npm run test       # Run tests
```

### Backend Development

```bash
cd backend
pip install -r pyproject.toml
uv run uvicorn main:app --reload  # Start with auto-reload
```

### Running Docker Locally

```bash
docker-compose build  # Build image
docker-compose up     # Start container
docker-compose down   # Stop container
```

## Testing

### Frontend Tests

```bash
cd frontend
npm run test:unit     # Unit tests
npm run test:e2e      # E2E tests (requires running server)
```

### Manual Testing

1. **Login Flow**
   - Open http://localhost:8000
   - Should see login page
   - Enter: user / password
   - Should redirect to Kanban board

2. **Kanban Board**
   - Drag cards between columns
   - Click "Add card" to create new card
   - Click "Remove" to delete card
   - Rename columns by clicking column title

3. **Logout**
   - Click "Sign Out" button
   - Should return to login page
   - localStorage should be cleared

## Deployment

The application is containerized and ready for deployment:

1. **Build Docker image:**
   ```bash
   docker build -t kanban-app:latest .
   ```

2. **Run with Docker:**
   ```bash
   docker run -p 8000:8000 \
     -e OPENROUTER_API_KEY=your-key \
     -v kanban_db:/app/backend \
     kanban-app:latest
   ```

3. **Docker Compose:**
   ```bash
   docker-compose up -d
   ```

## Troubleshooting

**Container won't start:**
```bash
docker logs kanban-app
docker-compose logs
```

**Port 8000 already in use:**
Change port in docker-compose.yml:
```yaml
ports:
  - "8080:8000"  # Map to different port
```

**Database issues:**
```bash
docker-compose down -v  # Remove volumes and reset database
docker-compose up       # Start fresh
```

**Frontend not loading:**
- Clear browser cache: Ctrl+Shift+Delete
- Hard refresh: Ctrl+F5
- Check browser console for errors

## Project Status

**Completed (Part 1-4):**
- Planning and documentation
- Docker scaffolding
- Frontend integration (HTML served from Python)
- User authentication (login/logout)

**In Development:**
- Kanban board API integration
- Database persistence
- AI chat integration
- Real-time collaboration

## Contributing

To contribute:

1. Create a feature branch
2. Make changes
3. Test locally with Docker
4. Submit pull request

## License

This project is part of a portfolio. All rights reserved.

## Support

For issues or questions, check:
- docs/PLAN.md - Project roadmap and technical decisions
- backend/AGENTS.md - Backend architecture
- frontend/src/README.md - Frontend component documentation

## Notes for Headless Deployment

This application is ready for headless/CI-CD deployment:

- No interactive prompts during startup
- Environment variables for configuration
- Health check endpoint: GET /api/health
- Exit codes properly handled
- Docker logs capture all output
- Graceful shutdown support

**Example CI/CD startup:**
```bash
#!/bin/bash
export OPENROUTER_API_KEY="sk-or-v1-..."
./scripts/start.sh
```

**Health check:**
```bash
curl http://localhost:8000/api/health
```

Expected response:
```json
{"status":"ok","message":"Kanban API is running"}
```
