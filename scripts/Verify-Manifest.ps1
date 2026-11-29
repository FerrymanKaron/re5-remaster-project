#requires -Version 5.1
<#
.SYNOPSIS
    Verifies payload files against manifest/files.sha256.

.DESCRIPTION
    Hash mismatches always fail. Missing files are reported but tolerated by default, because
    this repository deliberately ships only the redistributable subset of the snapshot: the
    manifest records all 185 upstream files, so most of them are expected to be absent until you
    download them (see payload/README.md). Use -Strict to treat a missing file as a failure.

    Exit code 1 when anything is wrong.

.PARAMETER Strict
    Fail when a file listed in the manifest is not present locally.

.PARAMETER Quiet
    Suppress the per-file listing; still returns the exit code.
#>
[CmdletBinding()]
param(
    [switch]$Strict,
    [switch]$Quiet
)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\ModpackCommon.ps1"

$root = Get-ModpackRoot
$payload = Join-Path $root 'payload'
$manifestPath = Join-Path $root 'manifest\files.sha256'
if (-not (Test-Path -LiteralPath $manifestPath)) { throw "Missing $manifestPath - run Build-Manifest.ps1" }

$checked = 0
$bad = New-Object System.Collections.Generic.List[string]
$missing = New-Object System.Collections.Generic.List[string]

foreach ($line in (Get-Content -LiteralPath $manifestPath -Encoding UTF8)) {
    if ([string]::IsNullOrWhiteSpace($line) -or $line.StartsWith('#')) { continue }
    $hash, $rel = $line -split '\s+\*?', 2
    if (-not $rel) { continue }
    $path = Join-Path $payload ($rel -replace '/', '\')
    if (-not (Test-Path -LiteralPath $path)) { $missing.Add($rel); continue }
    $checked = $checked + 1
    if ((Get-FileSha256 -Path $path) -ne $hash) { $bad.Add($rel) }
}

if (-not $Quiet) {
    Write-Host ("Verified {0} file(s): {1} mismatched, {2} not present locally" -f $checked, $bad.Count, $missing.Count)
    if (-not $Strict -and $missing.Count -gt 0) {
        Write-Host 'Not present locally (expected: this repo ships the redistributable subset only).' -ForegroundColor DarkGray
    }
    foreach ($m in $missing) { Write-Host "MISSING $m" -ForegroundColor Yellow }
    foreach ($b in $bad) { Write-Host "MISMATCH $b" -ForegroundColor Red }
}

if ($bad.Count -gt 0) { exit 1 }
if ($Strict -and $missing.Count -gt 0) { exit 1 }
Write-Host 'Manifest OK.'
