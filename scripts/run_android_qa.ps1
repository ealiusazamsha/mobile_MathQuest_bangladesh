# Android QA gate: toolchain -> device -> integration tests -> debug APK.
# Stops on first failure with a non-zero exit code.
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")

function Fail($msg) { Write-Host "FAILED: $msg" -ForegroundColor Red; exit 1 }

Write-Host "== 1/5 Android toolchain ==" -ForegroundColor Cyan
flutter doctor
if ($LASTEXITCODE -ne 0) { Fail "flutter doctor" }

# Guard: flutter create must not have injected its default counter test.
if (Test-Path ".\test\widget_test.dart") {
  $wt = Get-Content ".\test\widget_test.dart" -Raw
  if ($wt -match "MyApp") { Fail "stale generated test/widget_test.dart present - delete it" }
}

Write-Host "== 2/5 Android device detection ==" -ForegroundColor Cyan
$devices = flutter devices --machine | ConvertFrom-Json
$android = $devices | Where-Object { $_.targetPlatform -like "android*" } | Select-Object -First 1
if (-not $android) { Fail "no Android device/emulator online (flutter emulators --launch <id>)" }
Write-Host ("Using device: " + $android.name + " (" + $android.id + ")")

Write-Host "== 3/5 Unit tests ==" -ForegroundColor Cyan
flutter test
if ($LASTEXITCODE -ne 0) { Fail "flutter test" }

Write-Host "== 4/5 Integration tests ==" -ForegroundColor Cyan
flutter test integration_test -d $android.id
if ($LASTEXITCODE -ne 0) { Fail "integration tests" }

Write-Host "== 5/5 Debug APK ==" -ForegroundColor Cyan
flutter build apk --debug
if ($LASTEXITCODE -ne 0) { Fail "debug APK build" }
if (-not (Test-Path ".\build\app\outputs\flutter-apk\app-debug.apk")) { Fail "APK missing after build" }

Write-Host ""
Write-Host "Android QA gate passed." -ForegroundColor Green
Write-Host "APK: build\app\outputs\flutter-apk\app-debug.apk"
