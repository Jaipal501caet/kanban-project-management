# Project Architecture & How Everything Works

## Project Overview

This is a **full-stack web application** with a React frontend, Python backend, and Docker containerization. It's designed to run as a complete packaged application where users can log in, manage a Kanban board, and eventually use AI features.

## Key Components

```
User's Browser
    ↓
Next.js Frontend (React)
    ↓
FastAPI Backend (Python)
    ↓
SQLite Database
```

---

## Project Structure & Documentation

### What is AGENTS.md?

**AGENTS.md** files are **architecture documentation** that describe:
- What code lives where
- How components interact
- Technology decisions made
- Implementation details

**Location & Purpose:**
- `/AGENTS.md` - Overall project architecture decisions
- `/backend/AGENTS.md` - Backend technology stack and API design
- `/frontend/AGENTS.md` - Frontend components and state management
- `/scripts/AGENTS.md` - How start/stop scripts work

**Use Case:** When a new developer joins, they read AGENTS.md to understand "what is this code doing and why"?

### What is PLAN.md?

**PLAN.md** is the **project execution roadmap** with 10 parts:

```
Part 1: Planning & Documentation (COMPLETED)
Part 2: Docker Scaffolding (COMPLETED)
Part 3: Frontend Integration (COMPLETED)
Part 4: Authentication (COMPLETED)
Part 5: Database & Persistence (NOT STARTED)
Part 6: Kanban API Endpoints (NOT STARTED)
Part 7: AI Chat Integration (NOT STARTED)
Part 8: Real-time Updates (NOT STARTED)
Part 9: Testing & QA (NOT STARTED)
Part 10: Deployment & Monitoring (NOT STARTED)
```

Each part has:
- Objectives (what to build)
- Substeps (detailed tasks)
- Success criteria (how to verify it works)
- Tests (validation approach)

**Use Case:** Track progress and know what to build next.

---

## Complete Application Flow

### 1. User Opens Browser

User navigates to `http://localhost:8000`

```
Browser Request: GET http://localhost:8000
         ↓
FastAPI Backend (main.py)
         ↓
Serves: frontend/out/index.html
         ↓
Browser loads Next.js React App
```

### 2. Frontend Initialization

**File:** `frontend/src/app/page.tsx`

```typescript
useEffect(() => {
  // Check if user has token in localStorage
  const token = getToken();
  
  if (token) {
    // User already logged in, redirect to Kanban board
    window.location.href = '/kanban';
  } else {
    // No token, show login page
    setAuthenticated(false);
  }
});
```

**Result:** Shows either Login Page OR Kanban Board

---

## Authentication Flow (JWT Tokens)

### Step 1: User Submits Login Form

**File:** `frontend/src/components/LoginPage.tsx`

```typescript
async function handleSubmit(e) {
  e.preventDefault();
  
  // User entered: username="user", password="password"
  // Frontend calls backend login endpoint
  try {
    await login(username, password);
    // If successful, redirect to Kanban board
    router.push('/kanban');
  } catch (err) {
    // If failed, show error message
    setError("Invalid credentials");
  }
}
```

### Step 2: Frontend Calls Backend Login API

**File:** `frontend/src/lib/auth.ts`

```typescript
export async function login(username: string, password: string) {
  // Make POST request to backend
  const response = await fetch('/api/login', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ username, password })
  });
  
  // If request fails (401 Unauthorized)
  if (!response.ok) {
    throw new Error('Invalid credentials');
  }
  
  // Parse response: { access_token: "...", token_type: "bearer" }
  const data = await response.json();
  
  // Store token in browser's localStorage
  localStorage.setItem('kanban_token', data.access_token);
  
  return data.access_token;
}
```

### Step 3: Backend Validates Credentials

**File:** `backend/main.py`

```python
@app.post("/api/login")
async def login(credentials: LoginRequest):
    # credentials = { username: "user", password: "password" }
    
    # Check if credentials are valid
    if not authenticate_user(credentials.username, credentials.password):
        # Invalid? Return 401 Unauthorized
        raise HTTPException(status_code=401, detail="Invalid username or password")
    
    # Valid! Create JWT token
    access_token = create_access_token(credentials.username)
    
    # Return token to frontend
    return {
        "access_token": access_token,
        "token_type": "bearer"
    }
```

### Step 4: Backend Creates JWT Token

**File:** `backend/auth.py`

```python
def create_access_token(username: str):
    # Create token payload
    to_encode = {
        "sub": username,           # subject (user identifier)
        "exp": datetime.utcnow() + timedelta(days=30)  # expiration (30 days)
    }
    
    # Encode with secret key using HS256 algorithm
    encoded_jwt = jwt.encode(
        to_encode,
        JWT_SECRET,              # Secret from .env
        algorithm="HS256"
    )
    
    # Return token string (looks like: eyJhbGc...)
    return encoded_jwt
```

**What is JWT?**
- JWT = JSON Web Token
- Format: `header.payload.signature`
- Example: `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJ1c2VyIiwiZXhwIjoxNjc0Nzc5MzIyfQ.abc123...`

**Breakdown:**
```
header:    { "alg": "HS256", "typ": "JWT" }
payload:   { "sub": "user", "exp": 1674779322 }
signature: HMAC_SHA256(header.payload, SECRET_KEY)
```

### Step 5: Frontend Stores Token

**Once token received from backend:**

```typescript
// Store in localStorage
localStorage.setItem('kanban_token', 'eyJhbGci...');

// Redirect to Kanban board
router.push('/kanban');
```

Browser now has token in memory and local storage.

---

## Making Authenticated API Requests

### Step 1: Frontend Gets Token from localStorage

**File:** `frontend/src/lib/auth.ts`

```typescript
export function getToken() {
  if (typeof window === 'undefined') return null;
  return localStorage.getItem('kanban_token');
}
```

### Step 2: Frontend Uses Token for API Calls

**File:** `frontend/src/lib/auth.ts`

```typescript
export async function apiCall(endpoint, options = {}) {
  // Get token from localStorage
  const token = getToken();
  
  // Create headers
  const headers = new Headers(options.headers || {});
  
  // Add authorization header with token
  if (token) {
    headers.set('Authorization', `Bearer ${token}`);
  }
  
  // Make request with token
  return fetch(endpoint, {
    ...options,
    headers
  });
}
```

**Example Request:**
```
GET /api/kanban
Authorization: Bearer eyJhbGci...
```

### Step 3: Backend Validates Token

**File:** `backend/main.py`

```python
async def get_current_user(credentials = Depends(security)):
    """This runs for any protected endpoint"""
    
    # Extract token from "Authorization: Bearer <token>" header
    token = credentials.credentials  # "eyJhbGci..."
    
    # Decode and verify token
    token_data = decode_token(token)
    
    if token_data is None:
        # Token invalid or expired
        raise HTTPException(status_code=401, detail="Invalid token")
    
    # Token valid! Return user data
    return token_data  # { "username": "user" }
```

### Step 4: Protected Endpoint Returns Data

**File:** `backend/main.py`

```python
@app.get("/api/kanban")
async def get_kanban(current_user: TokenData = Depends(get_current_user)):
    # Backend verified token is valid
    # current_user = { "username": "user" }
    
    return {
        "username": current_user.username,
        "message": "Kanban data endpoint",
        "status": "ready for Part 5"
    }
```

---

## Logout Flow

### Step 1: User Clicks "Sign Out" Button

**File:** `frontend/src/components/KanbanBoard.tsx`

```typescript
<button
  onClick={() => {
    logout();
    router.push("/");
  }}
>
  Sign Out
</button>
```

### Step 2: Frontend Clears Token

**File:** `frontend/src/lib/auth.ts`

```typescript
export function logout() {
  if (typeof window !== 'undefined') {
    // Delete token from localStorage
    localStorage.removeItem('kanban_token');
  }
}
```

### Step 3: Frontend Redirects to Login

```typescript
router.push("/");  // Navigate back to login page
```

### Step 4: Login Page Shows Again

Since `localStorage.getItem('kanban_token')` now returns `null`, the login page is displayed.

**No server-side logout needed** - JWT tokens are stateless!

---

## Data Flow Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                     USER'S BROWSER                          │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐  │
│  │            Next.js Frontend (React)                  │  │
│  │  ┌────────────────────────────────────────────────┐  │  │
│  │  │ page.tsx (Root)                                │  │  │
│  │  │ - Checks getToken() from localStorage         │  │  │
│  │  │ - Shows LoginPage OR KanbanBoard               │  │  │
│  │  └────────────────────────────────────────────────┘  │  │
│  │                      ↓                               │  │
│  │  ┌────────────────────────────────────────────────┐  │  │
│  │  │ LoginPage.tsx                                  │  │  │
│  │  │ - User enters username/password                │  │  │
│  │  │ - Calls login(username, password)              │  │  │
│  │  │ - login() calls POST /api/login to backend     │  │  │
│  │  └────────────────────────────────────────────────┘  │  │
│  │                      ↓                               │  │
│  │              HTTP Request to Backend:               │  │
│  │         POST /api/login {"user", "password"}      │  │
│  └──────────────────────────────────────────────────────┘  │
│                      ↓↑                                     │
│                   NETWORK                                   │
│                      ↓↑                                     │
└─────────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────────┐
│                   DOCKER CONTAINER                           │
│                                                              │
│  ┌────────────────────────────────────────────────────────┐ │
│  │           FastAPI Backend (main.py)                    │ │
│  │  ┌──────────────────────────────────────────────────┐  │ │
│  │  │ POST /api/login endpoint                         │  │ │
│  │  │ 1. Receive { username, password }                │  │ │
│  │  │ 2. Call authenticate_user(username, password)    │  │ │
│  │  │ 3. If valid: create_access_token(username)       │  │ │
│  │  │ 4. Return { access_token, token_type }           │  │ │
│  │  └──────────────────────────────────────────────────┘  │ │
│  │                      ↓                                 │ │
│  │  ┌──────────────────────────────────────────────────┐  │ │
│  │  │ auth.py                                          │  │ │
│  │  │ - authenticate_user() checks VALID_USERS dict    │  │ │
│  │  │ - create_access_token() creates JWT with:        │  │ │
│  │  │   * payload: {"sub": "user", "exp": timestamp}   │  │ │
│  │  │   * secret: JWT_SECRET from .env                 │  │ │
│  │  │   * algorithm: HS256                             │  │ │
│  │  └──────────────────────────────────────────────────┘  │ │
│  │                      ↓                                 │ │
│  │         HTTP Response to Frontend:                    │ │
│  │    { "access_token": "eyJhbGc...", "token_type": "bearer" } │
│  └────────────────────────────────────────────────────────┘ │
│                                                              │
└──────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                     USER'S BROWSER                          │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐  │
│  │             Frontend (auth.ts)                       │  │
│  │ - Receives access_token from backend                │  │
│  │ - Calls: localStorage.setItem('kanban_token', token)│  │
│  │ - Redirects to /kanban page                         │  │
│  └──────────────────────────────────────────────────────┘  │
│                      ↓                                      │
│  ┌──────────────────────────────────────────────────────┐  │
│  │         KanbanBoard.tsx (Protected Route)           │  │
│  │ - Checks: if (!isAuthenticated()) redirect to /     │  │
│  │ - Displays Kanban board with Sign Out button        │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## Security: How Tokens Protect Data

### Without Token (Anyone Can Access)
```
curl http://localhost:8000/api/kanban
→ Returns 401 Unauthorized (no token provided)
```

### With Valid Token
```
curl http://localhost:8000/api/kanban \
  -H "Authorization: Bearer eyJhbGci..."
→ Returns 200 OK with user's data
```

### With Invalid/Expired Token
```
curl http://localhost:8000/api/kanban \
  -H "Authorization: Bearer invalid_token"
→ Returns 401 Unauthorized (token invalid)
```

**How Backend Validates:**

1. Extract token from `Authorization` header
2. Decode token using JWT_SECRET
3. Check expiration timestamp
4. If valid, allow access; if invalid, deny

---

## File Organization Summary

```
project/
├── frontend/                    # React Next.js App
│   └── src/
│       ├── app/
│       │   ├── page.tsx        # ROOT: Auth check, shows Login or Kanban
│       │   └── kanban/page.tsx # PROTECTED: Shows Kanban board
│       ├── components/
│       │   ├── LoginPage.tsx   # Login form UI
│       │   └── KanbanBoard.tsx # Kanban board UI
│       └── lib/
│           ├── auth.ts         # Token management (getToken, setToken, logout)
│           └── kanban.ts       # Kanban logic
│
├── backend/                     # FastAPI Python App
│   ├── main.py                 # API endpoints (/api/login, /api/kanban, /api/health)
│   ├── auth.py                 # JWT creation, user validation
│   └── config.py               # Environment variables
│
├── docs/
│   ├── PLAN.md                 # 10-part project roadmap
│   └── ARCHITECTURE.md         # This file
│
├── scripts/
│   ├── start.ps1               # Windows startup
│   └── start.sh                # Mac/Linux startup
│
├── Dockerfile                  # Multi-stage build
├── docker-compose.yml          # Container orchestration
└── .env                        # Secrets (JWT_SECRET, API_KEYS)
```

---

## Key Concepts Explained

### localStorage vs sessionStorage vs Cookies

| Storage | Scope | Expires | Use Case |
|---------|-------|---------|----------|
| **localStorage** | Domain | Never | Persist token across sessions |
| **sessionStorage** | Tab only | Tab close | Temporary data |
| **Cookies** | Domain | Set expiry | Can be httpOnly (secure) |

**We use localStorage:** Easy for SPAs, survives page refresh, stays until logged out.

### HS256 vs RS256

| Algorithm | Use Case | Security |
|-----------|----------|----------|
| **HS256** | Single app, shared secret | Good for MVP |
| **RS256** | Multi-service, public verify | Better for microservices |

**We use HS256:** Simpler, faster, fine for MVP with single backend.

### Stateless vs Stateful Auth

**Stateless (JWT):**
- Token contains all info
- No server-side session storage
- Scales horizontally
- Can't revoke token before expiry

**Stateful (Sessions):**
- Server stores session data
- Can revoke anytime
- Doesn't scale as easily
- More server resources

**We use Stateless (JWT):** Perfect for Docker/containerized apps.

---

## What Happens Next (Part 5+)

**Part 5: Database & Persistence**
- Store Kanban board state in SQLite
- Persist cards across sessions
- Multi-user isolation

**Part 6: Kanban API**
- Backend endpoints to create/update/delete cards
- Save to database instead of frontend state

**Part 7: AI Integration**
- User talks to AI chatbot
- AI creates/modifies cards using /api/kanban endpoints
- OpenRouter API calls

**Part 8+:** Real-time updates, testing, deployment

---

## Quick Reference: Command Flow

```
1. User types credentials and clicks "Sign In"
   ↓
2. Frontend: POST /api/login with {username, password}
   ↓
3. Backend: Validate credentials
   if valid → create JWT token
   if invalid → return 401
   ↓
4. Frontend: Store token in localStorage
   ↓
5. Frontend: All future API calls include:
   Authorization: Bearer <token>
   ↓
6. Backend: Validate token on protected endpoints
   if valid → return data
   if invalid → return 401
   ↓
7. User clicks "Sign Out"
   ↓
8. Frontend: Delete token from localStorage
   ↓
9. Frontend: Redirect to login page
```

---

## Testing the Auth Flow Manually

```bash
# 1. Get token
curl -X POST http://localhost:8000/api/login \
  -H "Content-Type: application/json" \
  -d '{"username":"user","password":"password"}'

# Response: {"access_token":"eyJhbGci...","token_type":"bearer"}

# 2. Use token to access protected endpoint
TOKEN="eyJhbGci..."
curl http://localhost:8000/api/kanban \
  -H "Authorization: Bearer $TOKEN"

# Response: {"username":"user","message":"Kanban data endpoint",...}

# 3. Try without token
curl http://localhost:8000/api/kanban

# Response: 401 Unauthorized
```

This is the complete flow! Every request in this app follows this pattern.
