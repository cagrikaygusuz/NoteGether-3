# Project To-Do List

## Discovery & Alignment
- [ ] Break down `NoteGether-Proje-Planı.md` into MVP, Growth, and Vision user stories with acceptance criteria.
- [ ] Translate KPIs (MAU, engagement, retention) into analytics events and add tracking plan to README.
- [ ] Validate legal and localization requirements for EU/US data residency and draft privacy checklist.

## Design System & Prototypes
- [ ] Audit every HTML/PNG pair in `screens/` against `User-Flow.md` and capture gaps or outdated states.
- [ ] Resolve duplicate naming (`Setting Screen` vs `Settings Screen`) and align all assets to Title Case convention.
- [ ] Document interaction notes (hover, error states, loading) alongside each screen before development kickoff.

## Flutter App Foundation
- [ ] Scaffold Flutter project under `app/` using the proposed clean architecture folder layout.
- [ ] Configure routing, theming, localization, and dependency injection (`get_it`) in `lib/src/core`.
- [ ] Add base packages (flutter_bloc, dio, json_serializable, freezed) and set up code generation scripts.
- [ ] Create CI linting step (flutter format, analyze) and document `npm` proxy scripts at repo root.

## Feature: Authentication
- [ ] Implement Welcome, Sign-in, Registration, Forgot Password flows matching prototypes with bloc state management.
- [ ] Integrate email/password API endpoints with validation and error handling.
- [ ] Stub Google/Apple OAuth buttons with platform channel notes until credentials are available.
- [ ] Add widget and bloc tests covering happy/failed login scenarios.

## Feature: Notes & Organization
- [ ] Build Notes List with sections for All Notes, Favorites, Shared With Me, and recent search.
- [ ] Implement note filters, tag chips, and search logic backed by repository layer.
- [ ] Create Favorites toggle and ensure optimistic UI updates with rollback strategy.
- [ ] Add pagination or infinite scroll for large note collections.

## Feature: Note Editor & Collaboration
- [ ] Develop rich-text editor with formatting toolbar, checklist items, and autosave hooks.
- [ ] Wire WebSocket client for real-time edits, presence avatars, and cursor positions.
- [ ] Implement share modal with permission levels and invite link generation.
- [ ] Handle conflict resolution and offline queue, syncing when connection restores.

## Backend & Services (NestJS)
- [ ] Scaffold NestJS project with modules for Auth, Notes, Collaboration, and Notifications.
- [ ] Connect to PostgreSQL via TypeORM (or Prisma) and model users, notes, collaborators, activity logs.
- [ ] Set up Redis for session store, rate limiting, and active-note cache.
- [ ] Expose REST endpoints for CRUD operations and WebSocket gateway for editor events.

## Infrastructure & DevOps
- [ ] Provide Docker Compose for Postgres, Redis, and backend API; document setup in README.
- [ ] Configure environment variable management (.env samples) for app and server.
- [ ] Establish GitHub Actions (or equivalent) running frontend/backend tests and lint checks on PRs.
- [ ] Plan deployment targets (e.g., Render/Heroku for backend, Firebase App Distribution for mobile) with checklist.

## Quality Assurance
- [ ] Derive manual QA scripts from `User-Flow.md` and attach to each milestone.
- [ ] Implement automated test suites: Flutter unit/widget tests, backend e2e tests, contract tests for WebSocket events.
- [ ] Track coverage thresholds (frontend 80%, backend 85%) and fail CI when below target.
- [ ] Capture regression screenshots or recordings when flows change and archive under `screens/qa/`.

## Documentation & Release
- [ ] Update `README.md` with setup steps (`npm install`, `npm run dev`, `npm test`) once tooling exists.
- [ ] Maintain changelog summarizing features per sprint and reference Conventional Commits.
- [ ] Prepare release checklist covering store assets, privacy labels, and crash monitoring setup.
- [ ] Outline future roadmap items (AI assistant, integrations, version history) with feasibility notes.
