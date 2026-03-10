# Detailed Project Execution Plan

## Part 1: Plan & Documentation

### Objectives
- [ ] Document existing frontend code in frontend/AGENTS.md
- [ ] Create detailed plan with checklists and success criteria for Parts 2-10

### Substeps
1. **Document Frontend Architecture**
   - [ ] Create frontend/AGENTS.md describing components, state management, and testing approach
   - [ ] Document existing Kanban functionality and component hierarchy
   - [ ] Note: Existing frontend has no backend integration yet (pure frontend demo)

2. **Get User Approval**
   - [ ] Review enriched plan with user
   - [ ] Confirm technical approach and architecture
   - [ ] Ensure no blockers before Part 2

### Success Criteria
- ✓ frontend/AGENTS.md created and describes all key components
- ✓ User approves the detailed plan
- ✓ No technical concerns identified

### Tests
- N/A (planning phase)

---

## Part 2: Scaffolding & Hello World

### Objectives
- [ ] Set up Docker infrastructure with FastAPI backend
- [ ] Create start/stop scripts for Mac, PC, Linux
- [ ] Verify "hello world" works and basic API connectivity

### Substeps
1. **Docker Setup**
   - [ ] Create Dockerfile with Python uv package manager
   - [ ] Create docker-compose.yml for local development
   - [ ] Set up .dockerignore

2. **FastAPI Backend Skeleton**
   - [ ] Create backend/ structure (main.py, requirements.txt/pyproject.toml using uv)
   - [ ] Serve static HTML at / (temporary, for hello world)
   - [ ] Create basic GET /api/health endpoint
   - [ ] Support .env file with OPENROUTER_API_KEY

3. **Start/Stop Scripts**
   - [x] scripts/start.sh (Mac/Linux)
   - [x] scripts/start.ps1 (Windows PowerShell)
   - [x] scripts/stop.sh (Mac/Linux)
   - [x] scripts/stop.ps1 (Windows PowerShell)

4. **Local Testing**
   - [x] Build Docker image successfully
   - [x] Start container with scripts
   - [x] Verify static HTML renders at http://localhost:8000
   - [x] Verify /api/health returns 200 OK

### Success Criteria
- ✓ Docker image builds without errors
- ✓ Container starts and serves JSON at /
- ✓ /api/health endpoint returns {"status": "ok"}
- ✓ Start/stop scripts work on Windows, Mac, Linux
- ✓ No manual Docker commands needed (scripts handle it)

### Tests
- ✓ Integration test: Start container → GET / → Verify JSON
- ✓ Integration test: GET /api/health → Verify JSON response
- ✓ Manual testing: Start and stop via scripts

### Status: COMPLETE ✓

---

## Part 3: Add Frontend (Iteratively)

### Objectives
- [x] Build frontend and serve statically from FastAPI
- [x] Ensure Kanban board displays at /
- [ ] All existing frontend tests pass

### Substeps
1. **Build NextJS Frontend**
   - [x] Run `npm run build` in frontend/
   - [x] Verify out/ directory is generated (static export)

2. **Serve Static Files from FastAPI**
   - [x] Configure FastAPI to serve _next/static from frontend
   - [x] Configure FastAPI to serve public/ from frontend
   - [x] Serve frontend/out/index.html at /

3. **Update Docker**
   - [x] Copy frontend build artifacts into Docker image
   - [x] Build frontend as part of Docker multi-stage build

4. **Testing**
   - [ ] All frontend unit tests pass
   - [ ] All frontend E2E tests work (may need updates for new port/setup)
   - [x] Manual: Load http://localhost:8000 → See Kanban board (VERIFIED)

### Success Criteria
- ✓ Kanban board displays at http://localhost:8000 (VERIFIED)
- ⏳ All frontend tests pass (unit + E2E) - next step
- ⏳ Drag-and-drop works in the board - manual verification needed
- ⏳ No browser console errors - manual verification needed
- ✓ Docker image builds and serves everything correctly

### Tests
- ✓ Integration: Docker image serves frontend HTML
- ✓ Manual: HTML is served with proper <!DOCTYPE>
- ⏳ E2E: Load page → Verify Kanban board renders
- ⏳ Unit tests: All existing frontend tests pass
- ⏳ Integration: Docker image serves both frontend and API

### Status: MOSTLY COMPLETE ✓ (HTML served, need to verify features work)

---

## Part 4: Add Authentication

### Objectives
- [ ] Implement login/logout with hardcoded credentials (user/password)
- [ ] Protect Kanban board behind login
- [ ] Implement session/token-based auth
- [ ] All tests pass; app works end-to-end

### Substeps
1. **Frontend: Login UI**
   - [ ] Create LoginPage component
   - [ ] Add "Sign Out" button to Kanban board
   - [ ] Implement client-side login form with validation

2. **Backend: Authentication**
   - [ ] Create POST /api/login endpoint (accept username/password)
   - [ ] Return JWT token or session cookie
   - [ ] Hardcode credentials: user=user, password=password
   - [ ] Verify token on protected endpoints

3. **Frontend: Session Management**
   - [ ] Store token in localStorage/sessionStorage or httpOnly cookie
   - [ ] Auto-redirect to login if not authenticated
   - [ ] Include token in all API requests
   - [ ] Logout clears token and redirects to login

4. **Testing**
   - [ ] Backend unit tests: Login with correct/incorrect credentials
   - [ ] Backend unit tests: Protected endpoint rejects missing token
   - [ ] E2E: Login flow works → Kanban displays → Logout works
   - [ ] E2E: Accessing /kanban without login redirects to login
   - [ ] E2E: Token is rejected after logout

### Success Criteria
- ✓ Login with "user"/"password" works
- ✓ Kanban board only accessible after login
- ✓ Logout clears session and returns to login
- ✓ All backend auth tests pass
- ✓ All E2E tests pass
- ✓ No token/sensitive data exposed in frontend code

### Tests
- Backend: pytest for login endpoint, token validation
- E2E: Login → View Kanban → Logout → Redirect to login
- E2E: Invalid credentials show error message
- E2E: Browser refresh maintains session

---

## Part 5: Database Design

### Objectives
- [ ] Design SQLite schema for Kanban data
- [ ] Document schema and design decisions
- [ ] Get user approval before implementation

### Substeps
1. **Schema Design**
   - [ ] Design users table (id, username, created_at)
   - [ ] Design boards table (id, user_id, name, created_at, updated_at)
   - [ ] Design columns table (id, board_id, name, position, created_at, updated_at)
   - [ ] Design cards table (id, column_id, title, description, position, created_at, updated_at)
   - [ ] Design relationships (foreign keys, cascade deletes)

2. **Documentation**
   - [ ] Save schema as docs/DATABASE_SCHEMA.md or JSON
   - [ ] Document each table, field, and relationship
   - [ ] Explain design decisions (normalization, constraints)

3. **User Review**
   - [ ] Get user approval on schema
   - [ ] Address any concerns or changes needed

### Success Criteria
- ✓ Schema documented clearly
- ✓ All relationships and constraints defined
- ✓ User approves design before implementation

### Tests
- N/A (design phase)

---

## Part 6: Backend - Database & APIs

### Objectives
- [ ] Implement SQLite database with uv/Python
- [ ] Create CRUD API endpoints for Kanban
- [ ] Database auto-creates on startup
- [ ] Comprehensive backend unit tests

### Substeps
1. **Database Layer**
   - [ ] Create SQLAlchemy models for users, boards, columns, cards
   - [ ] Auto-generate schema on startup if DB doesn't exist
   - [ ] Implement migration strategy (simple or Alembic)

2. **API Endpoints**
   - [ ] GET /api/boards - Get user's board(s)
   - [ ] GET /api/boards/{board_id} - Get full board with columns/cards
   - [ ] PUT /api/boards/{board_id}/columns/{column_id} - Rename column
   - [ ] POST /api/boards/{board_id}/cards - Create card
   - [ ] PUT /api/boards/{board_id}/cards/{card_id} - Update card
   - [ ] DELETE /api/boards/{board_id}/cards/{card_id} - Delete card
   - [ ] POST /api/boards/{board_id}/cards/{card_id}/move - Move card to column/position

3. **Testing**
   - [ ] Unit tests for each endpoint (authenticated + unauthenticated)
   - [ ] Database tests: CRUD operations, cascade deletes
   - [ ] Error handling: 404, 403, validation errors
   - [ ] Test with pytest + fixtures

4. **Documentation**
   - [ ] Document API routes and expected payloads
   - [ ] Example requests/responses for each endpoint

### Success Criteria
- ✓ Database creates automatically on startup
- ✓ All CRUD endpoints work correctly
- ✓ All backend tests pass (>90% coverage)
- ✓ User can only access their own board
- ✓ API returns proper HTTP status codes
- ✓ Invalid requests handled gracefully

### Tests
- Unit: Test each CRUD operation
- Unit: Test authentication/authorization
- Integration: Create user → Create board → Add cards → Query board
- Error cases: Invalid IDs, missing fields, unauthorized access

---

## Part 7: Frontend + Backend Integration

### Objectives
- [ ] Connect frontend to backend APIs
- [ ] Replace mock data with real API calls
- [ ] Persistent Kanban board across sessions
- [ ] Comprehensive E2E tests

### Substeps
1. **Frontend API Client**
   - [ ] Create API client service (fetch/axios wrapper)
   - [ ] Implement board loading on component mount
   - [ ] Implement card move via API call
   - [ ] Implement card create/edit/delete via API

2. **State Management**
   - [ ] Update Kanban state after API responses
   - [ ] Handle loading/error states
   - [ ] Implement optimistic updates (optional but nice)
   - [ ] Sync across browser tabs (optional)

3. **Testing**
   - [ ] E2E: Login → Load board → Move card → Refresh → Card persists
   - [ ] E2E: Create card → API returns new card → Board updates
   - [ ] E2E: Delete card → API confirms → Board updates
   - [ ] E2E: Rename column → API updates → Board reflects change
   - [ ] Unit tests: API client works correctly
   - [ ] Unit tests: State updates correctly after API responses

4. **Error Handling**
   - [ ] Show user-friendly error messages
   - [ ] Retry failed API calls (optional)
   - [ ] Handle offline scenarios (optional)

### Success Criteria
- ✓ Kanban board loads from backend API
- ✓ Move card, create card, delete card all persist
- ✓ Refresh page → Data still there (persisted in DB)
- ✓ All E2E tests pass
- ✓ All unit tests pass
- ✓ No console errors
- ✓ User can only see their own board

### Tests
- E2E: Full user journey (login → create → move → logout → login again)
- Unit: API client tests
- Unit: State management tests
- Integration: Frontend talks to backend correctly

---

## Part 8: AI Connectivity (Basic)

### Objectives
- [ ] Integrate OpenRouter API for AI calls
- [ ] Test connectivity with simple prompt
- [ ] Implement structured outputs for AI response

### Substeps
1. **Backend: OpenRouter Integration**
   - [ ] Create OpenRouter client using openai/gpt-oss-120b model
   - [ ] Use OPENROUTER_API_KEY from .env
   - [ ] Handle API errors (quota, invalid key, network)

2. **Simple Test Endpoint**
   - [ ] Create POST /api/ai/test endpoint
   - [ ] Send simple prompt: "What is 2+2?"
   - [ ] Return AI response as JSON

3. **Testing**
   - [ ] Unit test: Test OpenRouter client initialization
   - [ ] Integration test: POST /api/ai/test → Get AI response
   - [ ] Verify AI correctly answers "2+2=4"
   - [ ] Test error handling (invalid key, network error)

### Success Criteria
- ✓ OpenRouter API key loaded from .env
- ✓ AI endpoint responds with correct answer to "2+2"
- ✓ Error handling for missing/invalid key
- ✓ All tests pass
- ✓ Latency acceptable (<5s)

### Tests
- Integration: POST /api/ai/test → Verify response format and content
- Unit: Test OpenRouter client with mocked responses
- Error cases: Missing API key, network timeout, quota exceeded

---

## Part 9: AI with Kanban Context

### Objectives
- [ ] AI receives Kanban board JSON + user question
- [ ] AI can return structured output with board updates
- [ ] Maintain conversation history
- [ ] Comprehensive testing

### Substeps
1. **Structured Output Schema**
   - [ ] Define JSON schema for AI response:
     ```json
     {
       "response": "Text response to user",
       "board_updates": {
         "cards_created": [...],
         "cards_updated": [...],
         "cards_deleted": [...],
         "columns_updated": [...]
       }
     }
     ```

2. **Backend: Chat Endpoint**
   - [ ] Create POST /api/chat endpoint
   - [ ] Accept: user_id, board_id, question, conversation_history
   - [ ] Send to AI: board JSON + question + history
   - [ ] Validate AI response against schema
   - [ ] Apply any board updates to database
   - [ ] Return response + updated board state

3. **Conversation History**
   - [ ] Store messages in database or session
   - [ ] Include in AI context for better responses
   - [ ] Limit history to last N messages (e.g., 10)

4. **Testing**
   - [ ] Unit tests: Validate structured output schema
   - [ ] Integration tests: Send question → Get response → Verify updates applied
   - [ ] E2E: Chat creates a card → Verify card appears in board
   - [ ] E2E: Chat moves card → Verify position changes
   - [ ] E2E: Multi-turn conversation works correctly

### Success Criteria
- ✓ AI receives Kanban JSON in prompt
- ✓ AI responses match structured output schema
- ✓ Board updates from AI are applied to database
- ✓ Conversation history is maintained
- ✓ All tests pass (>85% coverage)
- ✓ Invalid AI responses are rejected gracefully

### Tests
- Unit: Validate structured output schema
- Integration: Send various prompts → Verify correct board updates
- Integration: Multi-turn conversation → Verify history context
- E2E: Full chat flow with board mutations
- Error cases: Invalid AI response, missing schema fields

---

## Part 10: AI Chat Sidebar UI

### Objectives
- [ ] Beautiful chat sidebar component
- [ ] Real-time board updates from AI
- [ ] Full user experience for AI-driven Kanban modifications
- [ ] All tests pass

### Substeps
1. **Chat Sidebar Component**
   - [ ] Create ChatSidebar component (right side UI)
   - [ ] Message display area with scrolling
   - [ ] Input field with send button
   - [ ] Show user/AI messages distinctly
   - [ ] Loading state while waiting for AI

2. **Frontend: Chat Integration**
   - [ ] Call POST /api/chat when user sends message
   - [ ] Display AI response in sidebar
   - [ ] Detect board_updates in response
   - [ ] Update Kanban board in real-time if AI made changes
   - [ ] Maintain conversation history in UI

3. **Real-time Updates**
   - [ ] If AI creates/updates/deletes cards, board refreshes immediately
   - [ ] No page reload needed
   - [ ] User can continue chatting while watching board update

4. **Styling & UX**
   - [ ] Use color scheme from AGENTS.md (Yellow, Blue, Purple, Navy, Gray)
   - [ ] Responsive design (sidebar on desktop, modal on mobile optional)
   - [ ] Clear visual distinction between user and AI messages
   - [ ] Smooth animations for card movements

5. **Testing**
   - [ ] Unit tests: ChatSidebar component renders correctly
   - [ ] Unit tests: Messages display in correct order
   - [ ] E2E: Type message → Send → AI responds → Board updates
   - [ ] E2E: Multiple rapid messages processed correctly
   - [ ] E2E: Board updates visible in real-time
   - [ ] Component tests: Styling and responsiveness

### Success Criteria
- ✓ Chat sidebar displays all messages clearly
- ✓ AI response updates Kanban board in real-time
- ✓ User can see board and chat simultaneously
- ✓ All E2E tests pass
- ✓ All unit/component tests pass
- ✓ Design matches color scheme and is visually polished
- ✓ No console errors
- ✓ Performance acceptable (chat responsive, no jank on board updates)

### Tests
- Component: ChatSidebar renders and displays messages
- E2E: Full chat → board update flow
- E2E: Conversation history maintained across sessions
- Performance: Board updates don't lag chat input
- Visual: Matches design specifications