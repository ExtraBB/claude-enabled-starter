# App - File Structure Guide

## Rules

**CRITICAL**: After completing any work or making changes to the codebase, run ALL quality checks:

### Quality Checks

Run these commands before committing changes:

1. **Biome checks** (linting and formatting):
   ```bash
   pnpm check
   ```
   - Verifies code formatting (tabs, double quotes)
   - Runs linter with recommended rules
   - Organizes imports automatically
   - Fix any errors or warnings that appear

2. **Tests** (unit and component tests):
   ```bash
   pnpm test:run
   ```
   - Runs all tests once (non-watch mode)
   - Ensures all tests pass
   - Verifies no regressions were introduced

3. **Type checking** (TypeScript compilation):
   ```bash
   pnpm build
   ```
   - Verifies TypeScript has no errors
   - Ensures strict type safety is maintained

### When to Run Quality Checks

- **Before every commit** - Catch issues early
- **After making changes** - Verify nothing broke
- **Before creating PRs** - Ensure CI will pass

All these checks also run automatically in CI/CD via GitHub Actions.

## Directory Structure Overview

```
src/
├── components/          # All React components
│   └── ui/             # shadcn/ui components (pre-installed)
│
├── pages/              # Top-level page/view components
├── hooks/              # Custom React hooks
├── lib/                # Utility functions and helpers
├── types/              # TypeScript type definitions and interfaces
├── services/           # API calls and business logic
├── store/              # State management (Context API, Zustand, etc.)
└── constants/          # App-wide constants and configuration
```

## Directory Usage Guidelines

### `components/`
All React components live here. Organize as needed as the app grows.

#### `components/ui/`
- Pre-installed shadcn/ui components
- DO NOT modify directly, regenerate using shadcn CLI if needed
- Examples: Button, Card, Dialog, Input

**Organization Tips**:
- Start by adding components directly in `components/`
- Create subdirectories when you have 3+ related components
- Common patterns: `components/layout/`, `components/shared/`
- Move components to subdirectories when organization improves clarity

### `pages/`
Top-level route components that compose smaller components.

Examples:
- `HomePage.tsx` - Main landing page

**Pattern**: Pages should be thin orchestration layers that compose components and hooks.

### `hooks/`
Custom React hooks for reusable logic.

Examples:
- `useDebounce.ts` - Debounce input values
- `useLocalStorage.ts` - Persist data to localStorage
- `useForm.ts` - Form state management

**Pattern**: One hook per file, named `use*.ts`

### `lib/`
Utility functions and helper modules.

Examples:
- `utils.ts` - General utilities (cn for className merging, formatters)
- `api.ts` - API client setup, fetch wrappers, interceptors
- `validators.ts` - Validation functions for forms

**Pattern**: Pure functions, no React dependencies

### `types/`
TypeScript type definitions and interfaces.

Examples:
- `item.ts` - item types
- `index.ts` - Re-export all types

**Pattern**: Group related types in the same file, use interfaces for objects

### `services/`
API communication and business logic.

Examples:
- `itemService.ts` - Item data operations

**Pattern**:
```typescript
export const itemService = {
  getAll: () => Promise<Item[]>,
  getById: (id: string) => Promise<Item>,
  create: (item: CreateItemDto) => Promise<Item>,
  update: (id: string, item: UpdateItemDto) => Promise<Item>,
  delete: (id: string) => Promise<void>,
}
```

### `store/`
Centralized state management (if needed).

Examples:
- `itemStore.ts` - RecipIteme state (favorites, recent)
- `userStore.ts` - User preferences

**Options**: Context API, Zustand, Jotai, or simple module state

### `constants/`
Application constants and configuration.

Examples:
- `routes.ts` - Route paths
- `config.ts` - API URLs, feature flags

**Pattern**: Export as const objects or enums

## Development Workflow

### Adding a New Feature

1. **Define types** in `types/`
2. **Create service** in `services/` for API logic
3. **Build components** in `components/`
4. **Create custom hooks** in `hooks/` if needed
5. **Compose page** in `pages/`

### Example: Adding Item Display

1. Add type: `types/item.ts`
2. Add service: `services/itemsService.ts`
3. Create component: `components/ItemCard.tsx`
4. Add hook: `hooks/useItems.ts`
5. Use in: `pages/HomePage.tsx`

## Best Practices

1. **Colocation**: Keep related files close together
2. **Single Responsibility**: Each file has one clear purpose
3. **Naming**: Use PascalCase for components, camelCase for functions/hooks
4. **Imports**: Use absolute imports from `@/` (configure in tsconfig.json)
5. **Types**: Define types before implementing features
6. **Components**: Start in `components/`, create subdirectories when needed for organization

## File Naming Conventions

- Components: `PascalCase.tsx` (e.g., `ItemCard.tsx`)
- Hooks: `camelCase.ts` with `use` prefix (e.g., `useItems.ts`)
- Utils: `camelCase.ts` (e.g., `validators.ts`)
- Types: `camelCase.ts` (e.g., `item.ts`)
- Constants: `camelCase.ts` or `UPPER_CASE.ts`

## When to Create New Directories

- **Feature subdirectories**: When you have 3+ related components in `components/`
- **Shared utilities**: Add to `lib/`
- **Complex state**: Add store in `store/`
- **Multiple related types**: Create file in `types/`

## Getting Started

1. UI components already exist in `components/ui/` from shadcn
2. Start by defining your data types in `types/`
3. Build your first components directly in `components/`
4. Create subdirectories in `components/` as needed for organization
