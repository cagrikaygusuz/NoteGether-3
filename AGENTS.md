# Repository Guidelines

## Project Structure & Module Organization

Root docs: `NoteGether-Proje-Planı.md` (product plan) and `User-Flow.md` (user journeys).
Prototypes live in `screens/` as paired `.html` prototypes and `.png` snapshots.
Keep names aligned (`Notes List Screen.html` + PNG) and update planning docs when flows change.
When app code arrives, stage it under `app/` with assets in `app/assets/` to keep design artefacts separate.

## Build, Test, and Development Commands

Preview prototypes with `start screens/"Sign-in Screen.html"` on Windows or `open screens/"Sign-in Screen.html"` on macOS.
Use `npx serve screens --single` or a similar static server for multi-file reviews while retaining Tailwind CDN links.
After scaffolding the app, provide `npm install`, `npm run dev`, and `npm test` scripts at the repo root and document Metro/Expo specifics in README.

## Coding Style & Naming Conventions

Format HTML with two-space indents, trimming trailing whitespace.
Order Tailwind utilities layout -> spacing -> color.
Keep screen filenames in Title Case with spaces and match HTML/PNG pairs.
Markdown stays concise with sentence-case headings and numbered flows; default to English for technical notes, adding Turkish context only when essential.

## Testing Guidelines

Manual QA covers each `.html`: follow `User-Flow.md`, note deviations, and capture new screenshots in `screens/`.
When code lands, add stack-appropriate automated tests and target scenario coverage for sync, auth, and collaboration.
Record observed gaps alongside screenshots or short walkthrough clips.

## Commit & Pull Request Guidelines

Use Conventional Commits (`feat:`, `fix:`, `docs:`) scoped to the screen or doc touched (`feat: add shared-with-me prototype`).
Each PR should summarise the user problem, list touched assets, link issues, and attach before/after visuals.
Close by flagging outstanding questions and confirming docs and prototypes align.
