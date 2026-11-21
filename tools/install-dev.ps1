<#
.SYNOPSIS
    Register this working copy as a HOI4 mod (dev install / uninstall).

.DESCRIPTION
    Writes "%USERPROFILE%\Documents\Paradox Interactive\Hearts of Iron IV\mod\vivalacommune.mod"
    pointing at this repository, so the launcher picks up the mod without copying
    files around. Re-run it any time the repo moves.

.PARAMETER Remove
    Delete the .mod file instead of writing it.

.PARAMETER UserDir
    HOI4 user data folder. Defaults to the standard Documents path.

.PARAMETER RepoPath
    Repository root to point at. Defaults to the parent of this script.
#>
[CmdletBinding()]
param(
    [switch]$Remove,
    [string]$UserDir,
    [string]$RepoPath
)

$ErrorActionPreference = 'Stop'

# Evaluated in the body, not in the param block: $PSScriptRoot is empty while
# param defaults are evaluated when the script runs under -File.
if (-not $PSScriptRoot) { $PSScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path }
if (-not $RepoPath) { $RepoPath = Split-Path -Parent $PSScriptRoot }
if (-not $UserDir)  { $UserDir  = Join-Path $env:USERPROFILE 'Documents\Paradox Interactive\Hearts of Iron IV' }

$modDir  = Join-Path $UserDir 'mod'
$modFile = Join-Path $modDir 'vivalacommune.mod'

if ($Remove) {
    if (Test-Path -LiteralPath $modFile) {
        Remove-Item -LiteralPath $modFile -Force
        Write-Host "removed $modFile"
    } else {
        Write-Host "nothing to remove ($modFile does not exist)"
    }
    return
}

if (-not (Test-Path -LiteralPath (Join-Path $RepoPath 'descriptor.mod'))) {
    throw "RepoPath '$RepoPath' has no descriptor.mod - point -RepoPath at the repository root."
}

New-Item -ItemType Directory -Force -Path $modDir | Out-Null

# The launcher expects forward slashes in `path`.
$path = $RepoPath -replace '\\', '/'

$content = @"
name="Viva la Commune (dev)"
path="$path"
supported_version="1.20.*"
"@

# No BOM: Paradox .mod files are plain UTF-8.
[System.IO.File]::WriteAllText($modFile, $content, (New-Object System.Text.UTF8Encoding($false)))

Write-Host "wrote    $modFile"
Write-Host "path     $path"
Write-Host ""
Write-Host "Next: start HOI4 -> launcher -> Mods -> enable 'Viva la Commune (dev)' -> Play."
Write-Host "Then run: tools\smoke.ps1"
