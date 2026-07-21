# Child privacy and safety review

Recorded: 2026-07-19 (copyright / About-Legal pass)

Copyright © 2026 Resilient Solutions. All rights reserved.

**Disclaimer:** This is an engineering inventory against the current codebase. It is **not** a legal determination of COPPA, GDPR-K, Bangladesh data-protection law, or Google Play Families compliance.

## Data collected / stored locally

| Data | Purpose | Storage |
|---|---|---|
| Nickname (free text, sanitized) | Profile display | SQLite `student_profiles` |
| Avatar index | Visual identity | SQLite |
| Preferred language | UI locale | SQLite + SharedPreferences |
| Lesson/skill progress, attempts, hints | Learning | SQLite |
| Coins, XP, stars, reward ledger | Motivation | SQLite |
| Accessibility/audio settings | Preferences | SharedPreferences |
| Section timing sessions | Learning-time analytics | SQLite `section_timing_sessions` |
| Story segment heard/skipped | Story Journal | SQLite `story_progress` |

No email, phone, school ID, precise location, photos, or government ID fields are collected by the app.

Narration uses **on-device** bundled audio and optional on-device TTS only. Child profile
data and progress are **not** sent to cloud voice services.

## Sensitive access

| Capability | Present? |
|---|---|
| Location | No |
| Camera | No |
| Microphone | No |
| Advertising SDKs | No |
| Analytics SDKs | No |
| Crash reporting SDKs | No (beyond platform defaults) |
| Third-party account login | No |

## Network

- Gameplay is designed offline-first.
- Main app manifest does not declare `INTERNET` for product features.
- No in-app external links or webviews are part of the core student loop audited here.

## Parent controls

- Parent Dashboard behind an arithmetic gate (`ParentGateDialog`).
- Profile reset / progress deletion available from Parent Dashboard with confirmation.
- Gate is a soft barrier (not strong authentication).
- About & Legal is reachable from Settings and Parent Dashboard (offline privacy summary + open-source licenses).

## Deletion / retention

- Profile delete cascades progress (repository cascade).
- Reset clears progress for one student.
- No cloud sync → data remains on device until cleared/uninstalled.
- No data-export feature yet.

## Safety UX

- Supportive incorrect-answer feedback (no shame ranking).
- Optional sound/haptics; usable with sound off.
- Portrait-only student UI.

## Current readiness (honest)

| Claim | Status |
|---|---|
| Reasonable local-only child learning data model | Partially verified |
| No ads/analytics in codebase | Verified (current deps) |
| Strong parental authentication | Not verified |
| Formal COPPA / GDPR-K / Play Families legal review | **Not verified** |
| Privacy policy / data-safety form for Play | **Not verified** |
