<#
.SYNOPSIS
    Shared path helpers for tools\*.ps1. Dot-source it, do not run it.

.DESCRIPTION
    Windows keeps the Paradox user data in Documents. macOS does too, but uses a
    different separator once you are under PowerShell 7, so the check is on the
    folder existing rather than on the OS name.
#>

function Get-PdxUserDir {
    $documents = [Environment]::GetFolderPath('MyDocuments')
    if ($documents) {
        return (Join-Path $documents 'Paradox Interactive\Hearts of Iron IV')
    }
    return (Join-Path $HOME 'Documents\Paradox Interactive\Hearts of Iron IV')
}

function Find-PdxGameDir {
    param([string[]]$Candidates)

    if (-not $Candidates) {
        $Candidates = @(
            'C:\Program Files (x86)\Steam\steamapps\common\Hearts of Iron IV',
            'C:\Program Files\Steam\steamapps\common\Hearts of Iron IV',
            'D:\SteamLibrary\steamapps\common\Hearts of Iron IV',
            'E:\SteamLibrary\steamapps\common\Hearts of Iron IV',
            'F:\SteamLibrary\steamapps\common\Hearts of Iron IV'
        )
    }

    foreach ($candidate in $Candidates) {
        if ($candidate -and (Test-Path -LiteralPath (Join-Path $candidate 'hoi4.exe'))) {
            return $candidate
        }
    }
    return $null
}
