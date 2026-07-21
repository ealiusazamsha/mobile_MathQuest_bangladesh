# Final UI screenshots

Captured from `emulator-5554` via `scripts/capture_store_screenshots.ps1` +
`integration_test/screenshot_evidence_test.dart` /
`screenshot_evidence_part2_test.dart` (adb `screencap`).

## Status: Partially verified

| Metric | Value |
|---|---|
| Required frames | 41 |
| PNG files present (`NN-*.png`) | 37 |
| Missing | `30-incorrect-feedback`, `31-correct-feedback`, `32-worked-solution`, `33-lesson-reward` |

## Integrity notes

- Several early frames share identical byte sizes (splash/language pair; hint ladder; settings/reduced-motion; final-map trio). Treat those as **needs visual QA** before Play Store upload — do not assume every filename is a distinct product state.
- `39-parent-dashboard.png` is unusually small; re-capture before store submission.
- No fabricated/renamed placeholders for the four missing feedback/reward frames.
- Debug banner: integration harness uses debug build; release store shots should be re-taken from a release APK without developer overlays.

## Path

`docs/screenshots/final-ui/`
