#requires -Version 5.1
<#
.SYNOPSIS
    Rebuilds manifest/files.sha256 from payload/.

.DESCRIPTION
    Writes sha256sum-compatible lines ("<hash> *<relative/path>"). Use after adding, removing or
    updating any payload file, then commit both the payload change and the new hash list.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param()

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\ModpackCommon.ps1"

$root = Get-ModpackRoot
$payload = Join-Path $root 'payload'
if (-not (Test-Path -LiteralPath $payload)) { throw "Missing payload folder: $payload" }

$lines = New-Object System.Collections.Generic.List[string]
$bytes = 0
foreach ($file in (Get-ChildItem -LiteralPath $payload -Recurse -File -Force | Sort-Object FullName)) {
    $rel = Get-RelativePath -Base $payload -Full $file.FullName
    $lines.Add(("{0} *{1}" -f (Get-FileSha256 -Path $file.FullName), ($rel -replace '\\', '/')))
    $bytes = $bytes + $file.Length
}

$out = Join-Path $root 'manifest\files.sha256'
if ($PSCmdlet.ShouldProcess($out, "Write $($lines.Count) entries")) {
    [System.IO.File]::WriteAllLines($out, $lines, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host ("Wrote {0} entries ({1:N0} bytes / {2:N2} MiB) to {3}" -f $lines.Count, $bytes, ($bytes / 1MB), $out)
    Write-Host 'Remember: keep manifest/modpack.json payload.files / payload.bytes in sync.'
}
