<#
.SYNOPSIS
    Sign the helper scripts with a local self-signed code-signing certificate.

.DESCRIPTION
    Only needed if the machine's execution policy is AllSigned (or RemoteSigned with
    scripts that carry mark-of-the-web). The .cmd wrappers already bypass the policy,
    so this is optional.

    What it changes on this machine:
      * creates a code-signing certificate in Cert:\CurrentUser\My (5 years)
      * exports it to dist\vlc-dev-tools.cer
      * imports the public part into Cert:\CurrentUser\TrustedPublisher
      * signs every tools\*.ps1 with it

    Undo:
      Get-ChildItem Cert:\CurrentUser\My -CodeSigningCert | Where-Object Subject -eq 'CN=Viva la Commune Dev Tools' | Remove-Item
      Get-ChildItem Cert:\CurrentUser\TrustedPublisher | Where-Object Subject -eq 'CN=Viva la Commune Dev Tools' | Remove-Item
      git checkout -- tools

    Run it through a wrapper or with -ExecutionPolicy Bypass:
      powershell -ExecutionPolicy Bypass -File tools\sign-scripts.ps1
#>
[CmdletBinding()]
param(
    [string]$Subject = 'CN=Viva la Commune Dev Tools',
    [int]$Years = 5,
    [switch]$Untrust
)

$ErrorActionPreference = 'Stop'

if ($Untrust) {
    Get-ChildItem Cert:\CurrentUser\My -CodeSigningCert -ErrorAction SilentlyContinue |
        Where-Object { $_.Subject -eq $Subject } | Remove-Item -Force
    Get-ChildItem Cert:\CurrentUser\TrustedPublisher -ErrorAction SilentlyContinue |
        Where-Object { $_.Subject -eq $Subject } | Remove-Item -Force
    Write-Host "removed certificate and trust entry for $Subject"
    return
}

$cert = Get-ChildItem Cert:\CurrentUser\My -CodeSigningCert -ErrorAction SilentlyContinue |
        Where-Object { $_.Subject -eq $Subject } |
        Sort-Object NotAfter -Descending |
        Select-Object -First 1

if (-not $cert) {
    $cert = New-SelfSignedCertificate `
        -Type CodeSigningCert `
        -Subject $Subject `
        -KeyUsage DigitalSignature `
        -CertStoreLocation 'Cert:\CurrentUser\My' `
        -NotAfter (Get-Date).AddYears($Years)
    Write-Host "created certificate $($cert.Thumbprint)"
}
else {
    Write-Host "reusing certificate $($cert.Thumbprint) (expires $($cert.NotAfter.ToString('yyyy-MM-dd')))"
}

# Trust the certificate for this user, otherwise a valid signature still shows as
# "UntrustedRoot" and AllSigned keeps refusing it.
$cerDir = Join-Path (Split-Path -Parent $PSScriptRoot) 'dist'
New-Item -ItemType Directory -Force -Path $cerDir | Out-Null
$cerPath = Join-Path $cerDir 'vlc-dev-tools.cer'
Export-Certificate -Cert $cert -FilePath $cerPath -Force | Out-Null

$alreadyTrusted = Get-ChildItem Cert:\CurrentUser\TrustedPublisher -ErrorAction SilentlyContinue |
                  Where-Object { $_.Thumbprint -eq $cert.Thumbprint }
if (-not $alreadyTrusted) {
    Import-Certificate -FilePath $cerPath -CertStoreLocation 'Cert:\CurrentUser\TrustedPublisher' | Out-Null
    Write-Host "trusted   $cerPath (CurrentUser\TrustedPublisher)"
}
else {
    Write-Host "already trusted"
}

# No timestamp server: keeps signing offline-safe. The signature is valid until the
# certificate expires, which is fine for local tooling.
foreach ($file in Get-ChildItem (Join-Path $PSScriptRoot '*.ps1')) {
    Set-AuthenticodeSignature -FilePath $file.FullName -Certificate $cert -HashAlgorithm SHA256 | Out-Null
    $sig = Get-AuthenticodeSignature -FilePath $file.FullName
    Write-Host ("{0,-18} {1}" -f $file.Name, $sig.Status)
}

Write-Host ""
Write-Host "Done. If a script still refuses to run, check: Get-ExecutionPolicy -List"
