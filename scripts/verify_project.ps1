# Repeatable local verification (PowerShell). Stops on first failure.
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")

function Invoke-Step($name, $cmd) {
    Write-Host "== $name ==" -ForegroundColor Cyan
    & $cmd[0] $cmd[1..($cmd.Length-1)]
    if ($LASTEXITCODE -ne 0) {
        Write-Host "FAILED: $name" -ForegroundColor Red
        exit $LASTEXITCODE
    }
}

Invoke-Step "flutter --version" @("flutter", "--version")
Invoke-Step "flutter pub get"   @("flutter", "pub", "get")

Write-Host "== source integrity (no null bytes) ==" -ForegroundColor Cyan
& powershell -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "check_source_integrity.ps1")
if ($LASTEXITCODE -ne 0) { Write-Host "FAILED: source integrity" -ForegroundColor Red; exit 1 }

Invoke-Step "dart format check" @("dart", "format", "--set-exit-if-changed", ".")
Invoke-Step "flutter analyze"   @("flutter", "analyze")
Invoke-Step "flutter test"      @("flutter", "test")

Write-Host ""
Write-Host "All verification steps passed." -ForegroundColor Green
Write-Host "Optional: flutter test integration_test ; flutter build apk --debug"
