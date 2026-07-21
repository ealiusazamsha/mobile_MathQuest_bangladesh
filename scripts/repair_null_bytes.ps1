# Removes U+0000 bytes from tracked text-source files.
# Usage:
#   scripts\repair_null_bytes.ps1 -DryRun    # list affected files only
#   scripts\repair_null_bytes.ps1            # repair with per-file backup + hash log
param([switch]$DryRun)

$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")

$exts = @(".dart", ".yaml", ".yml", ".json", ".md", ".kts", ".gradle",
          ".xml", ".plist", ".swift", ".kt", ".properties", ".ps1", ".sh")
$skipPattern = "\\(\.git|\.dart_tool|build|\.idea)(\\|$)"
$logPath = "scripts\null_repair_log.txt"

function Get-Sha([byte[]]$bytes) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    ([System.BitConverter]::ToString($sha.ComputeHash($bytes))).Replace("-", "").Substring(0, 12)
}

$found = 0
Get-ChildItem -Recurse -File | Where-Object {
    $exts -contains $_.Extension.ToLower() -and
    $_.FullName -notmatch $skipPattern
} | ForEach-Object {
    $bytes = [System.IO.File]::ReadAllBytes($_.FullName)
    $nulls = @($bytes | Where-Object { $_ -eq 0 }).Count
    if ($nulls -eq 0) { return }
    $found++
    if ($DryRun) {
        Write-Host ("WOULD REPAIR: " + $_.FullName + " (" + $nulls + " nulls)")
        return
    }
    $origSha = Get-Sha $bytes
    [System.IO.File]::WriteAllBytes("$($_.FullName).nullbak", $bytes)
    $clean = [byte[]]($bytes | Where-Object { $_ -ne 0 })
    [System.IO.File]::WriteAllBytes($_.FullName, $clean)
    $newSha = Get-Sha $clean
    $entry = "$(Get-Date -Format o) | $($_.FullName) | removed=$nulls | $origSha -> $newSha"
    Add-Content -Path $logPath -Value $entry
    Write-Host ("REPAIRED: " + $_.FullName + " (-" + $nulls + " nulls, backup .nullbak)")
}

if ($found -eq 0) { Write-Host "No null bytes found." -ForegroundColor Green }
elseif ($DryRun)  { Write-Host "$found file(s) need repair. Re-run without -DryRun." }
else              { Write-Host "$found file(s) repaired. Log: $logPath" -ForegroundColor Green }
