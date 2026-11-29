# 02 — Load order and how the chain actually hooks

The order below is not cosmetic: each stage depends on the one before it.

## Runtime chain

```
Steam → Launcher.exe  (== LAA-patched re5dx9.exe)
   │
   ├─ d3d9.dll  ─── DXVK 3.1 (x86) ─── Vulkan ─── GPU
   │                                   │
   │                                   └─ VK_LAYER_reshade (global, C:\ProgramData\ReShade\ReShade32.dll)
   │                                          ├─ vort_Motion.fx / vort_Static.fx
   │                                          └─ DLSS5_Feed.fx  ──IPC──> host64\dlss5-feed-host64.exe
   │                                                                        ├─ Streamline sl.*
   │                                                                        ├─ nvngx_dlss.dll / nvngx_dlssnr.dll
   │                                                                        └─ deep-fried-chicken.addon64
   │
   ├─ dinput8.dll ── Ultimate ASI Loader ──┬─ RE5Fix.asi
   │                                       └─ RE5EnhancedMovement.asi
   │                                              └─ plugins\RE5EnhancedMovement.dll
   │
   └─ xinput1_3.dll (Microsoft, so pad input is not eaten by a proxy)
```

Two independent injection paths: **graphics** (DXVK → ReShade Vulkan layer) and **game code**
(ASI loader). They do not share an entry point, so a failure in one does not imply the other.

## Why the order matters

1. **DXVK before ReShade.** ReShade is a Vulkan layer here. Without DXVK presenting a Vulkan
   device, the layer has nothing to attach to and the game silently runs unshaded.
2. **ReShade before DLSS5 Feeder.** `dlss5-feed.addon32` is a ReShade addon; it is enumerated
   from `ReShade.ini → [ADDON] LoadFromDllMain`. No ReShade, no addon, no feeder.
3. **Feeder host is 64-bit, game is 32-bit.** `host64\*` must stay a separate process; the
   addon bridges motion vectors and colour over IPC. Copying 64-bit DLLs into the game root
   (other than `host64\`) would be ignored at best.
4. **ASI loader before every `.asi`.** `dinput8.dll` is the only reason `RE5Fix.asi` and
   `RE5EnhancedMovement.asi` are read.
5. **Enhanced Movement after RE5Fix.** Enhanced Movement ships its own RE5Fix build/ini tuned to
   the packed 2023 executable (delayed in-memory patch of the colour-filter toggle). Replacing
   `RE5Fix.asi`/`RE5Fix.ini` with another build can leave the green tint in place.
6. **`plugins\RE5EnhancedMovement.dll` is required.** The `.asi` is a stub entry point; without
   the plugin the mod reports itself and does nothing.
7. **`nativePC_MT` overrides last.** Loose files under `nativePC_MT` win over the packed `.arc`
   data, so audio/character overrides must be dropped in after the base assets exist.

## Conflict matrix

| Pair | Interaction |
|---|---|
| DXVK ↔ ReShade | Required pairing. DXVK v3.1 + ReShade 6.8.0.2156 confirmed in logs. |
| ReShade ↔ DLSS5 Feeder | Feeder needs `DLSS5_Feed.fx` and `DLSS5_MV_PROVIDER=2` in the preset. |
| ReShade ↔ trainers | Trainer overlays and ReShade overlay share hotkeys; F9/F10/F11 collide. |
| RE5Fix ↔ Enhanced Movement | Enhanced Movement expects its bundled RE5Fix; do not mix builds. |
| Enhanced Movement ↔ character mods | `pl00`/`pl01` animation and model arcs can overlap; install one character mod at a time. |
| `xinput1_3.dll` ↔ Steam Input | Keep the Microsoft DLL; a proxy `xinput1_3.dll` breaks analog aiming. |
| DXVK ↔ HDR/RTX features | DXVK path is Vulkan; NVIDIA driver-level DLSS toggles do not apply to the D3D9 path. |

## Layer → destination map

`modpack.json` is authoritative. Summary:

```
01-asi-loader            → <game>\            dinput8.dll, global.ini
02-dxvk                  → <game>\            d3d8, d3d9, d3d10core, d3d11, dxgi
03-reshade               → <game>\            ReShade.ini, ReShade2.ini, ReshadePreset.ini, reshade-shaders\
03-reshade\external      → (never copied)     C:\ProgramData\ReShade\ReShadeApps.ini
04-re5fix                → <game>\            RE5Fix.asi, RE5Fix.ini
05-enhanced-movement     → <game>\            RE5EnhancedMovement.asi, plugins\, docs, modinfo.ini
06-dlss5-feeder          → <game>\            dlss5-feed.addon32, dlss5-feed.cfg, host64\
07-xinput                → <game>\            xinput1_3.dll
08-trainers              → <game>\ (opt-in)   RE5Trainer.exe, RE5GEUltimateTrainer.exe, readme/changelog
09-optional-nexus-mods   → manual only        archives + partial extracts
10-audio-overrides       → <game>\            nativePC_MT\sound\...\*.sngw
```
