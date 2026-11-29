================================================================================
ENHANCED MOVEMENT - Remastered Compatible Setup (v5.0 Final All-in-One Fix)
Resident Evil 5 PC (Steam)
================================================================================

SUMMARY OF FIXES AND IMPROVEMENTS IN THIS VERSION (v5.0):

1. FIX FOR "ERR08: Memory overrun" ERROR (At 4K / High Resolutions):
   - Root Cause: In 32-bit executables without the LARGE_ADDRESS_AWARE (LAA) flag,
     Windows limits virtual address space to only 2 GB. Playing at 4K with the 14 GB HD
     textures from Remastered required >2 GB of memory when loading any map, causing the
     MT Framework engine to collapse immediately with "ERR08: Memory overrun".
   - Implemented Solution: The PE headers of "Launcher.exe" and "re5dx9.exe" were patched
     with the LAA flag (Characteristics 0x0123), granting full access to 4 GB of virtual
     memory. The game now loads maps at 4K without crashing.

2. FIX FOR "res =1 err = 0x0000007e" STARTUP ERROR & HIGH REFRESH RATE CRASH (>16 REFRESH RATES):
   - Root Causes in Clean Steam Installation:
     1) Capcom's original launcher executable ("Launcher.exe") fails to invoke dependencies
        on Windows 10/11, displaying "res =1 err = 0x0000007e, the specified module could not be found".
     2) When launching the game directly via "re5dx9.exe", the MT Framework DX9 engine has an assembly
        flaw: the function enumerating primary monitor refresh rates uses a fixed buffer with space
        for only 16 modes. On modern gaming monitors (144Hz, 165Hz, 240Hz, or with G-Sync/FreeSync
        enabled), more than 16 frequencies are reported, causing a stack overflow and return address
        overwrite that crashes the game instantly upon startup without an error prompt.
   - Implemented Solution:
     * The original launcher was renamed to "Launcher.bak", and a copy of "re5dx9.exe" (patched with LAA)
       was placed and renamed to "Launcher.exe". Steam now opens the actual game executable directly.
     * In the final package with Remastered, integrated DirectX and resolution handling prevents this
       crash. Community display fix files ("MODS backups\display_fix_extracted": d3d9.dll and d3d9_real.dll)
       are kept as reference for unmodded clean Steam setups.

3. FIX FOR GREEN COLOR TINT / FULL SHADER LOADING:
   - Root Cause: The 2023 Steam executable is packed/encrypted with Enigma DRM. The original RE5Fix
     plugin attempted to scan and patch the green tint instruction 1 second after process start,
     before the executable was decrypted in RAM, failing silently and leaving the green tint active.
   - Implemented Solution: Integrated "RE5Fix.asi" with an adjusted injection timer (3000 ms) to wait
     for Enigma memory decryption, configured in "RE5Fix.ini":
     [Remove Colour Filter] Enabled = true.
     Upon entering gameplay, the in-memory color filter toggle (0x0047BD08) is disabled automatically,
     allowing ReShade and Remastered to appear clean, vibrant, and without greenish haze.

4. 100% FUNCTIONAL CONTROLLER / GAMEPAD (STEAM INPUT / XBOX / PLAYSTATION):
   - Includes the official, clean Microsoft DirectX 9 "xinput1_3.dll" in the game root, preventing
     analog stick inputs from being blocked or improperly intercepted. Controllers work natively
     and smoothly.

5. SIMULTANEOUS MOVEMENT ENGINE AND SHADERS:
   - "RE5EnhancedMovement.asi" and "reshade.asi" run simultaneously under Ultimate ASI Loader ("dinput8.dll").
     You can aim, shoot, heal, and reload while moving, all while enjoying remastered visual enhancements.

6. PRECISE AIMING CONTROL FOR SCOPED WEAPONS (RIFLES AND ROCKET LAUNCHERS):
   - When aiming with scoped weapons (S75, Dragunov, PSG-1 Rifles and Rocket Launchers), the mod
     automatically switches to native vanilla game behavior:
     * Leg movement is locked while aiming for maximum stability and precision.
     * Right analog stick has full aim camera control (both horizontal and vertical axes).
     * Left analog stick is dedicated exclusively to zoom in / zoom out (original mechanic).
   - For all other weapons (handguns, shotguns, machine guns, magnums, grenades, eggs, sprays),
     full free movement while aiming, shooting, reloading, and healing is preserved.

--------------------------------------------------------------------------------
INSTALLATION ORDER IN FLUFFY MOD MANAGER:
--------------------------------------------------------------------------------
   Step 1: Activate "Resident Evil 5 Remastered"
   Step 2: Activate "ENHANCED MOVEMENT (Remastered Compatible)"

   * Fluffy will apply the 4GB LAA executables, the RE5Fix.asi green tint remover,
     the official XInput library, and locomotion animations without altering Remastered HD textures.

--------------------------------------------------------------------------------
IN-GAME CONTROLS:
--------------------------------------------------------------------------------
- Movement: Aim, shoot, reload, and heal while walking normally.
- Rifles and Rocket Launchers: Movement locked while aiming; right stick aims on both axes and left stick zooms.
- ReShade:
  * F9 / Scroll Lock key: Toggle ReShade effects on/off.
  * Home key: Open ReShade configuration overlay.
- Controller: Fully compatible via Steam Input or native DirectInput/XInput gamepad.
================================================================================
