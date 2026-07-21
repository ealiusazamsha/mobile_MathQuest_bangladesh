# Current Project Audit — MathQuest Bangladesh

Audit date: 2026-07-19 (pre-toolchain-verification)
Project root: `E:\game app\mathquest_bangladesh`
Backup: `E:\game app\backups\mathquest_bangladesh-20260719-024205` (94 files, verified to contain pubspec.yaml, lib, assets, test, integration_test, docs, scripts)

## Application identifiers (decided, recorded per step 6)
- Organization: `com.resilientsolutions`
- Android application ID: `com.resilientsolutions.mathquest`
- iOS bundle identifier: `com.resilientsolutions.mathquest` (unverified on Windows)
- Application name: `MathQuest Bangladesh`
- No prior identifier existed anywhere in the project (searched); `com.example` is not used.

## Architecture (as implemented)
Feature-first Clean Architecture, 66 lib files, 11 test files, 1 integration test.
- `lib/domain` — pure Dart: entities (StudentProfile, Chapter, Lesson, SkillProgress,
  LessonProgress, QuestionAttempt, RewardTransaction, GeneratedQuestion+LocalizedText),
  services (MasteryCalculator, AdaptiveDifficulty, AnswerValidator, RewardCalculator),
  9 deterministic seeded generators (xorshift32), repository interfaces.
- `lib/data` — sqflite AppDatabase (schema v1, FK ON, corruption backup-recovery),
  SqliteProfileRepository (nickname sanitization), SqliteProgressRepository,
  AssetCurriculumRepository (JSON + 14-chapter validation).
- `lib/features` — onboarding (splash w/ post-frame boot + DB-recovery dialog,
  3-step onboarding), profiles (selector, 5-cap), home, world_map (region cards),
  lessons (session controller: story→concept→guided→practice→mastery→results;
  7 activity widgets behind activity_router; mistake review; practice-similar),
  parent_dashboard (arithmetic gate; only gated route exists), settings.
- `lib/app` — Riverpod providers (DB/prefs overridden in main), GoRouter routes,
  JSON i18n delegate (bn/en, 115 keys, parity-checked), theme (M3, high-contrast,
  larger-text).
- `lib/game` — Flame scaffold only (MathQuestGame); no route uses it yet.
- `assets/curriculum` — chapters.json (14 chapters), skills.json, chapter_01
  lessons (9) + templates; assets/i18n/{bn,en}.json.

## Completed features (code-complete, NOT toolchain-verified)
Chapter 1 with 8 skills + guardian: place value, read/write numbers (bilingual
number words w/ 0-99 Bangla table), face vs place value, expanded form, compare,
order, predecessor/successor, sequences; adaptive difficulty (SRS 14.3 gates);
mastery formula (documented in docs/assumptions.md §14); rewards (stars/coins/XP,
replay pays half, no deductions); mistake review with seed-reproduced questions;
parent dashboard; bn/en localization incl. Bangla digits toggle.

## Missing / risks
| Area | Status |
|---|---|
| `android/`, `ios/` platform folders | **Missing** — must be generated via `flutter create --platforms=android,ios --org com.resilientsolutions --project-name mathquest_bangladesh .` |
| Toolchain execution | **Never run.** No `flutter pub get/analyze/test` has ever executed against this code. Expect analyzer findings on first run. |
| `flutter create` side effect | Will add a default `test/widget_test.dart` referencing a non-existent `MyApp` → must be deleted immediately after generation (guarded in QA script). |
| Dependency risk | pubspec caret ranges authored against 2026-era stable (riverpod ^2.6, go_router ^14.6, sqflite ^2.4, flame ^1.23, flutter_lints ^5). May resolve to newer minors; go_router major is behind latest — acceptable if it resolves, upgrade only if resolution fails. |
| Data-model risk | Schema v1 only; migrations map empty (correct for first release). `getDatabasesPath()` used (sqflite) — Android OK. |
| Runtime risks | Lesson interruption restarts lesson (attempts persist, position doesn't). No session-timer → parent "learning time" derived from attempts. |
| Test coverage | Generators (property, 1,200 cases/generator), mastery, adaptive, anti-gaming, validator, number words, curriculum JSON, i18n parity, persistence (ffi), rewards, PRNG. No widget tests; 1 integration test (first launch). |
| Content coverage | Chapter 1 playable (9 lessons). **Chapters 2–14: metadata only, NOT playable.** |
| Web (Chrome) | sqflite is not web-compatible; web is out of scope for this milestone. Android is the verification target. |

## Execution model for this verification phase
Claude has direct read/write access to all project files and fixes code
immediately; Flutter/emulator commands run in the user's PowerShell (Claude's
sandbox has no Flutter and no access to E:\ tooling) — outputs are pasted back
and each first root-cause error is fixed in-file before re-running.
