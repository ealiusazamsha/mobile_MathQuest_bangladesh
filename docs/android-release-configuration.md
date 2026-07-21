# Android release configuration

Recorded: 2026-07-19 (copyright / final-regression pass)

Copyright © 2026 Resilient Solutions. All rights reserved.

## Identity

| Field | Value |
|---|---|
| Application ID | `com.resilientsolutions.mathquest` |
| Namespace | `com.resilientsolutions.mathquest` |
| App label | MathQuest Bangladesh |
| Developer attribution | Resilient Solutions (About/Legal, Settings, store draft) |
| Version name | `0.1.0` (from `pubspec.yaml`) |
| Version code | `1` |
| Orientation | Portrait (`android:screenOrientation="portrait"`) |
| Signing (release buildType) | **Debug signed** (`signingConfig = debug`) — not production signed |

## SDK levels

Resolved via Flutter Gradle plugin defaults at build time (`flutter.minSdkVersion`, `flutter.targetSdkVersion`, `flutter.compileSdkVersion`). Exact integers are those of the Flutter SDK used for the build (project environment notes Flutter 3.41.x).

## Permissions

Main manifest (`android/app/src/main/AndroidManifest.xml`):

- No `INTERNET` permission declared in the application manifest.
- No location, camera, microphone, contacts, or storage permissions declared.
- Package-visibility `<queries>` for `PROCESS_TEXT` only (Flutter text plugin).

Debug/profile manifests may add tooling permissions; release should be audited from the merged release manifest after each build.

## Network / cleartext

- No intentional network features in product code for gameplay.
- Cleartext traffic not enabled by this project’s main manifest.
- Offline-first curriculum and SQLite persistence.

## Backup

- No custom `android:allowBackup` override in main manifest (platform default applies).
- Local learner data lives in SQLite + SharedPreferences.

## Signing

| Build | Signing |
|---|---|
| Debug APK | Debug signed |
| Release APK / AAB (current) | **Debug signed** — `android/app/build.gradle.kts` sets `signingConfig = signingConfigs.getByName("debug")` with TODO for production keys |

**Release signing status: Debug signed (not production).**

Play Store upload requires a production keystore and Play App Signing configuration. Until that is configured, Play Store readiness remains **Not verified**.

## ProGuard / R8

- No custom `proguard-rules.pro` referenced in `build.gradle.kts`.
- Flutter release uses R8/minify defaults for the current Flutter Android toolchain.

## Icons / splash

- Launcher icon: `@mipmap/ic_launcher`
- Launch theme: `@style/LaunchTheme` / `NormalTheme` (Flutter template)

## Remaining release blockers

1. Replace debug signing with a production keystore.
2. Confirm merged release manifest permissions after production signing change.
3. Complete Families / privacy policy artifacts if publishing to Play.
