# Third-Party Notices

MathQuest Bangladesh depends on open-source packages declared in `pubspec.yaml`
and resolved in `pubspec.lock`. License texts for Flutter and packages are also
available offline in the app via `showLicensePage`.

Do not treat this file as a substitute for the license files shipped by each
package. Versions below reflect the project’s declared constraints; exact
resolved versions are in `pubspec.lock`.

## Flutter / Dart SDK

| Name | Publisher | Purpose | License (typical) | Commercial use |
|---|---|---|---|---|
| Flutter SDK | Google / Flutter authors | UI framework | BSD-3-Clause | Permitted under license |
| Dart SDK | Google / Dart authors | Language runtime | BSD-3-Clause | Permitted under license |
| flutter_localizations | Flutter | Material/Cupertino l10n | BSD-3-Clause | Permitted under license |

## Direct Dart dependencies

| Name | Purpose | Declared version | License source |
|---|---|---|---|
| flutter_riverpod | State management | ^2.6.1 | Package LICENSE via pub.dev |
| go_router | Declarative routing | ^14.6.2 | Package LICENSE via pub.dev |
| sqflite | Local SQLite | ^2.4.1 | Package LICENSE via pub.dev |
| path | Path utilities | ^1.9.0 | Package LICENSE via pub.dev |
| path_provider | App directories | ^2.1.5 | Package LICENSE via pub.dev |
| shared_preferences | Settings prefs | ^2.3.3 | Package LICENSE via pub.dev |
| flame | Game-scene scaffolding | ^1.23.0 | Package LICENSE via pub.dev |
| audioplayers | Music / SFX / voice playback | ^6.1.0 | Package LICENSE via pub.dev |
| flutter_tts | On-device TTS fallback | ^4.2.0 | Package LICENSE via pub.dev |
| uuid | Attempt IDs | ^4.5.1 | Package LICENSE via pub.dev |

## Dev dependencies

| Name | Purpose | Declared version |
|---|---|---|
| flutter_test | Host tests | SDK |
| integration_test | On-device tests | SDK |
| flutter_lints | Lint rules | ^5.0.0 |
| sqflite_common_ffi | Desktop/CI SQLite | ^2.3.4 |

## Assets

Original curriculum presentation JSON, UI copy, and game flow created for this
project are Resilient Solutions materials except where noted in
`docs/asset-licensing-register.md`.

Mathematical concepts and NCTB topic alignment are not proprietary claims.

## Attribution requirement

Most Flutter ecosystem packages use BSD-3-Clause or similarly permissive
licenses that allow redistribution with notice. Keep this file and the in-app
license page available in release builds.
