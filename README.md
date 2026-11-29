# Resident Evil 5 Remaster Project

A versioned, reproducible modpack snapshot of the working **Resident Evil 5** Steam install
(Steam AppID `21690`, build `11465250`) — loader layer, DXVK, ReShade, RE5Fix, Enhanced
Movement and the DLSS5 Feeder chain, documented layer by layer.

The pack **does not ship game data**. Capcom executables (`re5dx9.exe`, `Launcher.exe`),
`re5dx9.exe.cat`, and the `nativePC_MT` asset tree (~8.8 GB) stay in the Steam install and are
referenced here by version and hash only.

This repository ships **the scripts, docs, manifest, configs, and only those binaries whose
upstream licence permits redistribution** (~30 MB). Everything else is downloaded from its
author and checked against the hashes recorded here — see [What is bundled](#what-is-bundled).

- Captured: 2026-11-28
- Source install: `C:\Program Files (x86)\Steam\steamapps\common\Resident Evil 5`
- Upstream snapshot: **185 files, 1,068,747,566 bytes** (1,019.2 MiB), every file verified
  identical to source. This repository carries the redistributable subset of it.
- Target executable: `re5dx9.exe` `1.0.0.129` — `F6537B57A64696CC0E0BD70BEB4792E970EEA117A0155ED2D21B72A1F88FEAB3`

## Stack

| Layer | Component | Version | Installed | Bundled |
|---|---|---|---|---|
| `01-asi-loader` | Ultimate ASI Loader (`dinput8.dll`) | PE `1.0.0.0`, 2,160,128 B | yes | yes (MIT) |
| `02-dxvk` | DXVK (D3D8/9/10/11 → Vulkan) | v3.1, x86 gcc 16.2.0 | yes | yes (zlib) |
| `03-reshade` | ReShade + vort shaders + DLSS5_Feed.fx | 6.8.0.2156, 32-bit, **global Vulkan layer** | yes | configs + stock shaders only |
| `04-re5fix` | RE5Fix (FOV / FPS cap / shadows / colour filter / ultrawide) | unknown build, 32,768 B | yes | settings only |
| `05-enhanced-movement` | ENHANCED MOVEMENT by NUTELCIO | v5.0-final, runtime `0.3.37.6.136` | yes | metadata only |
| `06-dlss5-feeder` | DLSS 5 Feeder + Streamline/NGX host | 1.16.0-beta.2 | yes | config + 64-bit DXVK only |
| `07-xinput` | Microsoft XInput 1.3 | 9.18.944.0000 | yes | yes (DirectX terms) |
| `08-trainers` | RE5Trainer + RE5GEUltimateTrainer | 1.4 / unknown | optional | no |
| `09-optional-nexus-mods` | 10 Nexus archives + partial extracts | see `docs/03-ATTRIBUTION.md` | **not installed** | no |
| `10-audio-overrides` | `s_bgm014/020/025.sngw` | source unknown | yes | no |

Full detail: `docs/00-SCAN.md` (verified inventory), `docs/02-LOAD-ORDER.md` (how the chain
actually hooks the game), `docs/03-ATTRIBUTION.md` (authors, IDs, licenses).

## What is bundled

The rule is simple and applied per file, not per layer: **if the author's licence does not allow
redistribution, the file is not in this repository.** `payload/README.md` lists what is absent and
where each piece comes from; `docs/03-ATTRIBUTION.md` carries the per-component verdict.

Bundled: Ultimate ASI Loader (MIT), DXVK 32- and 64-bit (zlib), XInput 1.3 (DirectX
redistributable), ReShade's own stock shaders, and every `.ini`/`.cfg` configuration authored for
this pack.

Not bundled, for three distinct reasons:

- **Permission required** — DLSS 5 Feeder binaries, ENHANCED MOVEMENT, RE5Fix, vort shaders,
  `DLSS5_Feed.fx`. Download from the sources in `docs/03-ATTRIBUTION.md`.
- **Licence forbids it** — RE5Trainer (its readme grants no right to reproduce or redistribute)
  and the ten Nexus archives (Nexus terms prohibit re-uploading elsewhere). Both are opt-in layers
  that the install order never requires.
- **Proprietary or unverifiable** — NVIDIA Streamline/NGX DLLs, and the three BGM `.sngw`
  overrides whose source could not be established.

`manifest/files.sha256` still lists all 185 upstream files, so a downloaded file can be proven
correct before it is installed: `sha256sum -c --ignore-missing manifest/files.sha256`.

## Install order

The order matters. It is the order this install was verified in.

1. Vanilla Steam install of build `11465250`, DirectX 9 path (`re5dx9.exe`).
2. LAA-patch `re5dx9.exe`; replace `Launcher.exe` with a copy of it (this install does exactly
   that — the two files are byte-identical). See `docs/01-INSTALL.md` before doing this manually.
3. `01-asi-loader` → `02-dxvk` → `03-reshade` → `04-re5fix` → `05-enhanced-movement` →
   `06-dlss5-feeder` → `07-xinput`.
4. ReShade is a **global** Vulkan-layer install (`C:\ProgramData\ReShade\ReShade32.dll`), not a
   file in the game folder. Install it separately; this repo only carries its config and shaders.
5. `08-trainers` and `09-optional-nexus-mods` are opt-in and are **not part of this repository**.
   Fetch them yourself if you want them; neither is required by the chain above.

## Repository layout

```
.
├─ manifest/
│  ├─ modpack.json      machine-readable layer list, targets, profiles
│  └─ files.sha256      SHA-256 of every payload file (sha256sum format)
├─ payload/             install-ordered layers; layout mirrors the game root
│  ├─ 01-asi-loader/ … 07-xinput/   redistributable layers only
│  └─ README.md         what is absent, and where to get it
├─ scripts/
│  ├─ ModpackCommon.ps1  shared helpers
│  ├─ Scan-Install.ps1   read-only inventory of a game install
│  ├─ Backup-GameFiles.ps1
│  ├─ Install-Modpack.ps1
│  ├─ Verify-Manifest.ps1
│  └─ Build-Manifest.ps1
├─ docs/
└─ backup/              local pre-change backups (git-ignored)
```

Every layer mirrors the path it installs to, so a layer with `"target": "."` copies its contents
into the game root. `03-reshade/external/` is never copied — it documents files that live outside
the game folder.

## Usage

```powershell
# read-only inventory (safe on a live install)
.\scripts\Scan-Install.ps1

# verify the pack is intact
.\scripts\Verify-Manifest.ps1

# back up the files this pack would overwrite
.\scripts\Backup-GameFiles.ps1 -Profile full-stack

# preview, then install
.\scripts\Install-Modpack.ps1 -Profile full-stack -WhatIf
.\scripts\Install-Modpack.ps1 -Profile full-stack -Backup
```

`Install-Modpack.ps1` never overwrites blindly: it backs up differing originals to
`backup/<timestamp>/` first and logs every action. `-Layer 02-dxvk` installs a single layer.

Profiles: `full-stack` (everything currently installed, minus trainers and stage mods),
`graphics-only`, `gameplay-core`, `trainers`.

## Verification status

- All 185 files of the upstream snapshot were hashed and compared against the live install:
  **0 mismatches**. That record lives in `manifest/files.sha256`.
- The files this repository actually carries verify with
  `sha256sum -c --ignore-missing manifest/files.sha256`, or `.\scripts\Verify-Manifest.ps1`.
- No game file was written, renamed, or deleted while building this pack.

## Licensing and redistribution

- `LICENSE` (MIT) covers only the scripts, documentation and configuration written for this repo.
- Every binary under `payload/` remains under its author's license; `docs/03-ATTRIBUTION.md` marks
  each component as redistributable or not, and `payload/README.md` explains the omissions.
- Nothing here is redistributed against its author's wishes: no trainers, no Nexus archives, no
  NVIDIA DLLs, no unverifiable BGM overrides.
- Resident Evil 5 and its assets are © Capcom. No game data is stored in this repo.
- `payload/06-dlss5-feeder/host64/nvngx_dlssnr.dll` (158 MB) exceeds GitHub's 100 MB file limit and
  is git-ignored; it belongs to the NVIDIA runtime, not to this project. See
  `docs/04-KNOWN-ISSUES.md`.
