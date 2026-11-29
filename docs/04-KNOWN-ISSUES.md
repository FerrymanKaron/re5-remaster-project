# 04 — Known issues and open questions

Ordered by how likely they are to bite you.

## Git / hosting

1. **This repository is the redistributable subset, not the whole snapshot.** It carries ~21 MiB
   of payload against 185 upstream files / 1,019 MiB. `manifest/files.sha256` still lists every
   upstream file, so `Verify-Manifest.ps1` reports absent files as information rather than as
   failures; add `-Strict` if you want a missing file to fail. `payload/README.md` lists what
   is absent and where each piece comes from.
2. **`payload/06-dlss5-feeder/host64/nvngx_dlssnr.dll` (158 MB) is not here at all.** It exceeds
   GitHub's hard 100 MB per-file limit, and it is NVIDIA's runtime, not this project's - pinning a
   driver-version-bound DLL in a repository helps nobody. Fetch it with the feeder host.
3. **Trainers are not here.** RE5Trainer's readme forbids reproduction and redistribution of the
   binary, so `payload/08-trainers/` was removed before publishing. It is opt-in anyway: the
   install order never needs it.
4. **The Nexus archives are not here.** `payload/09-optional-nexus-mods/` was removed for the same
   reason: Nexus terms prohibit re-uploading a mod's files elsewhere. `docs/03-ATTRIBUTION.md`
   keeps the record (mod IDs, authors, versions) so each one can be fetched from its own page.
5. Non-ASCII folder names in the optional Nexus set (for example `SHEVA FT CUADRILLO ROJO`) can
   render oddly on non-Windows checkouts if you restore them. Set `git config core.quotepath false`
   to see it properly.

## Install / runtime

6. **No `Launcher.bak`.** The install's `Launcher.exe` is a byte-identical copy of the patched
   `re5dx9.exe`; the vanilla launcher is gone. Steam "Verify integrity" is the only way back.
7. **LAA patch is load-bearing.** Vanilla `re5dx9.exe` is not LAA-aware, so the ~14 GB of 4K HD
   content overruns the 2 GB address space → `ERR08: Memory overrun`. Any Steam update that
   replaces `re5dx9.exe` silently undoes the patch.
8. **Steam updates overwrite the pack.** Root-level proxies (`dinput8.dll`, `d3d9.dll`, `dxgi.dll`,
   `xinput1_3.dll`) survive, but `Launcher.exe`, `re5dx9.exe` and packed assets do not.
   Re-apply the LAA patch and re-check `nativePC_MT` after every update.
9. **`RE5EnhancedMovement.log` ended with "no hooks are installed yet"** and
   `Startup pending validation = 0x00000014` on the last recorded session. The mod may have been
   inactive despite the files being present. Re-check that log after the first launch following
   any reinstall — the `.asi` alone is not enough, `plugins\RE5EnhancedMovement.dll` must be
   present.
10. **`ReShade.ini` requests addons that are not on disk** (`dlss5-feed.addon64`,
    `dlss5-bridge.addon64`). Only the 32-bit addon and `deep-fried-chicken.addon64` exist. The
    stale entries are harmless but confusing; leave them unless you change the feeder version.
11. **ReShade state lives outside the game folder.** `C:\ProgramData\ReShade\` (global Vulkan
    layer, `ReShadeApps.ini`) is machine-bound. Copying `reshade-shaders\` and the ini files to
    another PC without a global ReShade install produces no effects at all.
12. **No `dxvk.conf`.** DXVK runs on defaults; anything you tune (HUD, `d3d9.maxFrameLatency`,
    shader cache path) is currently implicit and not captured here.
13. **Monitors exposing more than 16 refresh-rate modes crash the vanilla launcher**
    (`res = 1 err = 0x0000007e` / silent exit). That is why `Launcher.exe` is swapped for the game
    executable. Do not restore the original launcher on a high-refresh display.
14. **32-bit DLSS5 Feeder is experimental.** `dlss5-feed-crash.dmp` (57.9 MB, 2026-10-27) is
    evidence of at least one host crash. The dump is not tracked; the feeder can also produce a
    black frame or a stuck overlay if the host process dies mid-session.

## Provenance gaps

15. **`RE5Fix.asi` is unidentified** — 32,768 B, no version resource, no strings. It is kept
    because Enhanced Movement v5.0 depends on its patched build. Do not replace it blindly.
16. **The three installed `.sngw` files are unattributed** — sizes and hashes match neither
    staged BGM archive, so the source mod is unproven.
17. **`modinfo.ini` in the game root belongs to Enhanced Movement**, not to the install as a
    whole. Mod managers that read it may mislabel the root.
18. **`ms\` (now `payload/09-optional-nexus-mods/`) mixes archives and partial extracts.**
    `Chris Redfield-578…` extracted to an empty folder; `Enhanced Movement` extracted to a
    105 MiB full tree duplicating layers 01/04/05/07. Do not assume extract == install.
19. **`re5LoadFails_jim.txt` is 0 bytes** and unexplained — possibly a probe for a load failure
    that never reproduced. Not included.
20. **Trainers and online play.** RE5 still has networked co-op; memory-editing trainers have no
    place in an online session regardless of what the license allows offline.
