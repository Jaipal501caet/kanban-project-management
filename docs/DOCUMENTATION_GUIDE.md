# Documentation Guide

This project has several documentation files. Here's what each one is for:

## Documents in This Project

### README.md (Root)
**Purpose:** Quick start guide for anyone cloning the repo

**Contains:**
- Features list
- Tech stack
- Installation instructions
- How to run locally
- API endpoints reference
- Troubleshooting

**Read this when:** Setting up the project for the first time

---

### docs/PLAN.md
**Purpose:** Project execution roadmap (10-part plan)

**Contains:**
- Part 1-10 breakdown
- What needs to be built
- Checklists for each part
- Success criteria for testing
- Current progress status

**Each part has:**
- Objectives (goals)
- Substeps (detailed tasks)
- Success criteria (how to verify)
- Tests (validation approach)

**Read this when:** 
- You need to know what to build next
- You want to understand the roadmap
- Tracking project progress

**Example:**
```
Part 3: Add Frontend (Iteratively)
- Objectives: Build frontend and serve from FastAPI
- Substeps: Build NextJS, serve static files, update Docker
- Success Criteria: Kanban board displays at http://localhost:8000
- Status: COMPLETED
```

---

### docs/ARCHITECTURE.md (NEW)
**Purpose:** Explain how the entire application works

**Contains:**
- Project overview and structure
- Role of AGENTS.md and PLAN.md files
- Complete authentication flow with JWT
- Data flow diagrams
- How tokens are created and validated
- Logout flow
- Security concepts
- What happens in each part

**Read this when:**
- You want to understand how JWT works
- You need to understand the authentication flow
- You're learning how the system works
- You want to know why decisions were made

---

### Root Level: AGENTS.md
**Purpose:** Overall project architecture decisions

**Contains:**
- Technology decisions and why
- Project structure overview
- Integration points between frontend/backend
- Design principles

**Read this when:** Reviewing architectural decisions

---

### backend/AGENTS.md
**Purpose:** Backend architecture and implementation

**Contains:**
- FastAPI structure
- Authentication implementation
- API endpoint design
- Database layer setup
- Dependency management

**Read this when:** Working on backend code

---

### frontend/AGENTS.md
**Purpose:** Frontend architecture and components

**Contains:**
- React component structure
- State management approach
- Component hierarchy
- Testing strategy
- UI component documentation

**Read this when:** Working on frontend code

---

### scripts/AGENTS.md
**Purpose:** How start/stop scripts work

**Contains:**
- Script execution flow
- Docker commands used
- Platform-specific differences
- Troubleshooting startup issues

**Read this when:** Understanding how the app starts

---

## Quick Reading Guide

**I'm new to the project, where do I start?**
1. README.md → Quick overview and setup
2. ARCHITECTURE.md → Understand how it all works
3. PLAN.md → Know what's been built and what's next

**I need to add a feature, where do I look?**
1. PLAN.md → Find which "Part" the feature belongs to
2. Relevant AGENTS.md → Understand the existing code structure
3. Code files → Implement the feature

**I want to understand JWT authentication**
1. ARCHITECTURE.md → "Authentication Flow (JWT Tokens)" section
2. Read: backend/auth.py
3. Read: frontend/src/lib/auth.ts

**The app won't start, where do I check?**
1. README.md → "Troubleshooting" section
2. scripts/AGENTS.md → Understand startup process
3. docker logs kanban-app → See exact errors

---

## How These Documents Work Together

```
README.md
  ↓
"How do I run this?"
  ↓
  OK, it's running, now...
  ↓
ARCHITECTURE.md
  ↓
"How does this all work?"
  ↓
PLAN.md
  ↓
"What should I build next?"
  ↓
Relevant AGENTS.md
  ↓
"What's the existing code structure?"
  ↓
Code files in src/
  ↓
Implement your feature
```

---

## Document Update Policy

When you add new features:

1. **Update PLAN.md** - Mark the part as completed
2. **Update relevant AGENTS.md** - Document the new code structure
3. **Update README.md** - If the feature affects users
4. **Update ARCHITECTURE.md** - If you change how the system works

---

## Example: Tracing Authentication Flow

**Question:** "How does a user log in?"

**Answer Path:**

1. Open README.md → See "Quick Start" mentioning user/password
2. Open ARCHITECTURE.md → Search "Authentication Flow"
3. Read the complete JWT token flow with diagrams
4. Open frontend/src/components/LoginPage.tsx → See the login form
5. Open backend/auth.py → See how tokens are validated
6. Open backend/main.py → See the /api/login endpoint

**Result:** You understand the complete flow and can modify it if needed.

---

## Key Takeaways

- **PLAN.md** = What to build (roadmap)
- **AGENTS.md** = How to build it (architecture)
- **ARCHITECTURE.md** = How everything works (understanding)
- **README.md** = How to use it (quick start)

Each document serves a specific purpose. Use the right document for the right task.
