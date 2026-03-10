# Frontend - Kanban Studio

## Overview

This is a NextJS 16+ frontend for the Kanban board application. Currently, it's a pure frontend demo with mock data and no backend connectivity. The app uses React 19, TypeScript, Tailwind CSS for styling, and dnd-kit for drag-and-drop functionality.

## Architecture

### Tech Stack
- **Framework**: NextJS 16.1.6 (React 19.2.3)
- **Language**: TypeScript 5
- **Styling**: Tailwind CSS 4
- **Drag & Drop**: dnd-kit (v6.3.1 core, v10.0.0 sortable)
- **Testing**: Vitest (unit), Playwright (E2E)
- **Linting**: ESLint 9

### Fonts
- Display: Space Grotesk (Google Fonts)
- Body: Manrope (Google Fonts)

## Project Structure

```
src/
├── app/
│   ├── globals.css      # Root styles with Tailwind
│   ├── layout.tsx       # Root layout with fonts and metadata
│   └── page.tsx         # Home page (renders KanbanBoard)
├── components/
│   ├── KanbanBoard.tsx      # Main board container with dnd-kit provider
│   ├── KanbanColumn.tsx     # Column component for each status
│   ├── KanbanCard.tsx       # Individual card component
│   ├── KanbanCardPreview.tsx # Drag preview overlay
│   ├── NewCardForm.tsx      # Add new card form component
│   ├── KanbanBoard.test.tsx # Tests for board component
│   └── KanbanCard.test.tsx  # Tests for card component
├── lib/
│   ├── kanban.ts        # Core logic: data types, moveCard, createId, initialData
│   └── kanban.test.ts   # Tests for Kanban utilities
└── test/
    ├── setup.ts         # Vitest setup file
    └── vitest.d.ts      # Type definitions for testing

tests/
└── kanban.spec.ts       # E2E tests with Playwright
```

## Key Components

### KanbanBoard
- Container component managing the entire board state
- Uses `useState` for board data and active card tracking
- Implements dnd-kit DndContext with PointerSensor
- Handles drag start/end events to reorder cards
- Provides column rename functionality
- Provides add card functionality

**State**:
- `board`: BoardData object containing columns and cards
- `activeCardId`: Currently dragged card ID (for overlay preview)

**Handlers**:
- `handleDragStart`: Sets active card during drag
- `handleDragEnd`: Updates board data when card is dropped
- `handleRenameColumn`: Updates column title
- `handleAddCard`: Creates new card in specified column

### KanbanColumn
- Represents one status column (e.g., "Todo", "In Progress")
- Displays column header with title and rename input
- Renders cards as droppable targets
- Uses SortableContext from dnd-kit

**Props**:
- `id`: Column ID
- `title`: Column title (displayed)
- `cards`: Array of cards in this column
- `onRename`: Callback for column rename
- `onAddCard`: Callback to add new card

### KanbanCard
- Individual task card component
- Draggable element in the board
- Shows title and description (if available)
- Uses `useSortable` hook from dnd-kit

**Props**:
- `id`: Card ID
- `title`: Card title
- `description`: Card description (optional)

### KanbanCardPreview
- Rendered as overlay during drag operations
- Shows preview of the card being dragged
- Helps user see what they're moving

### NewCardForm
- Form to add a new card to a column
- Accepts title input
- Validates before submission
- Integrates with KanbanColumn

## Type Definitions

All types are defined in `lib/kanban.ts`:
```typescript
type Card = {
  id: string;
  columnId: string;
  title: string;
  description?: string;
};

type Column = {
  id: string;
  title: string;
  cardIds: string[];
};

type BoardData = {
  columns: Column[];
  cards: Card[];
};
```

## Data Management

**Current State Management**: React `useState` hook (local to KanbanBoard)
- No global state (Context, Redux, etc.)
- All data stored in component state
- Data resets on page refresh

**Initial Data**: Mock data defined in `lib/kanban.ts` (initialData)

**Data Utilities** (`lib/kanban.ts`):
- `createId()`: Generates unique IDs for cards/columns
- `moveCard()`: Logic to move a card between columns and positions
- `initialData`: Hardcoded starting board state

## Testing

### Unit Tests
- **Vitest** configuration in `vitest.config.ts`
- Test files: `*.test.ts`, `*.test.tsx`
- Coverage: Components and data utilities
- Setup: `test/setup.ts` configures testing environment

**Current Test Files**:
- `KanbanBoard.test.tsx`: Tests for board drag-drop, rename, add card
- `KanbanCard.test.tsx`: Tests for card rendering and dragging
- `lib/kanban.test.ts`: Tests for data transformation utilities

### E2E Tests
- **Playwright** for end-to-end testing
- Config: `playwright.config.ts`
- Test file: `tests/kanban.spec.ts`
- Tests: Full user workflows (drag cards, rename columns, add cards)

### Running Tests
```bash
npm run test:unit           # Unit + component tests with Vitest
npm run test:unit:watch    # Vitest in watch mode (development)
npm run test:e2e          # E2E tests with Playwright
npm run test:all          # Both unit and E2E tests
```

## Color Scheme

The app uses Tailwind CSS with custom colors defined in `globals.css`:
- **Accent Yellow**: `#ecad0a` - Highlights, accent lines
- **Blue Primary**: `#209dd7` - Links, key sections
- **Purple Secondary**: `#753991` - Buttons, important actions
- **Dark Navy**: `#032147` - Headings, main text
- **Gray Text**: `#888888` - Supporting text, labels

CSS variables should be defined for easy theming:
```css
--color-yellow-accent: #ecad0a;
--color-blue-primary: #209dd7;
--color-purple-secondary: #753991;
--color-navy-dark: #032147;
--color-gray-text: #888888;
```

## Current Limitations & Notes

1. **No Backend**: Board data is mock and client-side only. No persistence.
2. **No Authentication**: No login/logout flow yet.
3. **No AI Integration**: Chat sidebar not yet implemented.
4. **Limited Column Management**: Columns can be renamed but not created/deleted.
5. **No Card Details**: Cards show only title; no detailed view yet.

## Migration Path (What's Coming)

When integrated with the FastAPI backend:
1. Replace `useState` with API calls to backend (useEffect + fetch/axios)
2. Add authentication context/provider for user sessions
3. Load board data from `/api/boards/{board_id}` instead of mock data
4. Send card moves to `/api/cards/{card_id}/move` via API
5. Add ChatSidebar component for AI integration
6. Update E2E tests to test against live backend

## Development

### Prerequisites
- Node.js 18+ or specify in `.nvmrc`
- npm or pnpm

### Getting Started
```bash
cd frontend
npm install
npm run dev      # Start dev server at http://localhost:3000
```

### Build
```bash
npm run build    # Creates optimized production build in .next/
npm run start    # Serves the optimized build
```

### Linting
```bash
npm run lint     # Run ESLint on src/ and components
```

## Dependencies Notes

- **dnd-kit**: Simple, framework-agnostic drag-drop library
- **clsx**: Utility for conditional Tailwind classes
- **Testing Library**: Standard React component testing utilities
- **Vitest**: Modern, fast unit test runner (Vite-based)
- **Playwright**: Fast, reliable browser automation for E2E tests

All dependencies are kept up-to-date (as of March 2026).

## Coding Standards

1. **Keep it Simple**: No over-engineering; straightforward React components and hooks
2. **Type Safety**: Full TypeScript with strict mode; no `any` types
3. **Testing**: Comprehensive unit and E2E tests required for new features
4. **CSS**: Tailwind first; minimal custom CSS
5. **Accessibility**: Semantic HTML; ARIA labels where needed
6. **Performance**: Memoization only where necessary; no premature optimization
