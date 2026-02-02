# Frontend

React + Vite web application.

## Features

- **React 18** with TypeScript for type-safe development
- **Vite** for fast development and optimized builds
- **shadcn/ui** for beautiful, accessible UI components
- **Biome** for linting and formatting
- **Component architecture** with organized project structure

## Development

### Prerequisites

- Node.js 18+
- pnpm 8+

### Setup

```bash
# Install dependencies
pnpm install

# Copy environment template (optional - uses defaults if not present)
cp .env.example .env
```

### Environment Configuration

The frontend uses environment variables for configuration. See `.env.example` for available options:

- `VITE_API_URL`: Backend API URL (default: `http://localhost:8000`)
- `VITE_API_VERSION`: API version (default: `v1`)

**Note**: Vite requires all environment variables exposed to the client to be prefixed with `VITE_`.

### Running the Application

```bash
# Start development server
pnpm dev
# Opens at http://localhost:5173

# Build for production
pnpm build

# Preview production build
pnpm preview
```

### Quality Checks

**REQUIRED before commits**: Run quality checks to ensure code meets standards.

```bash
# Run Biome linting and formatting
pnpm check

# Auto-fix issues
pnpm check --write
```

## Project Structure

```
frontend/
├── src/
│   ├── components/        # React components
│   │   └── ui/           # shadcn/ui components
│   ├── pages/            # Page components (routes)
│   ├── hooks/            # Custom React hooks
│   ├── lib/              # Utility functions
│   ├── types/            # TypeScript types
│   ├── services/         # API services
│   ├── store/            # State management
│   └── constants/        # App-wide constants
├── public/               # Static assets
└── .env.example          # Environment configuration template
```

For detailed component organization and development patterns, see [CLAUDE.md](CLAUDE.md).

## Available Commands

| Command | Description |
|---------|-------------|
| `pnpm dev` | Start development server with hot reload |
| `pnpm build` | Build for production |
| `pnpm preview` | Preview production build locally |
| `pnpm check` | Run Biome linting and formatting |
| `pnpm check --write` | Auto-fix linting and formatting issues |

## Code Quality

This project uses **Biome** for both linting and formatting:
- Double quotes
- 100 character line length
- Spaces for indentation

Configuration is in `biome.json`. Always run `pnpm check` before committing.

## shadcn/ui Components

Pre-installed UI components from shadcn/ui are in `src/components/ui/`:
- Button, Card, Dialog, Input, and more
- Fully customizable and accessible
- Based on Radix UI primitives

Add new components using the shadcn CLI:

```bash
pnpm dlx shadcn-ui@latest add <component-name>
```

See https://ui.shadcn.com/docs for available components.

## Development Workflow

1. Define types in `types/`
2. Create API services in `services/`
3. Build components in `components/`
4. Create custom hooks in `hooks/` if needed
5. Compose pages in `pages/`
6. Run `pnpm check` before committing

See [CLAUDE.md](CLAUDE.md) for detailed development guidelines and best practices.

## Additional Resources

- **Root README**: Project overview, quick start, and comprehensive setup guide
- **CLAUDE.md**: Frontend development guidelines and patterns
- **Vite docs**: https://vitejs.dev
- **React docs**: https://react.dev
- **shadcn/ui docs**: https://ui.shadcn.com
