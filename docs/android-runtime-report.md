# Android runtime report — audio / timer / story pass

Copyright © 2026 Resilient Solutions. All rights reserved.

## Device

- `emulator-5554`
- Android 14 / API 34

## Result

| Metric | Value |
|---|---|
| Suites | **25/25** passed |
| Tests | **73/73** passed |

Includes prior curriculum suites plus:

- `timer_runtime_test.dart`
- `time_analytics_runtime_test.dart`
- `audio_settings_runtime_test.dart`
- `audio_lifecycle_runtime_test.dart`
- `bilingual_narration_runtime_test.dart`
- `story_journal_runtime_test.dart`
- `story_progression_runtime_test.dart`

## Notes

- `kotlin.incremental=false` in `android/gradle.properties` mitigates Kotlin
  incremental cache failures under the space-containing path `E:\game app\...`.
- Integration `TestEnv` disables auto-play stories and music by default for
  deterministic runs; dedicated audio/story suites cover those paths.
- Bangla studio voice remains captions + optional on-device TTS fallback.
