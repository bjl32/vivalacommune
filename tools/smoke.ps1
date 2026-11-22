<#
.SYNOPSIS
    Smoke test: does the mod load without engine errors?

.DESCRIPTION
    HOI4's error.log has no severity prefix - a line looks like
      [22:29:03][no_game_date]: Could not load sound file '...'
    so a literal "[ERROR]" matches nothing. This script classifies lines by message text,
    and lets known-unrelated noise be waived one narrow pattern at a time in
    tools\smoke-ignore.txt.

    A verdict also needs evidence that the run finished: -Launch waits for the game to
    exit and records its exit code, and the check refuses to grade a session that is
    missing or did not exit 0.

    Workflow:
      1. tools\smoke.ps1 -Clear -Launch     # blocks until you quit the game
      2. tools\smoke.ps1                    # verdict

    Exit codes: 0 = no unwaived errors, 1 = errors found, 2 = cannot evaluate.

.PARAMETER Clear
    Truncate error.log and forget any recorded session.

.PARAMETER Launch
    Start hoi4.exe -debug and wait for it to exit.

.PARAMETER Manual
    Record a manual session instead of launching (flatpak / custom launchers).

.PARAMETER Max
    How many error lines to print. Default 25.

.PARAMETER Ignore
    Waiver file. Defaults to tools\smoke-ignore.txt.
#>
[CmdletBinding()]
param(
    [switch]$Clear,
    [switch]$Launch,
    [switch]$Manual,
    [int]$Max = 25,
    [string]$UserDir,
    [string]$GameDir,
    [string]$Ignore
)

$ErrorActionPreference = 'Stop'

if (-not $PSScriptRoot) { $PSScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path }
. (Join-Path $PSScriptRoot '_lib.ps1')

if (-not $Ignore)  { $Ignore  = Join-Path $PSScriptRoot 'smoke-ignore.txt' }
if (-not $GameDir) { $GameDir = Find-PdxGameDir }
if (-not $UserDir) { $UserDir = Get-PdxUserDir }

$logDir  = Join-Path $UserDir 'logs'
$log     = Join-Path $logDir 'error.log'
$session = Join-Path $logDir '.smoke-session'
$startMarker = Join-Path $logDir '.smoke-start'

function Start-SmokeSession {
    New-Item -ItemType Directory -Force -Path $logDir | Out-Null
    $started = (Get-Date).ToUniversalTime().ToString('o')
    Set-Content -LiteralPath $session -Value "started=$started"
    Set-Content -LiteralPath $startMarker -Value $started
}

# Message text that indicates a real engine problem. Deliberately narrow, but it has to
# cover the diagnostics this build actually emits: bad descriptors, unknown
# trigger/effect, invalid scope, duplicate ids, unreadable files.
$severity = @(
    '\[(ERROR|error)\]',
    '\b(Error|ERROR):',
    'unknown (trigger|effect|command|modifier|token|definition)',
    'could not (find|load|parse|open)',
    'failed to (load|parse|open|create id)',
    'invalid (supported_version|scope)',
    'duplicate (id|identifier|definition|token|key|name)'
) -join '|'

if ($Clear) {
    New-Item -ItemType Directory -Force -Path $logDir | Out-Null
    [System.IO.File]::WriteAllText($log, '')
    Remove-Item -LiteralPath $session, $startMarker -Force -ErrorAction SilentlyContinue
    Write-Host "cleared  $log"
}

if ($Manual) {
    Start-SmokeSession
    Add-Content -LiteralPath $session -Value 'manual=1'
    Write-Host "recorded a manual session in $session"
    Write-Host ''
    Write-Host 'Start HOI4 through Steam (do not run the binary directly), load the mod,'
    Write-Host 'quit through the main menu, then run:'
    Write-Host ''
    Write-Host '  tools\smoke.ps1'
    exit 0
}

if ($Launch) {
    if (-not $GameDir) { throw 'HOI4 install not found - pass -GameDir' }
    $exe = Join-Path $GameDir 'hoi4.exe'
    if (-not (Test-Path -LiteralPath $exe)) { throw "hoi4.exe not found under $GameDir" }

    Start-SmokeSession
    Write-Host "launching $exe -debug"
    Write-Host 'the check waits for the game to exit; quit through the main menu when done'
    $proc = Start-Process -FilePath $exe -ArgumentList '-debug' -PassThru -Wait
    $code = $proc.ExitCode
    Add-Content -LiteralPath $session -Value @(
        "exit_code=$code",
        "finished=$((Get-Date).ToUniversalTime().ToString('o'))"
    )

    if ($code -ne 0) {
        Write-Host "error: the game exited with code $code - this run cannot be graded" -ForegroundColor Red
        exit 2
    }
    Write-Host 'session finished with exit code 0'
    exit 0
}

if (-not (Test-Path -LiteralPath $session)) {
    Write-Host "no recorded session at $session" -ForegroundColor Yellow
    Write-Host 'run: tools\smoke.ps1 -Clear -Launch'
    exit 2
}

$sessionLines = @(Get-Content -LiteralPath $session)
if ($sessionLines -contains 'manual=1') {
    $sessionKind = 'manual (exit code unavailable)'
}
elseif ($sessionLines -contains 'exit_code=0') {
    $sessionKind = 'launched, exited 0'
}
else {
    Write-Host ('error: the recorded session did not finish cleanly: {0}' -f ($sessionLines -join ' ')) -ForegroundColor Red
    exit 2
}

if (-not (Test-Path -LiteralPath $log)) {
    Write-Host "no log at $log" -ForegroundColor Yellow
    exit 2
}

$logItem = Get-Item -LiteralPath $log
if (-not (Test-Path -LiteralPath $startMarker -PathType Leaf) -or
    $logItem.LastWriteTimeUtc -le (Get-Item -LiteralPath $startMarker).LastWriteTimeUtc) {
    Write-Host 'error: error.log was not updated during the recorded session' -ForegroundColor Red
    exit 2
}

if ($logItem.Length -eq 0) {
    Write-Host 'error: error.log is empty - the game has not written it' -ForegroundColor Red
    exit 2
}

$lines = @(Get-Content -LiteralPath $log)

$waivers = @()
if (Test-Path -LiteralPath $Ignore) {
    $waivers = @(Get-Content -LiteralPath $Ignore |
        Where-Object { $_ -and $_ -notmatch '^\s*(#|$)' } |
        ForEach-Object { $_.Trim() })
}

$matched = @($lines | Where-Object { $_ -match $severity })
$waived  = 0
$fails   = @()
foreach ($line in $matched) {
    $hit = $false
    foreach ($pattern in $waivers) {
        if ($line -match $pattern) { $hit = $true; break }
    }
    if ($hit) { $waived++ } else { $fails += $line }
}

Write-Host ''
Write-Host ("session: {0}" -f $sessionKind)
Write-Host ("error.log: {0} lines, {1} matching engine-error patterns, {2} waived" -f $lines.Count, $matched.Count, $waived)

if ($fails.Count -gt 0) {
    Write-Host ''
    $fails | Select-Object -First $Max | ForEach-Object { Write-Host $_ -ForegroundColor Red }
    if ($fails.Count -gt $Max) { Write-Host "... and $($fails.Count - $Max) more" -ForegroundColor Red }
    Write-Host ''
    Write-Host 'FAIL' -ForegroundColor Red
    exit 1
}

Write-Host 'PASS - no unwaived engine errors' -ForegroundColor Green
exit 0
