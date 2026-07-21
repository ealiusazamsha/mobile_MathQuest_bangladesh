# Audio assets register

Copyright © 2026 Resilient Solutions. All rights reserved.

## Size report (local workspace)

| Category | Approx bytes | Notes |
|---|---|---|
| Music loops | ~1.46 MB | Generative WAV loops under `assets/audio/music/` |
| SFX | ~47 KB | Soft correct/incorrect/reward/timer cues |
| Voice EN | ~5.1 MB | System.Speech-generated female WAV (scripted RS text) |
| Voice BN | ~81 KB | Silence stubs; captions + on-device TTS fallback |

## Music tracks

| File | Context | License |
|---|---|---|
| splash_loop.wav | Splash / onboarding | Original generative; Resilient Solutions |
| home_loop.wav | Student home | Original generative; Resilient Solutions |
| map_loop.wav | World map | Original generative; Resilient Solutions |
| lesson_loop.wav | Lesson / guided / practice | Original generative; Resilient Solutions |
| guardian_loop.wav | Guardian assessment | Original generative; Resilient Solutions |
| achieve_loop.wav | Achievements / completion cue | Original generative; Resilient Solutions |

No lyrics, no commercial songs, no network streaming.

## Narration

| Language | Delivery | Ownership claim |
|---|---|---|
| English | Bundled WAV from Windows System.Speech | Script text owned by RS; engine not owned |
| Bangla | Silence stub + flutter_tts when available | Script text owned by RS; OEM TTS not owned |

Do **not** claim Resilient Solutions owns Microsoft Speech or OEM Bangla voices.

## Package licenses

See `THIRD_PARTY_NOTICES.md` for `audioplayers` and `flutter_tts`.
