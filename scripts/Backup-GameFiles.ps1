#requires -Version 5.1
<#
.SYNOPSIS
    Backs up the game files a profile (or layer set) would overwrite. Read-only on the game.

.DESCRIPTION
    Walks the payload, resolves each destination inside the game folder, and copies any existing
    destination that differs from the payload to backup\<timestamp>\<layer>\<relative path>.
    Writes a log and a SHA-256 list of what it captured. Never writes inside the game folder.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$GamePath,
    [string]$Profile = 'full-stack',
    [string[]]$Layer
)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\ModpackCommon.ps1"

$root = Get-ModpackRoot
$manifest = Get-ModpackManifest -Root $root

if (-not $GamePath) {
    $GamePath = $manifest.game.defaultInstallPath
    if (Test-Path -LiteralPath $GamePath) { $GamePath = (Resolve-Path -LiteralPath $GamePath).Path }
}
Assert-GamePath -GamePath $GamePath -Manifest $manifest

$layers = @(Select-ModpackLayers -Manifest $manifest -Profile $Profile -Layer $Layer)
$stamp = Get-BackupStamp
$backupRoot = Join-Path $root "backup\$stamp"
$logPath = Join-Path $backupRoot 'backup-log.txt'
$hashPath = Join-Path $backupRoot 'backup.sha256'

Write-ModpackLog -Path $logPath -Line "# Backup $stamp profile=$Profile game=$GamePath"
$hashes = New-Object System.Collections.Generic.List[string]
$captured = 0

foreach ($l in $layers) {
    if ($l.mode -eq 'manual') { continue }
    $targetRoot = Get-LayerTargetRoot -GamePath $GamePath -Layer $l

    foreach ($f in (Get-LayerFiles -Root $root -Layer $l)) {
        $dest = Join-Path $targetRoot $f.Relative
        if (-not (Test-Path -LiteralPath $dest)) { continue }
        if ((Get-FileSha256 -Path $dest) -eq (Get-FileSha256 -Path $f.Source)) {
            Write-ModpackLog -Path $logPath -Line "SAME $($l.id)\$($f.Relative)"
            continue
        }

        $backupFile = Join-Path (Join-Path $backupRoot $l.id) $f.Relative
        if ($PSCmdlet.ShouldProcess($dest, 'Copy to backup')) {
            New-Item -ItemType Directory -Force -Path (Split-Path -Parent $backupFile) | Out-Null
            Copy-Item -LiteralPath $dest -Destination $backupFile -Force
            $rel = Get-RelativePath -Base $backupRoot -Full $backupFile
            $hashes.Add(("{0} *{1}" -f (Get-FileSha256 -Path $backupFile), ($rel -replace '\\', '/')))
            $captured = $captured + 1
            Write-ModpackLog -Path $logPath -Line "BACKUP $($l.id)\$($f.Relative)"
        }
    }
}

if ($captured -gt 0) {
    [System.IO.File]::WriteAllLines($hashPath, $hashes, (New-Object System.Text.UTF8Encoding($false)))
    Write-ModpackLog -Path $logPath -Line "# captured=$captured"
    Write-Host "Backed up $captured differing file(s) to $backupRoot"
    Write-Host "Log: $logPath"
}
else {
    Write-Host 'Nothing to back up: no destination file differs from the payload.'
    if (Test-Path -LiteralPath $backupRoot) { Remove-Item -LiteralPath $backupRoot -Recurse -Force }
}
