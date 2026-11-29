# 03 — Attribution and redistribution status

Every binary here belongs to someone else. This file is the record of who owns what. Where a
field says *unverified*, no version resource or readme in the install identifies it, and no
claim is being made.

**Redistribution** means "may this repository be published publicly with the file included".

Rows marked **No** or *permission required* are not present in this repository - see `payload/README.md` for what ships and what you fetch. The verdict column is unchanged from the original snapshot; it is what decided this split.

## Components referenced by `payload/`

| Layer / file | Component | Author | Version evidence | Source | Redistribution |
|---|---|---|---|---|---|
| `01-asi-loader\dinput8.dll` | Ultimate ASI Loader | ThirteenAG | PE version `1.0.0.0`, 2,160,128 B | github.com/ThirteenAG/Ultimate-ASI-Loader (MIT) | Yes, under upstream license |
| `01-asi-loader\global.ini` | ASI Loader config | this project | — | — | Yes |
| `02-dxvk\*.dll` | DXVK (x86) | Philip Rebohle / doitsujin + contributors | `DXVK: v3.1`, `Build: x86 gcc 16.2.0` (`Launcher_d3d9.log`) | github.com/doitsujin/dxvk (zlib) | Yes, keep zlib notice |
| `03-reshade\ReShade.ini`, `ReShade2.ini`, `ReshadePreset.ini` | ReShade config | crosire / this install | ReShade `6.8.0.2156` | reshade.me | Config: yes. DLL is not shipped |
| `03-reshade\reshade-shaders\Shaders\vort_*.fx`, `Includes\vort_*` | vort shader pack | vort | unverified | ReShade community pack | Permission required |
| `03-reshade\reshade-shaders\Shaders\DLSS5_Feed.fx` | DLSS5 Feed shader | DLSS5 Feeder project | bundled with feeder `1.16.0-beta.2` | unverified | Permission required |
| `03-reshade\reshade-shaders\Shaders\{ReShade,Blending,DrawText,Macros,TriDither,DisplayDepth}*` | ReShade stock shaders | crosire | ReShade 6.8.0.2156 | reshade.me | Yes, under ReShade license |
| `03-reshade\reshade-shaders\Textures\vort_BlueNoise.png`, `vort_MLUT.png` | vort textures | vort | unverified | ReShade community pack | Permission required |
| `03-reshade\external\ReShadeApps.ini` | Global injection allow-list | local | 182 B | `C:\ProgramData\ReShade` | Reference copy only |
| `04-re5fix\RE5Fix.asi`, `RE5Fix.ini` | RE5Fix | **unverified** (no version resource, no strings) | 32,768 B, ini values documented in `00-SCAN.md` | unverified | No — author unknown |
| `05-enhanced-movement\RE5EnhancedMovement.asi` | ENHANCED MOVEMENT (Remastered Compatible) | NUTELCIO ("Fixed for Remastered") | `5.0-final`, runtime `0.3.37.6.136` | nexusmods.com/residentevil5/mods/1148; patreon.com/c/Nutelcio | Permission required |
| `05-enhanced-movement\plugins\RE5EnhancedMovement.dll` | same mod, plugin body | NUTELCIO | 404,992 B | as above | Permission required |
| `05-enhanced-movement\modinfo.ini` | mod metadata | NUTELCIO | `version=5.0-final` | as above | Yes (metadata) |
| `05-enhanced-movement\README_INSTALL_*.txt`, `re5_mod_fix_prompt_*.md` | install docs | NUTELCIO | v5.0 | as above | Yes (docs, with attribution) |
| `06-dlss5-feeder\dlss5-feed.addon32` | DLSS 5 Feeder addon (32-bit) | DLSS5 Feeder project | `1.16.0-beta.2` (ReShade overlay string) | unverified | Permission required |
| `06-dlss5-feeder\dlss5-feed.cfg` | Feeder config | local | — | — | Yes |
| `06-dlss5-feeder\host64\dlss5-feed-host64.exe` | Feeder host process | DLSS5 Feeder project | 1.16.0-beta.2 | unverified | Permission required |
| `06-dlss5-feeder\host64\deep-fried-chicken.addon64`, `deep-fried-chicken-nvngx.dll`, `.cfg`, `.log` | deep-fried-chicken addon | unverified | unverified | unverified | Permission required |
| `06-dlss5-feeder\host64\sl.common.dll`, `sl.dlss.dll`, `sl.dlss_g.dll`, `sl.dlss_nr.dll`, `sl.interposer.dll`, `sl.nis.dll`, `sl.pcl.dll`, `sl.reflex.dll` | NVIDIA Streamline | NVIDIA | unverified | NVIDIA Streamline SDK | No — proprietary redistributable |
| `06-dlss5-feeder\host64\nvngx_dlss.dll` | NVIDIA DLSS runtime | NVIDIA | unverified | NVIDIA | No — proprietary; 56 MB |
| `06-dlss5-feeder\host64\nvngx_dlssnr.dll` | NVIDIA DLSS ray-reconstruction runtime | NVIDIA | unverified | NVIDIA | **No, and git-ignored** (158 MB > GitHub 100 MB limit) |
| `06-dlss5-feeder\host64\dxgi.dll` | DXVK 64-bit (for the host) | DXVK contributors | unverified 64-bit build | github.com/doitsujin/dxvk | Yes, keep zlib notice |
| `06-dlss5-feeder\host64\ReShade.ini`, `ReShade.log*`, `dlss5-feed-host.log` | host config/logs | local | — | — | Yes |
| `07-xinput\xinput1_3.dll` | Microsoft XInput 1.3 | Microsoft | `9.18.944.0000` | DirectX 9 redistributable | Yes, under DirectX redist terms |
| `08-trainers\RE5Trainer.exe`, `README.txt`, `CHANGELOG.txt` | RESIDENT EVIL 5 GOLD EDITION TRAINER | Reggiekilla (Thothsjudge) | `1.4` | readme in package | **No — license forbids redistribution** |
| `08-trainers\RE5GEUltimateTrainer.exe` | RE5 GE Ultimate Trainer | unverified | file date 2023-03-04 | unverified | No — author unknown |
| `10-audio-overrides\...\s_bgm014.sngw`, `s_bgm020.sngw`, `s_bgm025.sngw` | BGM overrides | **unknown** | mtimes 2026-10-26 | does not match any staged archive | No — source unproven |

## Nexus mods staged under `payload/09-optional-nexus-mods/`

Nexus file names encode `<title>-<mod id>-<version>-<timestamp>`. None of these are installed in
the source install; they are staged downloads plus partial extracts.

| Mod ID | Staged name | Author / version (from `modinfo.ini`) | Installed? |
|---|---|---|---|
| 578 | Chris Redfield | unknown — extract is an empty folder | No |
| 554 | Chris Tactical | unknown — no `modinfo.ini` | No |
| 1148 | ENHANCED MOVEMENT Remastered Compatible | NUTELCIO, `5.0-final` | **Yes** (as layers 01/04/05/07) |
| 167 | Jill Unzipped - full | HenryVIII, `1.0` | No |
| 749 | Modified BGM files (Looming Dread, RE2R/RE4R Mercenaries) | unknown | No |
| 1172 | RE5 Around The World | unknown — `nativePC_MT` BGM replacement | No |
| 359 | Rebecca Cowgirl | Cond3mned, Ironsoul, `v1.0` | No |
| 817 | REMADE CHRIS PACK | NUTELCIO, `2.0` (`uPl00ChrisCos3/4.arc`) | No |
| 624 | RESKIN PACK X 6 SHEVA TRIBAL AND FT | unknown — 6 variants of `uPl01ShebaCos1/4.arc` | No |
| 819 | SHEVA TRIBAL HAIR PACK | NUTELCIO, `1.0` (braids / ponytails / short) | No |

None of these archives are in this repository. Nexus terms prohibit re-uploading a mod's files elsewhere, so this table is kept as the record of what was staged: each mod can be fetched from its own page by the ID above.

## Game data referenced, never copied

Resident Evil 5, `re5dx9.exe`, `Launcher.exe`, `re5dx9.exe.cat`, `BH5AE_install.vdf` and the
whole `nativePC_MT` asset tree are © Capcom. Only their hashes and versions appear in this repo.
