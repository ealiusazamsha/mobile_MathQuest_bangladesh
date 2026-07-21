# Source integrity check: fails (exit 1) if any tracked text-source file
# contains a U+0000 null byte. Added after the 2026-07-19 incident in which
# mount-layer writes padded 36 files with trailing nulls.
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")

$exts = @(".dart", ".yaml", ".yml", ".json", ".md", ".kts", ".gradle",
          ".xml", ".plist", ".swift", ".kt", ".properties", ".ps1", ".sh")
$skipPattern = "\\(\.git|\.dart_tool|build|\.idea)(\\|$)"

$bad = @()
Get-ChildItem -Recurse -File | Where-Object {
    $exts -contains $_.Extension.ToLower() -and
    $_.FullName -notmatch $skipPattern
} | ForEach-Object {
    $bytes = [System.IO.File]::ReadAllBytes($_.FullName)
    if ($bytes -contains 0) { $bad += $_.FullName }
}

if ($bad.Count -gt 0) {
    Write-Host "NULL BYTES FOUND in $($bad.Count) file(s):" -ForegroundColor Red
    $bad | ForEach-Object { Write-Host "  $_" }
    Write-Host "Run scripts\repair_null_bytes.ps1 -DryRun to inspect." -ForegroundColor Yellow
    exit 1
}
Write-Host "Source integrity OK: no U+0000 in tracked text files." -ForegroundColor Green
exit 0
