#requires -Version 5.1
<#
.SYNOPSIS
    Installs one profile (or explicit layers) of the Resident Evil 5 Remaster Project.

.DESCRIPTION
    Copies payload layers over a Resident Evil 5 install in manifest order. Every destination
    file that already exists and differs is backed up to backup\<timestamp>\<layer>\ before it
    is replaced. Nothing is deleted.

.PARAMETER Profile
    Profile name from manifest/modpack.json. Default: full-stack.

.PARAMETER Layer
    One or more layer ids, e.g. -Layer 02-dxvk. Overrides -Profile.

.PARAMETER NoBackup
    Skip backups. Refuses to overwrite differing files unless -Force is also given.

.NOTES
    Run with -WhatIf first.
#>
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
param(
    [string]$GamePath,
    [string]$Profile = 'full-stack',
    [string[]]$Layer,
    [switch]$NoBackup,
    [switch]$Force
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
$logPath = Join-Path $backupRoot 'install-log.txt'

Write-ModpackLog -Path $logPath -Line "# Resident Evil 5 Remaster Project install"
Write-ModpackLog -Path $logPath -Line "# stamped=$stamp profile=$Profile game=$GamePath whatif=$($WhatIfPreference)"

$stats = [ordered]@{ copied = 0; same = 0; backedUp = 0; skipped = 0 }

foreach ($l in $layers) {
    if ($l.mode -eq 'manual') {
        Write-Host ("SKIP  {0,-24} manual install only - see docs/03-ATTRIBUTION.md" -f $l.id) -ForegroundColor Yellow
        Write-ModpackLog -Path $logPath -Line "MANUAL $($l.id)"
        $stats.skipped = $stats.skipped + 1
        continue
    }

    if (-not (Test-Path -LiteralPath (Join-Path $root ('payload\' + $l.id)))) {
        Write-Host ("ABSENT {0,-24} not bundled - see payload/README.md" -f $l.id) -ForegroundColor Yellow
        Write-ModpackLog -Path $logPath -Line "ABSENT $($l.id)"
        $stats.skipped = $stats.skipped + 1
        continue
    }

    $targetRoot = Get-LayerTargetRoot -GamePath $GamePath -Layer $l
    $files = @(Get-LayerFiles -Root $root -Layer $l)
    Write-Host ("LAYER {0,-24} {1} file(s) -> {2}" -f $l.id, $files.Count, $targetRoot)
    Write-ModpackLog -Path $logPath -Line "LAYER $($l.id) files=$($files.Count) target=$targetRoot"

    foreach ($f in $files) {
        $dest = Join-Path $targetRoot $f.Relative
        $destDir = Split-Path -Parent $dest

        if (Test-Path -LiteralPath $dest) {
            if ((Get-FileSha256 -Path $dest) -eq (Get-FileSha256 -Path $f.Source)) {
                $stats.same = $stats.same + 1
                Write-ModpackLog -Path $logPath -Line "SAME $($l.id)\$($f.Relative)"
                continue
            }

            if ($NoBackup) {
                if (-not $Force) {
                    throw "Refusing to overwrite a differing file without a backup: $dest  (use -Force, or drop -NoBackup)"
                }
            }
            else {
                $backupFile = Join-Path (Join-Path $backupRoot $l.id) $f.Relative
                if ($PSCmdlet.ShouldProcess($dest, 'Back up original')) {
                    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $backupFile) | Out-Null
                    Copy-Item -LiteralPath $dest -Destination $backupFile -Force
                    $stats.backedUp = $stats.backedUp + 1
                    Write-ModpackLog -Path $logPath -Line "BACKUP $($l.id)\$($f.Relative)"
                }
            }
        }

        if ($PSCmdlet.ShouldProcess($dest, "Copy $($l.id)\$($f.Relative)")) {
            if (-not (Test-Path -LiteralPath $destDir)) {
                New-Item -ItemType Directory -Force -Path $destDir | Out-Null
            }
            Copy-Item -LiteralPath $f.Source -Destination $dest -Force
            $stats.copied = $stats.copied + 1
            Write-ModpackLog -Path $logPath -Line "COPY $($l.id)\$($f.Relative)"
        }
    }
}

Write-ModpackLog -Path $logPath -Line ("# done copied={0} same={1} backedUp={2} skippedLayers={3}" -f $stats.copied, $stats.same, $stats.backedUp, $stats.skipped)

Write-Host ''
Write-Host ("Copied {0}, already identical {1}, originals backed up {2}, manual layers skipped {3}" -f $stats.copied, $stats.same, $stats.backedUp, $stats.skipped)
if ($stats.backedUp -gt 0) { Write-Host "Backup + log: $backupRoot" }
Write-Host 'Next: .\scripts\Scan-Install.ps1 and launch the game once, then check RE5EnhancedMovement.log.'

$exePath = Join-Path $GamePath 're5dx9.exe'
$launcher = Join-Path $GamePath 'Launcher.exe'
if ((Test-Path -LiteralPath $exePath) -and (Test-Path -LiteralPath $launcher)) {
    if ((Get-FileSha256 -Path $launcher) -ne (Get-FileSha256 -Path $exePath)) {
        Write-Warning 'Launcher.exe is not a copy of re5dx9.exe. The capture expects the LAA-patched exe in both places; see docs/01-INSTALL.md.'
    }
}