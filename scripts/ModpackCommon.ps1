# Shared helpers for the Resident Evil 5 Remaster Project scripts.
# Dot-source from a script in .\scripts:  . "$PSScriptRoot\ModpackCommon.ps1"

Set-StrictMode -Version 2.0

function Get-ModpackRoot {
    [CmdletBinding()]
    param([string]$Start = $PSScriptRoot)
    (Resolve-Path -LiteralPath (Join-Path $Start '..')).Path
}

function Get-ModpackManifest {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Root)
    $path = Join-Path $Root 'manifest\modpack.json'
    if (-not (Test-Path -LiteralPath $path)) { throw "Manifest not found: $path" }
    Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
}

function Get-FileSha256 {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path)
    # .NET directly: Get-FileHash honours -WhatIf and returns nothing during a dry run.
    $sha = [System.Security.Cryptography.SHA256]::Create()
    $stream = [System.IO.File]::OpenRead($Path)
    try {
        $bytes = $sha.ComputeHash($stream)
        (($bytes | ForEach-Object { $_.ToString('X2') }) -join '')
    }
    finally {
        $stream.Dispose()
        $sha.Dispose()
    }
}

function Get-RelativePath {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Base,
        [Parameter(Mandatory)][string]$Full
    )
    $b = $Base.TrimEnd('\')
    $Full.Substring($b.Length).TrimStart('\')
}

function Assert-GamePath {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$GamePath,
        [Parameter(Mandatory)]$Manifest
    )
    if (-not (Test-Path -LiteralPath $GamePath)) { throw "Game path does not exist: $GamePath" }
    $exe = Join-Path $GamePath $Manifest.game.executable
    if (-not (Test-Path -LiteralPath $exe)) {
        throw "Not a Resident Evil 5 install (missing $($Manifest.game.executable)): $GamePath"
    }
}

function Select-ModpackLayers {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]$Manifest,
        [string]$Profile = 'full-stack',
        [string[]]$Layer
    )
    if ($Layer) {
        $ids = $Layer
    }
    else {
        $profiles = $Manifest.profiles
        if (-not $profiles.PSObject.Properties.Name -contains $Profile) {
            throw "Unknown profile '$Profile'. Known: $($profiles.PSObject.Properties.Name -join ', ')"
        }
        $ids = $profiles.$Profile
    }
    foreach ($id in $ids) {
        $match = $Manifest.layers | Where-Object { $_.id -eq $id }
        if (-not $match) { throw "Layer '$id' is not in manifest/modpack.json" }
        $match
    }
}

function Get-LayerTargetRoot {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$GamePath,
        [Parameter(Mandatory)]$Layer
    )
    if ($Layer.target -eq '.' -or [string]::IsNullOrWhiteSpace($Layer.target)) { $GamePath }
    else { Join-Path $GamePath $Layer.target }
}

function Get-LayerFiles {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Root,
        [Parameter(Mandatory)]$Layer
    )
    $layerDir = Join-Path $Root ('payload\' + $Layer.id)
    if (-not (Test-Path -LiteralPath $layerDir)) { throw "Layer folder missing: $layerDir" }
    $excludes = @()
    if ($Layer.PSObject.Properties.Name -contains 'exclude' -and $Layer.exclude) { $excludes = @($Layer.exclude) }

    Get-ChildItem -LiteralPath $layerDir -Recurse -File -Force | ForEach-Object {
        $rel = Get-RelativePath -Base $layerDir -Full $_.FullName
        $skip = $false
        foreach ($ex in $excludes) {
            if ($rel -like "$ex\*" -or $rel -eq $ex) { $skip = $true; break }
        }
        if (-not $skip) {
            [pscustomobject]@{
                Source  = $_.FullName
                Relative = $rel
                Size    = $_.Length
            }
        }
    }
}

function Get-BackupStamp { (Get-Date -Format 'yyyyMMdd-HHmmss') }

function Write-ModpackLog {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)][string]$Line
    )
    $dir = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    Add-Content -LiteralPath $Path -Value $Line -Encoding UTF8
}
