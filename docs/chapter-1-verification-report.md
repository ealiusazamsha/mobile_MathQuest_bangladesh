# Chapter 1 Verification Report — MathQuest Bangladesh

Date: 2026-07-18
Scope: Chapter 1 (Number Valley) vertical slice.
Status labels: **Verified** / **Partially verified** / **Not verified** / **Blocked** — evidence-based.

## 1. Environment

| Item | Result |
|---|---|
| Host | Sandboxed Ubuntu 22.04 (linux x64), no root, allowlisted network |
| `flutter --version` | **Blocked** — Flutter SDK not installable (see below) |
| `dart --version` | **Blocked** — only `dartaotruntime` 3.12.2 obtainable (cannot run source) |
| `flutter doctor -v` | **Blocked** |

### Toolchain installation attempts (all recorded verbatim during the session)
- `storage.googleapis.com` (official Flutter/Dart archives): connection blocked (curl exit 56 / HTTP 000).
- `storage.flutter-io.cn`, `mirrors.tuna.tsinghua.edu.cn` (mirrors via FLUTTER_STORAGE_BASE_URL): blocked.
- `pub.dev`: blocked — even with an SDK, `flutter pub get` cannot resolve packages here.
- GitHub: `github.com` reachable (HTML + `git clone` work), but `raw.githubusercontent.com`, `codeload.github.com`, `objects/media/release-assets.githubusercontent.com` are blocked → no release-asset downloads (tried `dart-musl/dart` full-SDK builds; redirect hop 403).
- npm registry: reachable. `sass-embedded-linux-x64` yields Dart **AOT runtime only** (`dartaotruntime`, verified by executing it) — cannot run Dart source. No npm package ships a full Dart SDK (searched).
- Container registries (`registry-1.docker.io`, `quay.io`, `gcr.io`, `mcr.microsoft.com`, `public.ecr.aws`): all blocked.
- `apt` (no sudo available; Ubuntu archive reachable but carries no Dart/Flutter package), PyPI, anaconda.org, jsdelivr: no viable route.

**Conclusion: `flutter clean / pub get / analyze / test / build` could not be executed in this environment. Nothing in this report claims toolchain-verified status.** Run `scripts/verify_project.sh` (or `.ps1`) locally; it executes the exact required commands and stops on first failure.

## 2. Commands executed here (genuinely possible checks)

| Check | Method | Result |
|---|---|---|
| JSON validity (6 curriculum + 2 i18n files) | Python `json.load` | **Verified** |
| i18n key parity bn/en (115 keys) + all keys used in code exist | Python scan | **Verified** |
| Brace/paren/bracket balance, 66 lib + 11 test + 1 integration Dart files | Python lexer (string/comment aware) | **Verified** (0 issues) |
| All relative + package imports resolve to existing files | Python scan | **Verified** |
| Dart compilation, analyzer, format | — | **Blocked** |
| Unit/widget/integration test execution | — | **Blocked** (suites are written; see §5) |
| Android debug/release build, iOS build | — | **Blocked** (also: iOS requires macOS — not claimed) |

## 3. Generator mathematical verification

Method: every generator's logic was mirrored line-by-line in Python **including an exact xorshift32 PRNG replica**, so the mirrored draws replicate the Dart draws; then property-checked. This validates the algorithm, not the compiled Dart — the identical checks also exist as Dart tests (`test/generators/generator_property_test.dart`) for local execution.

| Generator | Cases (per difficulty × 3) | Checks | Result |
|---|---|---|---|
| NUM.PLACE_VALUE | 4,000 × 3 | range, digit permutation, answer validity | **Verified** (mirror) |
| NUM.COMPARE | 4,000 × 3 | sign correctness, range, tricky pairs, equality cases (~10%) | **Verified** (mirror) |
| NUM.EXPANDED | 4,000 × 3 | subset-sum uniqueness (brute force), range, parts | **Verified** (mirror) — bug found & fixed: 21/12,000 cases had a second valid tile subset; distractor filter added, re-run = 0 |
| NUM.SEQUENCE | 4,000 × 3 | arithmetic rule, positivity, bounds, asc+desc steps | **Verified** (mirror) |
| NUM.FACE_VALUE | 1,000 × 3 | distinct digits, unique correct choice, distinct choices, place-vs-face math | **Verified** (mirror, 0 issues) |
| NUM.ORDER | 1,000 × 3 | 4 distinct numbers, equal digit counts, asc/desc answer | **Verified** (mirror, 0 issues) |
| NUM.PRED_SUCC | 1,000 × 3 | ±1 correctness, boundary snapping (…00/…99), no digit-count underflow | **Verified** (mirror, 0 issues) |
| NUM.READ_WRITE | 1,000 × 3 | distinct values, same digit count, label uniqueness both languages | **Verified** (mirror, 0 issues) |
| NUM.GUARDIAN | deterministic delegation | rotates 8 real generators by seed | **Verified** by construction |

Additional word-level verification:
- English number words checked against the independent `num2words` library on 2,703 samples: **0 mismatches**.
- English and Bangla composed words checked for collisions across **all 100,000 values 0–99,999: 0 collisions** in either language (so word↔digit questions can never be ambiguous). Bangla 0–99 table has 100 unique entries.
- Bangla/English parity: both sides of every prompt/hint/explanation are generated from the same numeric values in the same generator call.
- Seed reproducibility: PRNG is a pure xorshift32; identical seeds produce identical streams (mirror-tested; Dart test included).

**Caveat (honest):** Bangla number-word forms (e.g. "দুই শত" style) and the স্থানীয়/স্বকীয় মান terminology require NCTB academic review before content freeze — mathematically verified, linguistically **Partially verified**.

## 4. Application startup, persistence, adaptive learning, UI

Could not be executed on a device here, therefore:

| Area | Status | Evidence available |
|---|---|---|
| First-launch flow (splash → language → profile → home) | **Not verified** (run integration_test) | Code path reviewed; post-frame boot fix applied; integration test written |
| Returning-user restore | **Not verified** | `restoreLast()` + splash logic; covered by manual QA checklist |
| Multi-profile isolation | **Partially verified** | Full lifecycle unit tests written (`test/unit/persistence_test.dart`) incl. restart simulation, reset isolation, cascade delete — pending local run |
| Adaptive learning anti-gaming | **Partially verified** | `test/unit/anti_gaming_test.dart` + `adaptive_difficulty_test.dart` + `mastery_calculator_test.dart` written — pending local run |
| DB corruption handling | **Partially verified** | Corrupt file → renamed to `.corrupt-<ts>` backup, fresh DB, user-visible notice (`db.recovered`) — logic reviewed, not executed |
| Parent gate bypass | **Partially verified** | Only gated `/parent-verified` route exists; no ungated route to dashboard (code inspection) |
| UI states/accessibility | **Partially verified** | Loading/empty/error states, reduced-motion star animation, semantics labels added; no screenshot/device audit possible |

## 5. Test inventory (written, awaiting local execution)

- `test/generators/generator_property_test.dart` — 9 generators × 3 difficulties × 400 seeds (=1,200/generator) + 200 reproducibility seeds each.
- `test/unit/` — mastery (incl. SRS 14.4 boundaries), adaptive difficulty (SRS 14.3 gates), anti-gaming, answer validator + Bangla digits, number words (incl. oracle-style cases, uniqueness), curriculum content (14 chapters, 9 lessons, known generators), rewards, seeded random, localization keys, persistence lifecycle (ffi sqlite).
- `integration_test/app_flow_test.dart` — first-launch to home (device required).

## 6. Bugs discovered and fixed this session

1. **FutureBuilder refetch loop** in world map, chapter, mistake review (future recreated every build → infinite refetch). Futures moved to `initState`.
2. **Expanded-form ambiguity** (0.2% of questions had two valid answers) — distractor subset-sum filter added; 12,000-case re-check clean.
3. **Splash dialog/navigation in initState** — moved behind `addPostFrameCallback`.
4. **CardThemeData/CardTheme version drift risk** — removed override.
5. **DB corruption previously unhandled** — backup-and-recover flow added with user notice.
6. **No profile selector** — added `/profiles` screen, splash routing, home switch action, 5-profile cap enforced.
7. **Parent dashboard reachable ungated from home** — now gate-first everywhere.

## 7. NCTB curriculum coverage (Chapter 1)

Covered by playable lessons: reading/writing large numbers (words↔digits), place value, face value, expanded form, comparing, ordering, predecessor/successor, sequences, mixed guardian assessment.
Awaiting academic validation (SRS 41): Bangla terminology (স্থানীয়/স্বকীয় মান, word composition style), number-range limits (assumed ≤99,999), hint phrasing, guardian pass criteria.

## 8. Real-toolchain verification progress (2026-07-19, on-device Windows run)

Environment now: Flutter 3.41.2, Dart 3.11.0, OpenJDK 21.0.10 (Android
Studio JBR), Android SDK 36 / platform 36.1, licences accepted, doctor OK.
Platform scaffolding generated (`android/`, `ios/`); application ID
`com.resilientsolutions.mathquest`; source preservation vs backup verified
byte-identical.

First real validation run results and fixes:
- `flutter pub get`: **Verified** (passed).
- `dart format .`: **Verified** (79 files, 42 reformatted).
- `flutter analyze` (first run): 4 errors, 13 infos. Fixed: missing
  `package:flutter/material.dart` import in integration test (undefined
  ElevatedButton/TextField); `.corrupt-<timestamp>` doc-comment HTML lint
  (backticked); 8 const-constructor lints on literal LocalizedText hints.
- `flutter test` (first run): 70 tests reached, 3 failures — all real,
  all root-caused:
  1. **NUM.SEQUENCE property failure** (difficulty 1, seed 0: terms
     415,417,419,421,423, missingIndex 4). Root cause: inclusive
     `nextInt(1, 4)` allows the last-term "find the next term" form
     (~24% of cases); the test contract (1..3) was wrong, not the
     generator. Contract documented in the generator, test corrected to
     1..4, exact-seed regression test added
     (`test/generators/sequence_regression_test.dart`).
  2. **NUM.GUARDIAN**: same root cause via delegation; regression test
     confirms the guardian preserves the delegated contract.
  3. **Mastery: all-wrong scored 20** (expected <20). Root cause:
     independence (15) and retention (5) were credited without any correct
     answer. Formula now gates both by accuracy (see
     docs/adaptive-learning-specification.md); regression suite added
     (`test/unit/mastery_regression_test.dart`): all-wrong = 0, guessing
     ≈32 < proficient, perfect = 100, inactivity costs ≤5 points.
- `test/widget_test.dart`: Flutter's injected counter template (would not
  compile) replaced with a real app smoke test — it **passed** on the
  first real run.

## 8a. Null-byte corruption incident (2026-07-19) — resolved

- **Discovery:** the second real validation run failed with embedded U+0000
  errors in six compiled files.
- **Full scan result:** 36 of 124 tracked text files contained null bytes —
  **all trailing-only** (792 bytes total; per-file counts logged in the
  repair output). No embedded nulls, no content damage.
- **Root cause:** source edits performed through the sandbox↔host folder
  mount padded the final partial block of written files with zero-fill on
  flush; the mount's read view can also lag the host (a stale truncated view
  of one file was observed and disproved against the host copy).
- **Repair:** trailing nulls stripped byte-exactly (UTF-8 validated,
  delete-then-write, read-back verified, SHA-256 logged per file). Forensic
  pre-repair state preserved at
  `E:\game app\backups\mathquest_bangladesh-null-corruption-20260719-033317`.
- **Completeness proof:** post-repair, all 78 lib/test Dart files were
  compared against the clean backup `...025109`: every non-intentionally
  changed file is identical up to `dart format` whitespace; the 11
  intentionally changed files were tail-verified structurally complete on
  the host filesystem.
- **Files restored from backup: none needed** (no embedded damage).
- **Widget-test timeout root cause:** `pumpAndSettle` cannot settle while
  the splash `CircularProgressIndicator` animates, and `databaseFactoryFfi`
  runs sqlite in a worker isolate the widget-test fake clock cannot drive.
  Fixed with `databaseFactoryFfiNoIsolate` + bounded `pump()` loops +
  `addTearDown` disposal; the integration test's `pumpAndSettle`-on-splash
  was hardened the same way.
- **Prevention:** all subsequent source edits use host-side atomic file
  tools; `scripts/check_source_integrity.ps1` (added) fails on any U+0000
  and now runs inside `scripts/verify_project.ps1` before analysis;
  `scripts/repair_null_bytes.ps1` (added) supports dry-run, per-file
  backups, and SHA-256 logging.

## 8c. Static validation checkpoint — PASSED (2026-07-19)

| Check | Result |
|---|---|
| Source integrity (no U+0000) | **Verified** — PASSED |
| `dart format` | **Verified** — 81 files, 0 changes needed |
| `flutter analyze` | **Verified** — No issues found (after 4 final const fixes) |
| Generator + sequence regression tests | **Verified** — 20 passed |
| Mastery + anti-gaming tests | **Verified** — 18 passed |
| Widget smoke test | **Verified** — 1 passed in 8 s |
| Full unit/widget suite | **Verified** — **82 passed in 24 s** |

Next: emulator runtime, integration tests, APK builds (section to follow).

## 8b. Remaining known issues

See `docs/remaining-work.md`. Headline items: no toolchain execution yet (this environment), narration/audio assets absent, Flame real-time scenes not used by Chapter 1, chapters 2–14 not playable.
