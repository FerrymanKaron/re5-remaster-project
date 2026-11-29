# 01 — Install, verify, roll back

## Prerequisites

1. **Vanilla baseline**: Resident Evil 5, Steam AppID `21690`, build `11465250`, installed at
   `C:\Program Files (x86)\Steam\steamapps\common\Resident Evil 5`. Launch the game once
   unmodded, on the DirectX 9 executable (`re5dx9.exe`), and quit.
2. **ReShade** (external, not in this repo): install ReShade 6.8.x as a **global Vulkan layer**
   so `C:\ProgramData\ReShade\ReShade32.dll` exists. The v3.1 DXVK layer is what ReShade hooks —
   without DXVK, the Vulkan layer never loads.
3. **LAA-patched executables**: Enhanced Movement's v5.0 installer patches the
   `LARGE_ADDRESS_AWARE` flag into `re5dx9.exe` and replaces `Launcher.exe` with a copy of it.
   The upstream launcher also crashes on monitors exposing more than 16 refresh rates, which is
   why the swap is done. Make **your own** backup before patching:

   ```powershell
   Copy-Item "<game>\re5dx9.exe" "$env:USERPROFILE\Desktop\re5dx9.exe.bak" -Force
   Copy-Item "<game>\Launcher.exe" "$env:USERPROFILE\Desktop\Launcher.exe.bak" -Force
   ```

   The captured install has **no** `Launcher.bak`, so it cannot restore the original launcher.
   That is a known gap, not something this pack fixes.
4. Close the game, Steam overlay injections, trainers and any capture tool before copying files.

## Order

Copy layer by layer. Each layer mirrors its destination; `modpack.json` states the target.

| # | Layer | Destination | Notes |
|---|---|---|---|
| 1 | `01-asi-loader` | game root | `dinput8.dll` proxy + `global.ini` |
| 2 | `02-dxvk` | game root | 5 DLLs; restart game between layers if you are testing incrementally |
| 3 | `03-reshade` | game root | config + shaders only; **skip `external/`** |
| 4 | `04-re5fix` | game root | `.asi` + `.ini` |
| 5 | `05-enhanced-movement` | game root | `.asi` **and** `plugins\RE5EnhancedMovement.dll` |
| 6 | `06-dlss5-feeder` | game root | addon + `host64\` tree |
| 7 | `07-xinput` | game root | `xinput1_3.dll` |
| 8 | `10-audio-overrides` | game root (`nativePC_MT\…` inside the layer) | 3 `.sngw` files |
| opt | `08-trainers` | game root | runtime only, no files touched in game data |
| manual | `09-optional-nexus-mods` | per mod | never bulk-copy |

Layers 4, 5 and 6 ship their settings and metadata only - the .asi/.dll/.exe bodies come from their authors. Rows 8-10 are not bundled at all. payload/README.md names every absent file and where to get it, and Verify-Manifest.ps1 will confirm each download before you install it.

Automated equivalent with backup and logging:

```powershell
.\scripts\Backup-GameFiles.ps1 -Profile full-stack
.\scripts\Install-Modpack.ps1   -Profile full-stack -Backup -WhatIf   # preview
.\scripts\Install-Modpack.ps1   -Profile full-stack -Backup          # apply
```

## Per-layer detail

**01-asi-loader** — `global.ini` contains `[GlobalSets] DontLoadFromDllMain=0`, so ASI plugins
load from `DllMain`. RE5Fix needs a delayed patch (the 2023 Steam exe is packed and decrypts in
memory), which is why the Enhanced Movement package ships its own `RE5Fix.asi` tuned to ~3000 ms.
Keep both together.

**03-reshade** — `ReShade.ini` sets `EffectSearchPaths`/`TextureSearchPaths` to
`.\reshade-shaders`, `CurrentPresetPath=.\ReShadePreset.ini`, `PerformanceMode=1`,
`PreprocessorDefinitions=DLSS5_MV_PROVIDER=2`. `ReShade2.ini` is a legacy/secondary profile and
is kept for fidelity with the source install. `external\ReShadeApps.ini` documents the global
injection allow-list in `C:\ProgramData\ReShade`; it is **not** copied into the game.

**05-enhanced-movement** — the `.asi` is the loader-facing entry point; the real implementation
is `plugins\RE5EnhancedMovement.dll`. Copying only the `.asi` leaves the mod dead.

**06-dlss5-feeder** — the 32-bit `dlss5-feed.addon32` is a ReShade addon; `host64\` is a separate
64-bit process that owns the NGX/DLSS work and talks to the addon. `host64\dxgi.dll` is DXVK's
64-bit build for that host, not a game proxy. Do not rename anything in `host64\`.

## Verify after install

```powershell
.\scripts\Scan-Install.ps1                  # inventory + mod presence
.\scripts\Verify-Manifest.ps1               # payload integrity
Get-Content "<game>\Launcher_d3d9.log" -TotalCount 5   # DXVK v3.1 banner
Get-Content "<game>\ReShade.log" -TotalCount 1         # ReShade 6.8.0.2156, VK layer
Get-Content "<game>\RE5EnhancedMovement.log"
```

Success criteria, matching the captured install: DXVK banner appears, ReShade initialises from
`C:\ProgramData\ReShade\ReShade32.dll`, `RE5Fix` removes the green tint, Enhanced Movement logs
its version and installs hooks, the game reaches the main menu at the expected resolution with
no ERR08.

## Roll back

`Install-Modpack.ps1 -Backup` writes every replaced original to
`backup\<timestamp>\<relative path>` and a log next to it. To roll back, copy that tree back over
the game root in reverse layer order. To return to a clean game instead, delete the mod files and
run **Steam → Properties → Installed Files → Verify integrity**; note that verification will
restore vanilla `re5dx9.exe` and `Launcher.exe` and therefore undo the LAA patch.
