# Changelog

All notable changes to this modpack snapshot. Dates are local (UTC+? as reported by the machine).

## [1.1.0] — 2026-11-29

### Changed

- Published the project publicly, which meant splitting the snapshot into what may be
  redistributed and what may not. This repository now carries the scripts, documentation,
  manifest, configuration, and the binaries whose upstream licences allow it (~30 MB).
- `payload/README.md` added: what is absent, why, and how to restore a file locally.
- Machine-specific ReShade `IntermediateCachePath` values removed; the cache now uses ReShade's
  default location so the configuration is portable between machines.
  Those three manifest lines record the sanitised hashes; every other file is unchanged from the
  source install.

### Fixed

- `.gitattributes` now marks `payload/**` as `-text`. Git's `text=auto` was converting line
  endings on checkout, so a fresh clone failed its own `manifest/files.sha256` for 14 text files.

### Removed

- `payload/08-trainers` — RE5Trainer's licence grants no right to reproduce or redistribute it.
- `payload/09-optional-nexus-mods` — Nexus terms prohibit re-uploading mod archives elsewhere.
- `payload/10-audio-overrides` — upstream source could not be established.
- NVIDIA NGX/Streamline DLLs — proprietary redistributables, and version-bound to the driver.
- Third-party binaries marked "permission required": Feeder host and addons, Enhanced Movement,
  RE5Fix, vort shaders and `DLSS5_Feed.fx`.

`manifest/files.sha256` still records all 185 upstream files, so any of the above can be proven
correct after downloading it from its author.

## [1.0.0] — 2026-11-28

### Added

- Initial capture of the working Resident Evil 5 Steam install (AppID `21690`, build `11465250`).
- Ten install-ordered payload layers: ASI loader, DXVK 3.1, ReShade 6.8.0.2156 config + shaders,
  RE5Fix, Enhanced Movement 5.0-final, DLSS5 Feeder 1.16.0-beta.2, XInput 1.3, trainers,
  staged Nexus mods, and the three installed `.sngw` overrides.
- `manifest/modpack.json` — layer metadata, destinations, redistribution flags, four profiles.
- `manifest/files.sha256` — SHA-256 of all 185 payload files (1,068,747,566 bytes).
- Scripts: `Scan-Install.ps1`, `Backup-GameFiles.ps1`, `Install-Modpack.ps1`,
  `Restore-Backup.ps1`, `Verify-Manifest.ps1`, `Build-Manifest.ps1`, shared `ModpackCommon.ps1`.
- Documentation: scan evidence, install order, load-order/hook chain, attribution, known issues,
  canonical sources.

### Verified

- All 185 copied files are byte-identical to the source install (0 mismatches).
- `Launcher.exe` is byte-identical to the LAA-patched `re5dx9.exe`.
- DXVK v3.1 and ReShade 6.8.0.2156 confirmed from the install's own logs.
- No game file was created, modified, renamed or deleted during the capture.

### Known gaps at release

- `nvngx_dlssnr.dll` (158 MB) is git-ignored (GitHub 100 MB limit).
- Trainer binaries and Nexus archives are non-redistributable; keep the repo private.
- `RE5Fix.asi` and the three BGM overrides have no confirmed upstream source.
- No `Launcher.bak` in the source install.
