<#
.SYNOPSIS
    Smoke test: does the mod load without [ERROR] lines in error.log?

.DESCRIPTION
    HOI4 writes logs to "<UserDir>\logs\error.log" when launched with -debug.
    Workflow:
      1. tools\smoke.ps1 -Clear -Launch      # clear log, start the game
      2. (get to the main menu / into 1936, then quit)
      3. tools\smoke.ps1                     # read the verdict; exit code 1 = errors

    Exit codes: 0 = no [ERROR] lines, 1 = [ERROR] lines found, 2 = no log file.

.PARAMETER Clear
    Truncate error.log before you launch the game.

.PARAMETER Launch
    Start hoi4.exe with -debug (does not wait for it to exit).

.PARAMETER Max
    How many error lines to print. Default 25.
#>
[CmdletBinding()]
param(
    [switch]$Clear,
    [switch]$Launch,
    [int]$Max = 25,
    [string]$UserDir = (Join-Path $env:USERPROFILE 'Documents\Paradox Interactive\Hearts of Iron IV'),
    [string]$GameDir = 'C:\Program Files (x86)\Steam\steamapps\common\Hearts of Iron IV'
)

$ErrorActionPreference = 'Stop'

$logDir = Join-Path $UserDir 'logs'
$log    = Join-Path $logDir 'error.log'

if ($Clear) {
    New-Item -ItemType Directory -Force -Path $logDir | Out-Null
    [System.IO.File]::WriteAllText($log, '')
    Write-Host "cleared  $log"
}

if ($Launch) {
    $exe = Join-Path $GameDir 'hoi4.exe'
    if (-not (Test-Path -LiteralPath $exe)) { throw "hoi4.exe not found at $exe (pass -GameDir)" }
    Write-Host "launching $exe -debug"
    Start-Process -FilePath $exe -ArgumentList '-debug' | Out-Null
    return
}

if (-not (Test-Path -LiteralPath $log)) {
    Write-Host "no log at $log" -ForegroundColor Yellow
    Write-Host "run: tools\smoke.ps1 -Clear -Launch   then come back and run tools\smoke.ps1"
    exit 2
}

$lines = Get-Content -LiteralPath $log
$errors = @($lines | Where-Object { $_ -match '\[ERROR\]' })

Write-Host ""
Write-Host ("error.log: {0} lines, {1} [ERROR]" -f $lines.Count, $errors.Count)

if ($errors.Count -gt 0) {
    Write-Host ""
    $errors | Select-Object -First $Max | ForEach-Object { Write-Host $_ -ForegroundColor Red }
    if ($errors.Count -gt $Max) { Write-Host "... and $($errors.Count - $Max) more" -ForegroundColor Red }
    Write-Host ""
    Write-Host "FAIL" -ForegroundColor Red
    exit 1
}

Write-Host "PASS - no [ERROR] lines" -ForegroundColor Green
exit 0
