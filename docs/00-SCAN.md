# 00 — Verified scan of the source install

Captured 2026-11-28. Read-only: nothing in the game folder was created, modified, renamed or
deleted while producing this snapshot.

## Game

| Field | Value |
|---|---|
| Title | Resident Evil 5 (Steam) |
| AppID | `21690` |
| Build | `11465250` |
| Install | `C:\Program Files (x86)\Steam\steamapps\common\Resident Evil 5` |
| Data root | `nativePC_MT` (there is no `nativePC` folder) |
| Executable | `re5dx9.exe` `1.0.0.129`, 8,195,416 B |
| Executable SHA-256 | `F6537B57A64696CC0E0BD70BEB4792E970EEA117A0155ED2D21B72A1F88FEAB3` |
| `Launcher.exe` | **byte-identical to `re5dx9.exe`** (same SHA-256, same size) |
| Steam `SizeOnDisk` | 9,065,005,629 B (appmanifest) |
| Measured folder size | 13,900 files, 10,326,896,147 B (9,848.50 MiB) — includes mods and staging |

Installed depots per `appmanifest_21690.acf`: `21692` (9,039,902,756 B), `21693`
(112,321,519 B), `21691`, `352000`. The folder is ~780 MiB larger than the depot total because
of the mod payload and the `ms\` staging folder.

## Top-level contents

| Entry | Size | Read at build time |
|---|---|---|
| `nativePC_MT\` | 8,763.42 MiB — 13,689 files | game data + loose overrides |
| `ms\` | 681.55 MiB — 105 files | **mod staging** (Nexus archives + partial extracts) |
| `host64\` | 228.91 MiB — 20 files | DLSS5 Feeder host, Streamline/NGX, 64-bit DXVK `dxgi.dll`, `deep-fried-chicken.addon64` |
| `reshade-shaders\` | 4.26 MiB — 30 files | `vort_Motion.fx`, `vort_Static.fx`, `DLSS5_Feed.fx` + includes/textures |
| `plugins\` | 0.92 MiB — 2 files | `RE5EnhancedMovement.dll` + its log |
| `licenses\` | 0.02 MiB — 12 files | Steam/DirectX licenses — not part of the modpack |

Root-level mod files: `dinput8.dll` (2,160,128 B), `global.ini`, DXVK `d3d8/d3d9/d3d10core/d3d11/dxgi.dll`,
`ReShade.ini`, `ReShade2.ini`, `ReshadePreset.ini`, `RE5Fix.asi`, `RE5Fix.ini`,
`RE5EnhancedMovement.asi`, `xinput1_3.dll`, `dlss5-feed.addon32`, `dlss5-feed.cfg`,
`modinfo.ini`, `README_INSTALL_ENG.txt`, `README_INSTALL_ESP.txt`,
`re5_mod_fix_prompt_ENG.md`, `re5_mod_fix_prompt_ESP.md`, `RE5Trainer.exe`,
`RE5GEUltimateTrainer.exe`, `README.txt`, `CHANGELOG.txt`.

Not copied (deliberately): `re5dx9.exe`, `Launcher.exe`, `re5dx9.exe.cat`, `re5dx9.exe.CFG`,
`BH5AE_install.vdf`, `unins000.*`, `licenses\`, `nativePC_MT\` assets, `dlss5-feed-crash.dmp`
(57.9 MB crash dump), `dlss5-feed.log`, `ReShade.log*`, `Launcher_d3d9.log`,
`launcher_d3d11.log`, `RE5Trainer_d3d9.log`, `re5LoadFails_jim.txt` (0 B), `screenshot.png`.

## `nativePC_MT` breakdown

| Subfolder | Size |
|---|---|
| `Image` | 7,301.2 MiB (`Archive` = 1,231 `.arc`; `Pack` = 1 file) |
| `sound` | 959.7 MiB |
| `movie` | 215.0 MiB |
| `effect` | 129.1 MiB |
| `pawn` | 52.7 MiB |
| `stage` | 52.2 MiB |
| `etc` | 38.9 MiB |
| `id` | 13.2 MiB |
| `system` | 1.4 MiB |
| `dlc` | empty |

File mix: `.efl` 5,505 · `.sngw` 3,985 · `.arc` 1,232 · `.tex` 707 · `.spc` 492 · `.srq` 486 ·
`.srd` 379 · `.mse` 249 · `.mod` 192 · `.stq` 86 · `.stp` 65 · `.ean` 61.

Loose files newer than the 2026-10-25 Steam install (i.e. live overrides):

```
nativePC_MT\sound\bgm\oto\bgm\s_bgm\s_bgm014.sngw     7,118.3 KiB   2026-10-26 12:22:18
nativePC_MT\sound\bgm\oto\bgm\s_bgm\s_bgm020.sngw     3,194.1 KiB   2026-10-26 12:22:24
nativePC_MT\sound\bgm_dc\oto\bgm\s_bgm\s_bgm025.sngw  3,194.1 KiB   2026-10-26 12:22:24
```

Those three are the only live asset overrides; every character/reskin mod in `ms\` is **staged,
not installed**.

## Runtime evidence (from the install's own logs)

- **DXVK v3.1**, x86, gcc 16.2.0 (`Launcher_d3d9.log`). Device: NVIDIA GeForce RTX 5070,
  driver 610.88.0. The game is being rendered through D3D9 → Vulkan.
- **ReShade 6.8.0.2156 (32-bit)** loaded from `C:\ProgramData\ReShade\ReShade32.dll` into
  `Launcher.exe` (`ReShade.log`). It is a **global Vulkan layer** (`VK_LAYER_reshade`,
  `C:\ProgramData\ReShade\ReShade32.json`), not a proxy DLL in the game folder.
- Active preset `ReshadePreset.ini`: `vort_MotionEffects@vort_Motion.fx`,
  `DLSS5_Feed@DLSS5_Feed.fx`, with `DLSS5_MV_PROVIDER=2`.
- `ReShade.ini` `[ADDON]` requests `deep-fried-chicken.addon64`, `dlss5-feed.addon64`,
  `dlss5-bridge.addon64`. On disk only `host64\deep-fried-chicken.addon64` and the 32-bit
  `dlss5-feed.addon32` exist — the other two 64-bit addons are not present.
- RE5Fix is configured as: FOV +25, FPS cap 120, shadowmap 2048, colour filter removed,
  resolution limits removed, UI scaling / ultrawide crash / movie fixes on.
- `RE5EnhancedMovement.log` reports `v0.3.37.6.136` and ends with
  *"Waiting for unpacked game code; no hooks are installed yet"* plus
  `Startup pending validation = 0x00000014`. The last recorded session did not finish hooking.

## Anomalies recorded, not corrected

1. `Launcher.exe` is a copy of the patched `re5dx9.exe`. `README_INSTALL_ENG.txt` says the
   original was renamed to `Launcher.bak`; **no `Launcher.bak` exists** in the install, so the
   vanilla launcher cannot be restored from disk.
2. The three installed `.sngw` files match neither staged BGM archive by size or hash, so their
   source mod is unproven.
3. `dlss5-feed-crash.dmp` (2026-10-27) exists next to a `dlss5-feed.log` that was still being
   written on 2026-11-08 — one crash, then continued use.
4. `RE5Fix.asi` (32,768 B) carries no version resource and no identifying strings.
5. `ms\` mixes original archives with partially extracted folders (some `modinfo.ini` present,
   some mod trees near-empty, e.g. `Chris Redfield-578…` has a folder but 0 files).
