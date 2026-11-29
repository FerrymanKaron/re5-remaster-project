#requires -Version 5.1
<#
.SYNOPSIS
    Read-only inventory of a Resident Evil 5 install, compared with this modpack.

.DESCRIPTION
    Reports Steam app/build, executable version and hash, data-root size, and how many files of
    each layer are present and hash-identical. Writes manifest/install-scan.json (git-ignored).
    Nothing inside the game folder is written, renamed or deleted.
#>
[CmdletBinding()]
param(
    [string]$GamePath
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

$exePath = Join-Path $GamePath $manifest.game.executable
$exe = Get-Item -LiteralPath $exePath
$exeHash = Get-FileSha256 -Path $exePath

$steamApps = Split-Path -Parent (Split-Path -Parent $GamePath)
$acfPath = Join-Path $steamApps 'appmanifest_21690.acf'
$buildId = $null
$sizeOnDisk = $null
if (Test-Path -LiteralPath $acfPath) {
    $acf = Get-Content -LiteralPath $acfPath -Raw
    $m = [regex]::Match($acf, '"buildid"\s+"(\d+)"'); if ($m.Success) { $buildId = $m.Groups[1].Value }
    $m = [regex]::Match($acf, '"SizeOnDisk"\s+"(\d+)"'); if ($m.Success) { $sizeOnDisk = [int64]$m.Groups[1].Value }
}

$dataRoot = Join-Path $GamePath $manifest.game.dataRoot
$dataFiles = 0
$dataBytes = 0
$overrides = @()
if (Test-Path -LiteralPath $dataRoot) {
    $all = Get-ChildItem -LiteralPath $dataRoot -Recurse -File -Force
    $dataFiles = $all.Count
    $dataBytes = ($all | Measure-Object Length -Sum).Sum
    $overrides = @($all | Where-Object { $_.LastWriteTime -gt $exe.LastWriteTime } |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 10 |
        ForEach-Object { [pscustomobject]@{ path = (Get-RelativePath -Base $GamePath -Full $_.FullName); bytes = $_.Length; modified = $_.LastWriteTime.ToString('s') } })
}

$layerReport = @()
foreach ($l in $manifest.layers) {
    if ($l.mode -eq 'manual') {
        $dir = Join-Path $root ('payload\' + $l.id)
        $count = @(Get-ChildItem -LiteralPath $dir -Recurse -File -Force -ErrorAction SilentlyContinue).Count
        $layerReport += [pscustomobject]@{ id = $l.id; mode = $l.mode; expected = $count; present = 0; identical = 0; state = 'manual' }
        continue
    }
    $targetRoot = Get-LayerTargetRoot -GamePath $GamePath -Layer $l
    $expected = 0; $present = 0; $identical = 0
    foreach ($f in (Get-LayerFiles -Root $root -Layer $l)) {
        $expected = $expected + 1
        $dest = Join-Path $targetRoot $f.Relative
        if (Test-Path -LiteralPath $dest) {
            $present = $present + 1
            if ((Get-FileSha256 -Path $dest) -eq (Get-FileSha256 -Path $f.Source)) { $identical = $identical + 1 }
        }
    }
    $state = if ($identical -eq $expected) { 'installed' } elseif ($present -eq 0) { 'absent' } else { 'partial' }
    $layerReport += [pscustomobject]@{ id = $l.id; mode = $l.mode; expected = $expected; present = $present; identical = $identical; state = $state }
}

Write-Host ''
Write-Host "Resident Evil 5 - install scan" -ForegroundColor Cyan
Write-Host ("  path          {0}" -f $GamePath)
Write-Host ("  appid/build   {0} / {1}" -f $manifest.game.steamAppId, ($(if ($buildId) { $buildId } else { 'unknown' })))
Write-Host ("  exe           {0} {1}" -f $manifest.game.executable, $exe.VersionInfo.ProductVersion)
Write-Host ("  exe sha256    {0}" -f $exeHash)
if ($exeHash -eq $manifest.game.executableSha256) { Write-Host '  exe match     captured build' -ForegroundColor Green }
else { Write-Host '  exe match     DIFFERS from captured build (patched or updated)' -ForegroundColor Yellow }
Write-Host ("  data root     {0} - {1:N0} files, {2:N2} MiB" -f $manifest.game.dataRoot, $dataFiles, ($dataBytes / 1MB))
Write-Host ''

$layerReport | Format-Table id, mode, expected, present, identical, state -AutoSize | Out-String -Width 120 | Write-Host

if ($overrides.Count -gt 0) {
    Write-Host 'Loose files in the data root newer than the executable (live overrides):'
    $overrides | Format-Table -AutoSize | Out-String -Width 140 | Write-Host
}

$result = [pscustomobject]@{
    scannedAt = (Get-Date).ToString('s')
    gamePath = $GamePath
    steamAppId = $manifest.game.steamAppId
    buildId = $buildId
    sizeOnDisk = $sizeOnDisk
    executable = [pscustomobject]@{ name = $manifest.game.executable; version = $exe.VersionInfo.ProductVersion; bytes = $exe.Length; sha256 = $exeHash; matchesCaptured = ($exeHash -eq $manifest.game.executableSha256) }
    dataRoot = [pscustomobject]@{ name = $manifest.game.dataRoot; files = $dataFiles; bytes = $dataBytes }
    layers = $layerReport
    newerThanExecutable = $overrides
}

$jsonPath = Join-Path $root 'manifest\install-scan.json'
$result | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $jsonPath -Encoding UTF8
Write-Host "Wrote $jsonPath (git-ignored)"
