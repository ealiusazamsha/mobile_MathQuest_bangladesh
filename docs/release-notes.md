# Release notes — MathQuest Bangladesh 0.1.0+1

Copyright © 2026 Resilient Solutions. All rights reserved.

**Developed by Resilient Solutions.**

## What’s in this candidate

- NCTB Class 4 aligned Chapters 1–14, bilingual bn/en, offline SQLite progress.
- Centralized `AudioController` (music, SFX, narration ducking, lifecycle).
- Section countdown timers + active-time analytics (schema v2).
- Story Journal + bilingual chapter stories (guide **Nodi** / **নদী**).
- Parent Dashboard learning-time analytics with non-punitive wording.
- Achievements + final-game crystal flow.
- About & Legal with copyright and open-source licenses.
- Host automated suite expanded for timer/audio/story coverage.
- Android integration suites include timer, audio, story, and prior curriculum suites.

## Copyright

© 2026 Resilient Solutions. All rights reserved.  
© ২০২৬ Resilient Solutions। সর্বস্বত্ব সংরক্ষিত।

No formal copyright or trademark registration is claimed in this release notes file.

## Known limitations

- Bangla narration: captions + optional on-device TTS; studio voice pending.
- Release builds currently **debug-signed** — not Play Store / production ready.
- Formal privacy certifications (COPPA / GDPR-K / Play Families) **not verified**.
- Full human audio/timer QA still an owner gate.

## Upgrade notes

- DB schema **v2**: adds `section_timing_sessions` and `story_progress`.
- Existing profiles/progress preserved via forward migration.
- Rollback to v1 is not supported without restoring a pre-v2 database backup.
- New settings keys default safely (auto-play stories off; music preferences additive).
