#requires -Version 5.1
<#
.SYNOPSIS
    Restores a backup taken by Install-Modpack.ps1 -Backup or Backup-GameFiles.ps1.

.PARAMETER Stamp
    Backup folder name (backup\<Stamp>). Defaults to the newest one.

.PARAMETER Layer
    Restore only these layer folders. Defaults to every folder in the backup.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$GamePath,
    [string]$Stamp,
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

$backupBase = Join-Path $root 'backup'
if (-not (Test-Path -LiteralPath $backupBase)) { throw "No backup folder at $backupBase" }

if (-not $Stamp) {
    $newest = Get-ChildItem -LiteralPath $backupBase -Directory | Sort-Object Name -Descending | Select-Object -First 1
    if (-not $newest) { throw "No backups under $backupBase" }
    $Stamp = $newest.Name
}

$backupRoot = Join-Path $backupBase $Stamp
if (-not (Test-Path -LiteralPath $backupRoot)) { throw "Backup not found: $backupRoot" }

$layerDirs = Get-ChildItem -LiteralPath $backupRoot -Directory
if ($Layer) { $layerDirs = $layerDirs | Where-Object { $Layer -contains $_.Name } }

$restored = 0
foreach ($dir in $layerDirs) {
    $def = $manifest.layers | Where-Object { $_.id -eq $dir.Name } | Select-Object -First 1
    if (-not $def) {
        Write-Warning "No manifest entry for backup folder '$($dir.Name)' - skipping"
        continue
    }
    $targetRoot = Get-LayerTargetRoot -GamePath $GamePath -Layer $def
    foreach ($file in (Get-ChildItem -LiteralPath $dir.FullName -Recurse -File -Force)) {
        $rel = Get-RelativePath -Base $dir.FullName -Full $file.FullName
        $dest = Join-Path $targetRoot $rel
        if ($PSCmdlet.ShouldProcess($dest, 'Restore original')) {
            New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
            Copy-Item -LiteralPath $file.FullName -Destination $dest -Force
            $restored = $restored + 1
        }
    }
}

Write-Host ("Restored {0} file(s) from backup\{1} into {2}" -f $restored, $Stamp, $GamePath)
