# Chapters 2–14 Verification Report

Labels: Verified / Partially verified / Not verified / Blocked — evidence-based.

## Batch A — Chapters 2–4 (**Verified** 2026-07-19)

Authoritative Batch A closeout: `docs/chapters-1-14-verification-report.md`.

### Interrupted-session recovery
The previous session ended mid-batch. Recovery audit (this session):
- Forensic checkpoint: `E:\game app\backups\mathquest-batch-a-partial-20260719-074213` (106 files).
- Reference backup: `E:\game app\backups\mathquest-bangladesh-before-chapters-2-14-20260719-061918` (191 files).
- Interruption point identified precisely: `chapters.json` had chapters 2–3
  updated, chapter 4 untouched; generator files, registry, activity router
  and vertical-operation activity were complete (verified on host);
  lessons files, i18n keys, tests and route guard were absent.
- Files repaired: none needed (all prior writes were host-side and intact).
  A JSON parse failure reported through the sandbox mount was disproved
  against the host file (stale mount cache).
- Files restored from backup: none.

### Implementation inventory (Batch A)
- Generators (18): ADD.VERTICAL, ADD.CARRYING, SUB.VERTICAL, SUB.BORROWING,
  AS.WORD_PROBLEMS, ADD.GUARDIAN; MUL.FACTS, MUL.EQUAL_GROUPS, MUL.ARRAYS,
  MUL.MULTI_DIGIT, MUL.WORD_PROBLEMS, MUL.GUARDIAN; DIV.SHARING,
  DIV.GROUPING, DIV.REMAINDER, DIV.LONG, DIV.WORD_PROBLEMS, DIV.GUARDIAN —
  all deterministic (seeded xorshift32), bilingual, with 3-stage hints,
  worked solutions and presentation metadata.
- Contract guarantees encoded in generators and tests: ADD.VERTICAL never
  carries; ADD.CARRYING always carries; SUB.VERTICAL never borrows;
  SUB.BORROWING always borrows and stays positive; sharing/grouping/word
  and DIV.LONG divide exactly; DIV.REMAINDER keeps 1 ≤ remainder < divisor
  with unique quotient/remainder options; guardians delegate only within
  their own chapter and stay seed-reproducible.
- New activity: `vertical_operation` (stacked operands, tabular digits,
  bn/en digit display, operator semantics labels, debounced submit via the
  existing session lock). MUL.ARRAYS renders a dot array inside the shared
  numeric-entry activity.
- Curriculum content: `chapter_02/03/04_lessons.json` — 6 lessons each
  (5 skills + guardian), original Bangladesh-context stories (bridge/market
  in Sum Village; drumbeats/orchard/school shop in the Forest;
  boats/lighthouse at the Harbour), concept text, guided/practice/mastery
  counts. `chapters.json`: chapters 2–4 playable with lesson lists;
  chapters 5–14 untouched (still locked, metadata only).
- Localization: 18 new skill keys in both bn and en (parity test covers).
- Route guard: ChapterScreen now recomputes prerequisite unlocking from
  persisted progress — direct /chapter/<id> navigation cannot bypass locks.
- Tests added: `test/generators/arithmetic_generators_test.dart`
  (900 curriculum-boundary cases per generator: carry/borrow presence,
  exact division, remainder bounds, bilingual operand parity, guardian
  delegation) plus generic property-test branches for vertical_operation
  and arithmetic numeric_entry; curriculum tests extended (6 lessons per
  chapter, generator registration, lesson-id uniqueness/consistency).

### Status
| Item | Status |
|---|---|
| Chapter 2 code/content/tests | **Verified** — suite + on-device integration |
| Chapter 3 code/content/tests | **Verified** — suite; on-device guardian Not verified |
| Chapter 4 code/content/tests | **Verified** — suite; on-device guardian Not verified |
| Chapter 1 regression protection | **Verified** — suite + prior emulator |
| Android runtime (chapters 2–4) | **Partially verified** — see android-runtime-report |
| Batch A APK | **Verified** — artifact + SHA-256 recorded |

## Batch B — Chapter 5 started (2026-07-19)
OPS generators + `chapter_05_lessons.json` + i18n + registry. Chapters 6–7 pending.

## Batches C–E (Chapters 8–14)
**Not verified — not implemented.** Metadata and locked map entries only.
