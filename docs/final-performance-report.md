# Final performance report

Copyright © 2026 Resilient Solutions. All rights reserved.

Recorded: 2026-07-19 · device `emulator-5554` (Android 14 / API 34)

## Artifact sizes (clean rebuild `20260719-165859`)

| Artifact | Bytes | Approx |
|---|---:|---|
| Debug APK | 158,891,560 | 151.5 MB |
| Release APK | 59,743,252 | 57.0 MB |
| Release AAB | 49,518,352 | 47.2 MB |

## Startup / navigation (qualitative on emulator)

| Metric | Observation | Status |
|---|---|---|
| Cold start to splash | Splash + copyright footer appear; routes to home/onboarding | Partially verified |
| Warm start | Relaunch via integration persistence suite | Verified (suite) |
| Student home | Scrollable; Achievements CTA reachable | Verified (Android) |
| World map | 14 regions; scroll for later chapters | Verified (Android) |
| Lesson start | Title-based open → intro → activity | Verified (Android) |
| Question transitions | No RenderFlex / fatal in final Logcat | Verified (Logcat) |
| Animation smoothness | Emulator; reduced-motion supported | Partially verified |
| Memory / large history | Not instrumented with profiler in this pass | Not verified |
| AnimationController disposal | Splash disposes controller; no leak hunt beyond code review | Partially verified |
| Asset loading | Curriculum JSON on demand; no full preload of media pack | Partially verified |

## Issues watched

| Risk | Finding |
|---|---|
| Dropped frames | Not measured with systrace |
| Continuous hidden animation | Splash stops after route; reduced motion disables |
| Overlarge assets | No large image/audio pack shipped |
| Startup load all curriculum | Chapters/lessons load by id |

## Honest summary

Release APK size (~57 MB) is acceptable for an offline curriculum app. Formal frame-time and memory profiling remain **Not verified**.
