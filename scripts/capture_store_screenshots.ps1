# Captures store/UI screenshots by watching MQ_SHOT_READY markers in the
# flutter test log and saving adb screencap into docs/screenshots/final-ui/.

$ErrorActionPreference = "Continue"
$env:Path = "$env:LOCALAPPDATA\Android\Sdk\platform-tools;$env:Path"
Set-Location (Split-Path $PSScriptRoot -Parent)

$device = "emulator-5554"
$outDir = Join-Path (Get-Location) "docs\screenshots\final-ui"
$logDir = "docs\_android-regression\production-readiness-v4"
$log = Join-Path (Get-Location) "$logDir\screenshot_evidence_test.log"
New-Item -ItemType Directory -Path $outDir, $logDir -Force | Out-Null
if (Test-Path $log) { Remove-Item $log -Force }
New-Item -ItemType File -Path $log -Force | Out-Null

# Keep prior non-required captures; remove numbered store frames before re-pull.
Get-ChildItem $outDir -Filter "*.png" | Where-Object {
  $_.Name -match '^\d{2}-'
} | Remove-Item -Force -ErrorAction SilentlyContinue

adb -s $device shell "rm -rf /sdcard/Download/mathquest-shots; mkdir -p /sdcard/Download/mathquest-shots" | Out-Null

$seen = @{}
$watcher = Start-Job -ScriptBlock {
  param($logPath, $deviceId, $hostOut)
  $localSeen = @{}
  for ($i = 0; $i -lt 3600; $i++) {
    Start-Sleep -Milliseconds 400
    if (-not (Test-Path $logPath)) { continue }
    $content = Get-Content -LiteralPath $logPath -Raw -ErrorAction SilentlyContinue
    if ([string]::IsNullOrEmpty($content)) { continue }
    $matches = [regex]::Matches($content, 'MQ_SHOT_READY:([A-Za-z0-9\-]+)')
    foreach ($m in $matches) {
      $name = $m.Groups[1].Value
      if ($localSeen.ContainsKey($name)) { continue }
      $localSeen[$name] = $true
      Start-Sleep -Milliseconds 1200
      $remote = "/sdcard/Download/mathquest-shots/$name.png"
      & adb -s $deviceId shell screencap -p $remote
      $dest = Join-Path $hostOut "$name.png"
      & adb -s $deviceId pull $remote $dest 2>$null | Out-Null
      if (Test-Path $dest) {
        Write-Output "CAPTURED $name $((Get-Item $dest).Length)"
      } else {
        Write-Output "FAILED $name"
      }
    }
    if ($content -match 'MQ_SHOT_DONE' -or $content -match 'Some tests failed' -or $content -match 'All tests passed') {
      Write-Output "WATCHER_STOP"
      return
    }
  }
} -ArgumentList $log, $device, $outDir

$suite = if ($env:MQ_SHOT_SUITE) { $env:MQ_SHOT_SUITE } else { "integration_test/screenshot_evidence_test.dart" }
Write-Host "Starting screenshot integration test: $suite"
$test = Start-Job -ScriptBlock {
  param($cwd, $logPath, $deviceId, $suitePath)
  Set-Location $cwd
  $env:Path = "$env:LOCALAPPDATA\Android\Sdk\platform-tools;$env:Path"
  flutter test $suitePath -d $deviceId --reporter expanded *> $logPath
  return $LASTEXITCODE
} -ArgumentList (Get-Location).Path, $log, $device, $suite

Wait-Job $test -Timeout 1500 | Out-Null
$testExit = 1
if ($test.State -eq 'Completed') {
  $testExit = Receive-Job $test
} else {
  Stop-Job $test -ErrorAction SilentlyContinue
  $testExit = 124
}
Remove-Job $test -Force -ErrorAction SilentlyContinue

Start-Sleep -Seconds 2
$jobOut = @()
if ($watcher.State -eq 'Completed') {
  $jobOut = @(Receive-Job $watcher)
} else {
  $jobOut = @(Receive-Job $watcher -ErrorAction SilentlyContinue)
  Stop-Job $watcher -ErrorAction SilentlyContinue
}
Remove-Job $watcher -Force -ErrorAction SilentlyContinue

# Also pull any device-side captures as a fallback.
adb -s $device pull /sdcard/Download/mathquest-shots/. $outDir 2>$null | Out-Null

$pngs = @(Get-ChildItem (Join-Path $outDir "??-*.png") -ErrorAction SilentlyContinue)
$summary = @("TEST_EXIT=$testExit", "PNG_COUNT=$($pngs.Count)") + $jobOut + ($pngs | ForEach-Object { "$($_.Name) $($_.Length)" })
$summary | Set-Content (Join-Path $logDir "screenshot_SUMMARY.txt")
Write-Host ($summary -join "`n")
$pngs | Select-Object Name, Length | Format-Table -AutoSize
exit $(if ($pngs.Count -ge 20) { 0 } else { $testExit })
