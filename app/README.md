# NoteGether Flutter app

This directory hosts the Flutter client for the NoteGether collaborative note-taking experience. The project follows a clean, feature-first structure to align with the product plan and screen prototypes.

## Project layout

```
lib/
  main.dart               # Entry point bootstrapping the app
  src/
    app/                  # Application root widget and configuration
    core/                 # Cross-cutting concerns (theme, routing, constants)
    features/             # Feature modules (auth, notes, collaboration, ...)
```

## Commands

- `flutter pub get` – install dependencies.
- `flutter run` – launch the mobile app on a connected emulator or device.
- `flutter test` – execute the widget and unit test suite.
- `flutter analyze` – run static analysis and lint checks.

## Current capabilities

- Sort notes by newest, oldest, or title and focus on shared-with-me notebooks with dedicated filters.
- Search notes by title, preview text, or tags and filter using favorites/tag chips on the list screen.
- View note tags directly on each card and edit them from the note editor via comma-separated input.
- Autosave note edits after short inactivity with status cues showing when the latest save occurred.

## Demo credentials

- Email: `demo@notegether.app`
- Password: `demo123`

## Data & persistence

Notes and auth accounts are stored locally using simple JSON files resolved via `path_provider`. Clearing the app data or reinstalling removes the seeded demo content.

## Next steps

1. Flesh out auth, notes, and collaboration features under `lib/src/features/`.
2. Add bloc/state-management layers alongside data/domain folders as endpoints become available.
3. Extend routing to support the remaining screens from `screens/` prototypes.
