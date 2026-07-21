# Time analytics definitions

Copyright © 2026 Resilient Solutions. All rights reserved.

## Active time

Seconds the learner spends in a timed learning section while the app is
foregrounded and the section timer is not paused. This is the primary
performance metric for Parent Dashboard and section result cards.

## Paused time

Seconds accumulated while the child (or parent) pauses the section timer
overlay, or while a system interruption holds the timer paused.

## Background time

Wall-clock time while the app is inactive or backgrounded. **Excluded** from
active learning time. The timer pauses on app lifecycle pause and resumes on
resume according to settings.

## Overtime

Active seconds beyond the configured `targetSeconds`. Overtime is recorded and
labelled “Extra time”; it never auto-submits answers, removes rewards, or
shames the learner.

## Section completion

A timing session reaches `completionResult = completed` when the lesson phase
finishes successfully. Rewards remain driven by curriculum progress / reward
services — not by timer callbacks alone.

## Story completion

A story segment is marked heard when narration finishes or the learner
explicitly skips after captions are shown. Skipped segments remain unlocked for
replay in the Story Journal.

## Narration completion

Narration ends when audio/TTS finishes, the learner skips, or voice is
disabled (captions only).

## Skipped narration

Learner chose skip; captions remain available; story progress records
`skipped: true` where applicable.
