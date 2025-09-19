# NoteGether

NoteGether is a cross-platform workspace that lets teams co-create notes in real time. This repository currently contains discovery artefacts, clickable prototypes, and the initial Flutter app scaffold.

## Repository map

- `NoteGether-Proje-Planı.md` – high-level product plan and phased roadmap.
- `User-Flow.md` – primary user journeys to validate during QA passes.
- `Techs.md` – approved technology stack for client and server work.
- `screens/` – HTML + PNG prototypes for each planned screen.
- `app/` – Flutter client following the clean modular architecture described in the plan.
- `to-do-list.md` – tactical backlog to coordinate upcoming workstreams.

## Getting started

```
cd app
flutter pub get
flutter run            # launches the client
flutter test           # runs the current widget tests
flutter analyze        # static analysis
```

## Contributing

Follow the guidelines in `AGENTS.md` for structure, naming, and PR expectations. Align any feature work with the open items in `to-do-list.md`, and update both prototypes and docs when user flows evolve.
