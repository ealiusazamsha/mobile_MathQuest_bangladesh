# Asset Licensing Register

Copyright © 2026 Resilient Solutions. All rights reserved.

## Scope

Audit of `assets/`, fonts, audio, images, animations, icons, and Android
resources as of the final-regression copyright pass.

## Curriculum JSON (`assets/curriculum/`)

| Asset class | Creator | Purpose | License / ownership | Modification | Redistribution |
|---|---|---|---|---|---|
| Chapter / lesson / skill / template JSON | Resilient Solutions (project authors) | Offline curriculum presentation | Original project materials | Yes (project) | With product |
| NCTB topic alignment | Bangladesh NCTB (reference only) | Scope of Class 4 math topics | Not owned by Resilient Solutions | N/A | Concepts only |

## Localization (`assets/i18n/`)

| Asset | Creator | Purpose | Ownership |
|---|---|---|---|
| `en.json`, `bn.json` | Resilient Solutions | UI strings | Original project materials |

## Fonts / audio / images / animations

| Path pattern | Status | Resolution |
|---|---|---|
| Custom `fonts/` directory | **Not present** in project tree | Material / platform fonts via Flutter |
| Custom `audio/` binary assets | Present — generative music + EN TTS scripts + BN silence stubs | See `docs/audio-assets.md`; Bangla studio voice pending |
| `assets/stories/` | Present — EN/BN chapter stories | Original Resilient Solutions text |
| Custom illustration PNGs under `assets/images` | **Not present** as a dedicated image pack | UI uses Material icons + theme tokens |
| Lottie / Rive animation files | **Not present** | Flutter `AnimationController` UI motion only |
| Android launcher / splash | Flutter default / project Android resources | Treat as project packaging assets; replace before store polish if required |

## Uncertain assets policy

If an asset’s license, ownership, or redistribution rights cannot be
established, it must be removed or replaced before claiming Play Store
readiness. No uncertain third-party media were shipped in this pass.

## Evidence

- `pubspec.yaml` asset declarations
- `docs/audio-assets.md`
- In-app About/Legal asset acknowledgement copy
