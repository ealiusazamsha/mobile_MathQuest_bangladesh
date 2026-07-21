# Audio architecture

Copyright © 2026 Resilient Solutions. All rights reserved.

## Package

- `audioplayers` — music + SFX + bundled voice playback
- `flutter_tts` — offline on-device TTS fallback (especially Bangla)

License: see `THIRD_PARTY_NOTICES.md` (MIT / BSD-style as published by package authors).

## Settings persistence (global SharedPreferences)

Music, voice, SFX, haptics, auto-play stories, show timer, timer reminder sounds.
Not per-profile (matches existing accessibility settings architecture).

## Controller

`AudioController` (`lib/core/audio/audio_controller.dart`) is the single source of truth.
Screens must not create unmanaged `AudioPlayer` instances.

## Ducking

During narration, music volume is reduced to ~22% of the user setting, then restored.

## Lifecycle

App pause/inactive stops music and narration; resume restores music if enabled.
