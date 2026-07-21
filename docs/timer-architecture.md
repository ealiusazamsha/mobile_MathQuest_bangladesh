# Timer architecture

Copyright © 2026 Resilient Solutions. All rights reserved.

## Model

`SectionTimer` tracks target, active elapsed, paused, overtime.
Overtime never auto-submits answers.

## Metadata

`assets/curriculum/timers/section_timers.json`

## Persistence

SQLite schema v2 table `section_timing_sessions` (profile-isolated).
Checkpoint writes every ~15s active time + on completion (not every tick).

## Active time excludes

Background / inactive app, pause overlay, compulsory story before section start.
Optional narration during a timed section is not auto-paused (child can skip).
