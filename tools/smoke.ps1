<#
.SYNOPSIS
    Smoke test: does the mod load without engine errors?

.DESCRIPTION
    HOI4's error.log has no severity prefix - a line looks like
      [22:29:03][no_game_date]: Could not load sound file '...'
    so matching a literal "[ERROR]" catches nothing. This script classifies lines by
    their message text instead, and lets known-unrelated noise be waived explicitly in
    tools\smoke-ignore.txt.

    Workflow:
      1. tools\smoke.ps1 -Clear -Launch     # clear log, start the game, verify it stays up
      2. (get to the main menu, or load 1936, then quit the game)
      3. tools\smoke.ps1                    # read the verdict

    Exit codes: 0 = no unwaived errors, 1 = errors found, 2 = cannot evaluate.

.PARAMETER Clear
    Truncate error.log and write a session marker.

.PARAMETER Launch
    Start hoi4.exe -debug and verify the process is still alive afterwards.

.PARAMETER Wait
    Seconds to wait before the liveness check. Default 5.

.PARAMETER Max
    How many error lines to print. Default 25.

.PARAMETER Ignore
    Waiver file. Defaults to tools\smoke-ignore.txt.
#>
[CmdletBinding()]
param(
    [switch]$Clear,
    [switch]$Launch,
    [int]$Wait = 5,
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
if (-not $GameDir) { $GameDir = '' }

$logDir = Join-Path $UserDir 'logs'
$log    = Join-Path $logDir 'error.log'
$marker = Join-Path $logDir '.smoke-session'

# Message text that indicates a real engine problem. Deliberately narrow: it must catch
# our own mistakes (bad descriptor, unknown trigger/effect, unreadable file) without
# flagging every benign diagnostic.
$severity = @(
    '\[(ERROR|error)\]',
    '\b(Error|ERROR):',
    'unknown (trigger|effect|command|modifier|token|definition)',
    'could not (find|load|parse|open)',
    'failed to (load|parse|open)',
    'invalid supported_version'
) -join '|'

if ($Clear) {
    New-Item -ItemType Directory -Force -Path $logDir | Out-Null
    [System.IO.File]::WriteAllText($log, '')
    Set-Content -LiteralPath $marker -Value (Get-Date).ToString('o')
    Write-Host "cleared  $log"
}

if ($Launch) {
    if (-not $GameDir) { throw 'HOI4 install not found - pass -GameDir' }
    $exe = Join-Path $GameDir 'hoi4.exe'
    if (-not (Test-Path -LiteralPath $exe)) { throw "hoi4.exe not found under $GameDir" }

    Write-Host "launching $exe -debug"
    $proc = Start-Process -FilePath $exe -ArgumentList '-debug' -PassThru
    Start-Sleep -Seconds $Wait
    $proc.Refresh()
    if ($proc.HasExited) {
        Write-Host "FAIL: the game exited within ${Wait}s (code $($proc.ExitCode)) - launch failed, log not trustworthy" -ForegroundColor Red
        exit 2
    }
    Write-Host "running (pid $($proc.Id)) after ${Wait}s"
    exit 0
}

if (-not (Test-Path -LiteralPath $log)) {
    Write-Host "no log at $log" -ForegroundColor Yellow
    Write-Host 'run: tools\smoke.ps1 -Clear -Launch   then come back and run tools\smoke.ps1'
    exit 2
}

# An empty log is never a pass: either the game never wrote it, or the launch died.
$logItem = Get-Item -LiteralPath $log
if ($logItem.Length -eq 0) {
    Write-Host 'FAIL: error.log is empty - the game has not written it (or a launch died)' -ForegroundColor Red
    Write-Host 'run: tools\smoke.ps1 -Clear -Launch'
    exit 2
}

# A cleared session must also have a newer file: otherwise a stale log from a previous
# run would look like a fresh pass.
if (Test-Path -LiteralPath $marker) {
    $markerItem = Get-Item -LiteralPath $marker
    if ($logItem.LastWriteTimeUtc -lt $markerItem.LastWriteTimeUtc) {
        Write-Host 'FAIL: error.log was not rewritten after the last -Clear' -ForegroundColor Red
        exit 2
    }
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
