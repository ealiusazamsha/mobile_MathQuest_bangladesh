# MathQuest Bangladesh

Copyright © 2026 Resilient Solutions. All rights reserved.

A curriculum-aligned mathematics adventure game for Bangladesh NCTB Class Four
students. Offline-first, bilingual (Bangla / English), built with Flutter.

**Developed by Resilient Solutions.** See `COPYRIGHT.md`, `NOTICE.md`, and
`THIRD_PARTY_NOTICES.md`.

Students restore the fictional "Kingdom of Numbers" by travelling through 14
regions, each mapped to one NCTB Class Four mathematics chapter.

## Status

Phase 1 (Foundation) + Chapter 1 vertical slice. See `docs/implementation-plan.md`
and `docs/remaining-work.md` for what is complete vs pending.

## Getting started

Prerequisites: Flutter stable **3.27+**, Dart 3.4+.

```bash
./scripts/verify_project.sh   # pub get, format check, analyze, test
flutter run
```

(Windows: `powershell scripts/verify_project.ps1`.)

The project was authored in an environment without a Flutter toolchain, so run
`flutter analyze` first and fix any version-drift issues in `pubspec.yaml`
(caret constraints are used; `flutter pub upgrade` is safe).

## Architecture

Feature-first Clean Architecture (SRS section 24):

- `lib/domain` — entities, mastery/adaptive-difficulty services, question
  generators, repository interfaces. Pure Dart, no Flutter imports.
- `lib/data` — sqflite database, repository implementations, curriculum
  content loading from versioned JSON assets.
- `lib/features` — Flutter screens (onboarding, home, world map, lessons,
  parent dashboard, settings).
- `lib/game` — Flame scene scaffolding for real-time activities.
- `assets/curriculum` — versioned JSON curriculum definitions. No curriculum
  question is hard-coded in a widget.
- `assets/i18n` — Bangla and English translation files.

## Key rules honoured

- Offline-first: no network calls anywhere in the app.
- Deterministic seeded question generators; no generative AI in gameplay.
- No ads, chat, leaderboards, loot boxes, or data collection.
- Original content only; curriculum stored as chapter/skill identifiers.
