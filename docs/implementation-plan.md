# Implementation Plan — MathQuest Bangladesh

Authoritative source: the project SRS (v1.0). Phases follow SRS section 37.

## Phase 1 — Foundation  [DONE]
- [x] Flutter project structure (feature-first Clean Architecture, SRS 25)
- [x] pubspec with stable, compatible packages
- [x] Theme (child-friendly, large touch targets, high-contrast support)
- [x] GoRouter navigation
- [x] JSON localization (bn/en), Bangla digit support
- [x] sqflite database with migrations, transactions, FK integrity
- [x] Student profiles (create, list, select; max 5+, local-only data)
- [x] Curriculum content loading + validation from versioned JSON

## Phase 2 — Vertical Slice: Chapter 1  [DONE - code complete, toolchain-unverified]
- [x] Chapter 1 skills (8): place value, read/write numbers, face value,
      expanded form, compare, order, predecessor/successor, sequences
- [x] Guardian challenge (mixed deterministic assessment)
- [x] Profile selector + multi-profile isolation tests
- [x] DB corruption recovery with user-visible notice
- [x] Lesson flow: concept intro -> guided practice -> independent -> mastery
- [x] Interactive activities: drag digits to place-value chart, compare
      numbers, complete sequences, build expanded form
- [x] Deterministic seeded question generators with hints, explanations,
      distractors, bn/en localization
- [x] Progress tracking, stars, coins, XP
- [x] Results + mistake review screens
- [x] Parent dashboard reporting

## Phase 3 — Core Mathematics Engine  [PARTIAL]
- [x] Reusable numeric input, drag-and-drop, choice, sequence widgets
- [ ] Number line, fraction, clock, measurement, geometry manipulatives

## Phase 4 — Fourteen-Chapter Implementation  [PARTIAL]
- [x] All 14 chapter/region definitions, unlock chain, world map
- [ ] Lessons and generators for chapters 2-14 (see remaining-work.md)

## Phase 5 — Adaptive Learning  [DONE - core]
- [x] Mastery score (SRS 14.2 weighting)
- [x] Difficulty adjustment rules (SRS 14.3)
- [x] Mastery classification (SRS 14.4)
- [ ] Retention review scheduling

## Phase 6 — Quality and Release  [NOT STARTED]
- [ ] Academic review, localization review, device testing, store assets,
      privacy review, production builds

## Test plan
- Unit tests for every generator (1,000-case property tests), answer
  validation, mastery calculation, difficulty adjustment, localization keys.
- Widget/integration tests: pending (see remaining-work.md).
