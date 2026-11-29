# 05 — Canonical sources

Where to re-download each component instead of trusting a copy inside `payload/`. Use the normal
Chrome method for Nexus: open the Files tab in your own browser, click **Manual Download**, then
**Slow Download**. Do not automate the download.

## Tools and loaders

| Component | Where |
|---|---|
| Ultimate ASI Loader | https://github.com/ThirteenAG/Ultimate-ASI-Loader/releases |
| DXVK (x86 build) | https://github.com/doitsujin/dxvk/releases |
| ReShade 6.8.x (32-bit, global install) | https://reshade.me |
| ReShade shader repository (vort pack) | https://github.com/crosire/reshade-shaders |
| NVIDIA Streamline / NGX runtimes | NVIDIA developer downloads (Streamline SDK) or the DLSS Feeder release you used |
| Microsoft DirectX 9 redistributable (`xinput1_3.dll`) | https://www.microsoft.com/download/details.aspx?id=8109 |

## Nexus (Resident Evil 5)

| Mod ID | Files tab |
|---|---|
| 1148 | https://www.nexusmods.com/residentevil5/mods/1148?tab=files |
| 578 | https://www.nexusmods.com/residentevil5/mods/578?tab=files |
| 554 | https://www.nexusmods.com/residentevil5/mods/554?tab=files |
| 167 | https://www.nexusmods.com/residentevil5/mods/167?tab=files |
| 749 | https://www.nexusmods.com/residentevil5/mods/749?tab=files |
| 1172 | https://www.nexusmods.com/residentevil5/mods/1172?tab=files |
| 359 | https://www.nexusmods.com/residentevil5/mods/359?tab=files |
| 817 | https://www.nexusmods.com/residentevil5/mods/817?tab=files |
| 624 | https://www.nexusmods.com/residentevil5/mods/624?tab=files |
| 819 | https://www.nexusmods.com/residentevil5/mods/819?tab=files |

## Not found at any source yet

| Component | Status |
|---|---|
| `RE5Fix.asi` (32,768 B) | no version info, no readme, unknown author — source line unknown |
| `RE5GEUltimateTrainer.exe` (7,591,936 B, 2023-03-04) | author unknown |
| DLSS 5 Feeder 1.16.0-beta.2 | host/addon source unverified |
| `deep-fried-chicken.addon64` + `deep-fried-chicken-nvngx.dll` | source unverified |
| vort shader pack (`vort_Motion.fx`, `vort_Static.fx`, `vort_MLUT.png`) | pack author "vort"; specific release unverified |
| Installed `s_bgm014/020/025.sngw` | no matching archive in `payload/09-optional-nexus-mods/` |

If you locate any of these, record the URL, release date and hash here and in
`docs/03-ATTRIBUTION.md`, then regenerate `manifest/files.sha256`.
