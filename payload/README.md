# payload/ — the redistributable subset, and why it is a subset

This folder holds the layers of the pack, but only the files whose authors allow them to be
redistributed. Everything else is fetched by you, from its author, and checked against
`manifest/files.sha256` before it goes anywhere near the game.

## What is here

| Layer | Files | Licence |
|---|---|---|
| `01-asi-loader` | `dinput8.dll`, `global.ini` | Ultimate ASI Loader — MIT (ThirteenAG) |
| `02-dxvk` | 32-bit D3D8/9/10/11 + DXGI DLLs | DXVK — zlib (Philip Rebohle / doitsujin and contributors) |
| `03-reshade` | `ReShade*.ini`, `ReshadePreset.ini`, stock ReShade shaders | ReShade — crosire, upstream licence |
| `04-re5fix` | `RE5Fix.ini` | settings for this install, not the binary |
| `05-enhanced-movement` | `modinfo.ini`, install docs | NUTELCIO, documentation with attribution |
| `06-dlss5-feeder` | `dlss5-feed.cfg`, `host64/ReShade.ini`, `host64/dxgi.dll` | config; the DLL is DXVK (zlib) |
| `07-xinput` | `xinput1_3.dll` | Microsoft XInput 1.3 — DirectX redistributable terms |

If a file is here, its `Redistribution` column in `docs/03-ATTRIBUTION.md` says yes.

## What is deliberately absent

**Permission required — ask the author, or download from their page:**

- DLSS 5 Feeder: `dlss5-feed.addon32`, `host64/dlss5-feed-host64.exe`, the deep-fried-chicken
  addon, `DLSS5_Feed.fx`
- ENHANCED MOVEMENT: `RE5EnhancedMovement.asi`, `plugins/RE5EnhancedMovement.dll`
- RE5Fix: `RE5Fix.asi` (author unverified)
- The vort shader pack and its textures

**Licence forbids redistribution:**

- `08-trainers` — RE5Trainer's readme grants no right to reproduce or redistribute it, and the
  second trainer has no identifiable author. Trainers are opt-in and not needed by the chain.
- `09-optional-nexus-mods` — ten archives downloaded from Nexus Mods. Nexus terms prohibit
  re-uploading a mod's files to any other site. Get them from the mod pages listed in
  `docs/03-ATTRIBUTION.md`; each entry there carries the mod ID.

**Proprietary or unverifiable:**

- `nvngx_dlss.dll`, `nvngx_dlssnr.dll` and the `sl.*.dll` Streamline set — NVIDIA proprietary
  redistributables. They ship with the DLSS 5 Feeder host and with current drivers; do not pin
  them here.
- `10-audio-overrides` — three `.sngw` files whose source could not be established. No source,
  no licence, no redistribution.

## Putting a file back locally

1. Download it from the source named in `docs/03-ATTRIBUTION.md`.
2. Check it against the recorded hash:
   `sha256sum -c --ignore-missing manifest/files.sha256`
   or `.\scripts\Verify-Manifest.ps1`.
3. Drop it into the layer folder at the path the manifest gives it. `Install-Modpack.ps1` reads
   `payload/` by layer, so a restored file is picked up with no other change.

Nothing in this folder is a game asset. `nativePC_MT`, `re5dx9.exe` and `Launcher.exe` are
© Capcom and stay in the Steam install.
