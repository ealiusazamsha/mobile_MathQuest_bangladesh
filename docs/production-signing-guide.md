# Production signing guide

Copyright © 2026 Resilient Solutions. All rights reserved.

## Current status

Release builds fall back to **debug signing** when `android/key.properties` is
absent. That is intentional for local smoke tests and is **not** Play Store
ready.

## Owner-controlled keystore (required)

1. Create an upload keystore **outside** this repository, for example:

```powershell
keytool -genkey -v `
  -keystore "C:\Users\YOU\secure\mathquest-upload.jks" `
  -keyalg RSA -keysize 2048 -validity 10000 `
  -alias upload
```

2. Copy `android/key.properties.example` to `android/key.properties` (gitignored)
   or keep a properties file outside the repo and point `storeFile` at the
   absolute keystore path.

3. Fill placeholders only on the owner machine:

```text
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=C:/Users/YOU/secure/mathquest-upload.jks
```

4. Backup the `.jks` and passwords in the owner’s secure vault. Loss of the
   upload key blocks Play updates unless Play App Signing recovery applies.

## Build signed release

```powershell
Set-Location "E:\game app\mathquest_bangladesh"
flutter build apk --release
flutter build appbundle --release
```

## Verify certificate metadata (no secrets)

```powershell
$apk = ".\build\app\outputs\flutter-apk\app-release.apk"
# apksigner / jarsigner -verify -verbose -certs  (record SHA-256 cert digest only)
```

Record only: subject CN/org if present, validity dates, certificate SHA-256.
Never print keystore passwords.

## Version policy

Current `pubspec.yaml`: `0.1.0+1` (`versionName=0.1.0`, `versionCode=1`).

Bump to `1.0.0+1` (or higher `versionCode`) **only after**:

- Owner confirms version code `1` was never uploaded to Play Console, **or**
- Owner chooses the next free `versionCode` if `1` was already used
- Production keystore is configured and backed up

## Git hygiene

Ignored: `android/key.properties`, `*.jks`, `*.keystore`, `secrets/`.
