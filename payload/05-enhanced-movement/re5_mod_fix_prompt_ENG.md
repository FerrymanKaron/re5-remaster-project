# MASTER GUIDE / AI AGENT PROMPT: COMPLETE COMPATIBILITY BETWEEN "ENHANCED MOVEMENT" AND "RESIDENT EVIL 5 REMASTERED" (v5.0)

This document is a complete technical specification and directive for an **AI Programming/Modding Agent** to replicate, understand, and apply the definitive solution for making the visual mod (**Resident Evil 5 Remastered**) and gameplay mod (**ENHANCED MOVEMENT**) simultaneously compatible in Resident Evil 5 (PC / Steam 2023+), resolving all memory crashes, loader conflicts, DRM timings, gamepad issues, high-refresh monitor startup crashes, and scoped weapon aiming mechanics.

---

## 1. Project Context and Objectives

| Element | Detail |
|---|---|
| **Game** | Resident Evil 5 (Steam v1.0.0.129 / DX9 / 2023 Enigma DRM build) |
| **Game Path** | `N:\steam\steamapps\common\Resident Evil 5` |
| **Visual Mod** | *Resident Evil 5 Remastered* (14 GB 4K textures, ReShade, ENB, RE5Fix) |
| **Movement Mod** | *ENHANCED MOVEMENT* (Walk while aiming, shooting, reloading, and healing) |
| **Mod Manager** | *Fluffy Mod Manager* |
| **Objective** | Run both mods seamlessly, allowing remastered 4K visuals without crashing and fluid free movement on standard weapons, while preserving native vanilla aiming and translation lock on scoped weapons (Rifles and Rocket Launchers). |

---

## 2. Root Problems and Technical Solutions

### 2.1. Fix for "ERR08: Memory overrun" Crash (4K / HD Textures)
* **Root Cause:** `re5dx9.exe` is a 32-bit application originally compiled without the `IMAGE_FILE_LARGE_ADDRESS_AWARE` (LAA) flag. By default, 32-bit Windows applications are restricted to a 2 GB virtual address space. When loading maps at 4K with the 14 GB HD textures from Remastered, memory consumption quickly exceeds 2 GB, causing the MT Framework engine to collapse with `ERR08: Memory overrun`.
* **Applied Solution:**
  1. Patch the PE COFF File Header at `Characteristics` (offset `PE_HEADER + 0x16`).
  2. Change the value from `0x0103` to `0x0123` (setting bit `0x0020 = IMAGE_FILE_LARGE_ADDRESS_AWARE`).
  3. Apply this patch to both `re5dx9.exe` and `Launcher.exe`.
  4. With LAA active on 64-bit Windows, the game gains full access to 4 GB of virtual address space, permanently eliminating the error.

### 2.2. Fix for "res =1 err = 0x0000007e" Startup Error and Modern High Refresh Rate Monitor Crash (>16 Refresh Rates)
* **Community Origin & Reference:**
  * Steam Community Thread: [Steam Community RE5 Fix Discussion](https://steamcommunity.com/app/21690/discussions/0/569291779856156022/)
  * Documented Community Solution:
    > *"Rename 'Launcher.exe' to 'Launcher.bak' and then Rename the 're5dx9' to 'Launcher.exe'.*  
    > *Additional step for if no longer get error text box but game still crashes:*  
    > *I managed to bypass the Enigma detection and get the game's assembly code. It was insanely hard, but I found the problem. It's a stack overflow and a return address overwrite in one of the functions. And you won't believe this, but the funny thing is that the game doesn't expect your primary monitor to have more than 16 refresh rates."*

* **Technical Causes in Clean ("Vanilla") Steam Installation:**
  1. **Module Error `res =1 err = 0x0000007e`:** On clean installs under Windows 10/11, Capcom's initial launcher (`Launcher.exe`) fails when resolving dynamic dependencies or invoking the child game process, throwing the system error *"res =1 err = 0x0000007e, the specified module could not be found"*.
  2. **Assembly Crash from >16 Refresh Rates (Stack Overflow):** When launching the main game (`re5dx9.exe`), the internal MT Framework function querying supported primary monitor refresh rates via DirectX 9 (`EnumAdapterModes`) stores results into a fixed-size local stack buffer allocated for only 16 elements. On modern gaming monitors (144Hz, 165Hz, 240Hz, or with G-Sync / FreeSync active), Windows reports more than 16 frequencies. This causes a stack buffer overflow, overwriting the return address and killing the process immediately upon launch with no error prompt or log file.

* **Files Involved in the Original Fix:**
  * Located in backup folder: `MODS backups\display_fix_extracted` (extracted from `MODS backups\re5_display_fix_d3d9.zip`):
    * `d3d9.dll` (14,848 bytes - hook interceptor for `EnumAdapterModes`).
    * `d3d9_real.dll` (1,535,608 bytes - genuine Windows Direct3D 9 library).

* **Status of this Fix and Relationship to the Final Mod Setup (Vital Note for AI Agents):**
  * **Executable Substitution (Active & Mandatory):**
    Replacing `Launcher.exe` is an active and mandatory part of the final mod: the defective launcher was renamed to `Launcher.bak`, and an identical copy of `re5dx9.exe` patched with LAA (Characteristics `0x0123`) was placed and renamed to `Launcher.exe`. This ensures Steam launches the 4 GB game directly without the `0x0000007e` crash.
  * **Why the `d3d9.dll` + `d3d9_real.dll` wrapper may be considered 'outdated' / superseded in the final setup:**
    The community display fix (`display_fix_extracted`) was created as a standalone emergency patch for the base unmodded game. However, in the combined suite with **Resident Evil 5 Remastered**, the rendering pipeline already uses Remastered's own `d3d9.dll` (custom ENB/graphics wrapper, 65,024 bytes), assisted by ReShade (`reshade.asi`), Ultimate ASI Loader (`dinput8.dll`), and `RE5Fix.ini`, which manage resolution, fullscreen modes, and frequencies directly.  
    Placing the 14 KB `d3d9.dll` from `display_fix_extracted` into the game root would overwrite and break Remastered's visual pipeline.
  * **Takeaway for AI Agents:** The AI must understand this background to know why `Launcher.exe` and `re5dx9.exe` are identical files in the root and why `Launcher.bak` exists, and recognize that if diagnosing a fresh clean Steam installation crashing instantly on 144Hz+ monitors without Remastered, this 16-refresh-rate assembly overflow is the root cause.

### 2.3. Fix for Green Color Filter / Full Shader Loading (Enigma DRM Timing Bypass)
* **Root Cause:** In the 2023 Steam update, Capcom packaged the executable with Enigma DRM. The standard `RE5Fix.asi` plugin attempted to scan and patch the green filter instruction at 1 second after process launch, but at that exact point the executable was not yet decrypted in memory. The scan failed silently and the green tint remained active.
* **Applied Solution:**
  1. Configure `RE5Fix.ini` with:
     ```ini
     [Remove Colour Filter]
     Enabled = true
     ```
  2. Increase the memory scan/injection delay to `3000 ms` to guarantee Enigma memory decryption has finished.
  3. At 3 seconds, memory address `0x0047BD08` has its color grading flag disabled, allowing ReShade and Remastered to display clean, natural colors without greenish tint.

### 2.4. 100% Functional Gamepad / Controller (Steam Input / Xbox / PlayStation)
* **Root Cause:** The original Remastered package included custom modified `xinput1_3.dll` wrappers that improperly intercepted analog stick inputs, breaking compatibility with modern controllers and Steam Input.
* **Applied Solution:**
  1. Replace any custom XInput wrapper with the official, clean Microsoft DirectX 9 library: `xinput1_3.dll` (clean 81 KB build).
  2. This allows Steam Input, Xbox controllers, and DirectInput / PlayStation gamepads to transmit axes natively and without input latency.

### 2.5. Loader Unification (Simultaneous Execution of Shaders and Enhanced Movement)
* **Root Cause:** DLL proxy conflict:
  * Remastered uses **Ultimate ASI Loader** (`dinput8.dll`, 2.1 MB) to load `*.asi` plugins (such as `reshade.asi`).
  * Enhanced Movement originally used a small proprietary loader (`dinput8.dll`, 217 KB) that only loaded libraries from the `plugins\` subdirectory.
  * Installing one mod over the other overwrote `dinput8.dll`, disabling the other mod entirely.
* **Applied Solution:**
  1. Standardize on **Ultimate ASI Loader** as the unified `dinput8.dll` in the game root.
  2. Deploy the movement mod in dual compatible formats:
     * `RE5EnhancedMovement.asi` in root (loaded automatically by Ultimate ASI Loader).
     * `plugins\RE5EnhancedMovement.dll` (retained for backward compatibility).
  3. Deploy `reshade.asi` in the root. Ultimate ASI Loader initializes both mods concurrently in the same process.
  4. In `nativePC_MT\Image\Archive\uWp1f.arc`, merge player locomotion animations without overwriting Remastered HD textures.

---

## 3. Weapon Logic & Tuning: Scoped / Precision Mode vs. Standard Weapons

### 3.1. Diagnosis of the Aiming Conflict
In Resident Evil 5, weapons with optical scopes or precision reticles (Sniper Rifles and Rocket Launchers) switch the camera to a dedicated overlay:
* The **right analog stick** controls crosshair pitch and yaw.
* The **left analog stick** controls Zoom In / Zoom Out exclusively.

In the stock Enhanced Movement mod:
* `PadAxisController123` forced camera angle rotation (`a, b, c, d`) with `g_padLookAngle123`.
* This caused a severe conflict: moving the right stick vertically triggered unintended zoom inputs, and the player moved physically across the ground while aiming.

### 3.2. Exhaustive Weapon Resource ID Mapping

In the Enhanced Movement source code, `current_weapon_resource_raw(actor)` inspects weapon slot `0x0E` (currently held weapon):
```c
static uint32_t current_weapon_resource_raw(void* actor) {
    void* r;
    if (!actor) return 0;
    r = ((GetWeaponResourceFn)(uintptr_t)FN_GET_WEAPON_RESOURCE)((void*)((uintptr_t)actor + 0x21A0u), 0x0E);
    return r ? rd32((uintptr_t)r + 4u) : 0u;
}
```

Weapon ID Reference Table in Resident Evil 5:

| Category | Weapon Name / ARC File | Resource ID (Hex) | Mode Type | Expected Behavior |
|---|---|---|---|---|
| **Sniper Rifle** | S75 Rifle (`uWp05.arc` - `wp_snip`) | `0x105` | Scoped / Sniper | Translation locked, native camera, left stick zoom |
| **Sniper Rifle** | PSG-1 (`uWp1c.arc` - `wp_snip`) | `0x11C` | Scoped / Sniper | Translation locked, native camera, left stick zoom |
| **Sniper Rifle** | Dragunov SVD (`uWp20.arc` - `wp_snip`) | `0x120` | Scoped / Sniper | Translation locked, native camera, left stick zoom |
| **Rocket Launcher** | RPG-7 Standard & Infinite (`uWp0d.arc` - `wp0d`) | `0x10D` | Scoped / Reticle | Translation locked, native camera, left stick zoom |
| **Rocket Launcher** | RPG-7 NVS (Night Vision Scope - Wesker) | `0x135` | Scoped / Reticle | Translation locked, native camera, left stick zoom |
| **Rocket Launcher** | RPG Variant (`uWp38.arc` - `wp0d`) | `0x138` | Scoped / Reticle | Translation locked, native camera, left stick zoom |
| **Rocket Launcher** | RPG-7 Script Model (`uWp44.arc` - `wp_rckt`) | `0x144` | Scoped / Reticle | Translation locked, native camera, left stick zoom |
| **Rocket Launcher** | RPG-7 Special (`uWp4c.arc` - `wp_rckt`) | `0x14C` | Scoped / Reticle | Translation locked, native camera, left stick zoom |
| **Rocket Launcher** | RPG-7 Secondary Variants | `0x183`, `0x18A` | Scoped / Reticle | Translation locked, native camera, left stick zoom |
| **Handgun** | M92F (`uWp1b.arc` / `uWp01.arc`) | `0x11B`, `0x101` | Normal | **Full Free Movement (Enhanced Movement)** |
| **Handgun** | H&K P8 (`uWp10.arc`) | `0x110` | Normal | **Full Free Movement (Enhanced Movement)** |
| **Handgun** | SIG P226 (`uWp11.arc`) | `0x111` | Normal | **Full Free Movement (Enhanced Movement)** |
| **Handgun** | 93R (`uWp14.arc`) | `0x114` | Normal | **Full Free Movement (Enhanced Movement)** |
| **Shotgun** | Ithaca M37 (`uWp13.arc` / `uWp02.arc`) | `0x113` | Normal | **Full Free Movement (Enhanced Movement)** |
| **Shotgun** | M3 (`uWp12.arc`) | `0x112` | Normal | **Full Free Movement (Enhanced Movement)** |
| **Shotgun** | Jail Breaker (`uWp15.arc`) | `0x115` | Normal | **Full Free Movement (Enhanced Movement)** |
| **Shotgun** | Hydra (`uWp1f.arc`) | `0x11F` | Normal | **Full Free Movement (Enhanced Movement)** |
| **Machine Gun** | VZ61 (`uWp0c.arc`) | `0x10C` | Normal | **Full Free Movement (Enhanced Movement)** |
| **Machine Gun** | AK-74 (`uWp0e.arc`) | `0x10E` | Normal | **Full Free Movement (Enhanced Movement)** |
| **Machine Gun** | H&K MP5 (`uWp0f.arc`) | `0x10F` | Normal | **Full Free Movement (Enhanced Movement)** |
| **Machine Gun** | SIG 556 (`uWp21.arc`) | `0x121` | Normal | **Full Free Movement (Enhanced Movement)** |
| **Magnum** | S&W M29 (`uWp16.arc`) | `0x116` | Normal | **Full Free Movement (Enhanced Movement)** |
| **Magnum** | L. Hawk (`uWp17.arc`) | `0x117` | Normal | **Full Free Movement (Enhanced Movement)** |
| **Magnum** | S&W M500 (`uWp19.arc`) | `0x118` | Normal | **Full Free Movement (Enhanced Movement)** |
| **Grenade Launcher** | Grenade Launcher (`uWp09.arc`) | `0x109` | Normal | **Full Free Movement (Enhanced Movement)** |
| **Throwable** | Hand/Incendiary/Flash Grenades & Proximity Mines | `0x106`-`0x108`, `0x10A` | Special | Enhanced Movement grenade throwing system |
| **Eggs** | White/Brown/Gold/Rotten Eggs | `0x136`, `0x13C`-`0x13E` | Special | Mobile eating and throwing mechanics |

---

## 4. Source Code Modifications (`re5_enhanced_movement_v03376135.c`)

### 4.1. Definition of `is_scoped_resource`
Explicit list covering all sniper rifles and all rocket launcher variants:
```c
static int is_scoped_resource(uint32_t r) {
    /* Scoped weapons that enter 'sniper' mode / zoom reticle:
       Sniper Rifles (RFL / RIF):
         - 0x105: S75 Rifle (uWp05: wp_snip)
         - 0x11C: PSG-1 Rifle (uWp1c: wp_snip)
         - 0x120: Dragunov SVD Rifle (uWp20: wp_snip)
       Rocket Launchers (RPG-7):
         - 0x10D: Rocket Launcher (uWp0d: wp0d - standard single-shot & infinite ammo)
         - 0x135: RPG-7 NVS (Night Vision Scope RPG-7)
         - 0x138: Rocket Launcher variant (uWp38: wp0d)
         - 0x144: RPG-7 (uWp44: wp_rckt)
         - 0x14C: RPG-7 Special (uWp4c: wp_rckt)
         - 0x183: Rocket Launcher variant (uWp83: wp_rckt)
         - 0x18A: Rocket Launcher variant (uWp8a: wp_rckt)
       These are the ONLY weapons in RE5 with sniper zoom scope or rocket launcher reticle. */
    return (r == 0x105u || r == 0x11Cu || r == 0x120u ||
            r == 0x10Du || r == 0x135u || r == 0x138u ||
            r == 0x144u || r == 0x14Cu || r == 0x183u || r == 0x18Au);
}
```

### 4.2. Scoped Aim State Detection (`is_scoped_aiming`)
Allows walking while carrying the rifle or rocket launcher, but engages lock the exact moment aim trigger is held or fired:
```c
static int is_scoped_aiming(void* actor) {
    if (!actor) return 0;
    uint32_t res = current_weapon_resource_raw(actor);
    if (!is_scoped_resource(res)) return 0;
    uintptr_t a = (uintptr_t)actor;
    if (g_outerActor == actor && (g_outerKind == ACT_AIM_BEGIN || g_outerKind == ACT_AIM || g_outerKind == ACT_AIM_END || g_outerKind == ACT_FIRE)) return 1;
    if ((rd32(a + OFF_ACTION_FLAGS_2D7C) & 4u) != 0u) return 1;
    if (physical_aim_held(actor)) return 1;
    if (actor == (void*)g_inputActor && g_inputPad) {
        uintptr_t p = (uintptr_t)g_inputPad;
        if (mem_readable(p + PAD_HELD_FLAGS_51C, 4u)) {
            if ((rd32(p + PAD_HELD_FLAGS_51C) & 0xC00u) != 0u) return 1;
        }
    }
    return 0;
}
```

### 4.3. Controller Axis Restoration (`PadAxisController123`)
Prevents analog look angles from being overwritten when aiming scoped weapons:
```c
    if (controller_live123(actor, pad) && !native_melee_active(actor) &&
        !rd32((uintptr_t)actor + OFF_ACTOR_BLOCKED) && !(rd32((uintptr_t)actor + 0x2D8Cu) & 0x500u)) {
        bare = controller_reload123(actor, pad);
        if (!is_scoped_resource(current_weapon_resource_raw(actor))) {
            if (bare || physical_aim_held(actor) || (rd32((uintptr_t)actor + OFF_ACTION_FLAGS_2D7C) & 0xCu)) {
                a = c = g_padLookAngle123; b = d = g_padLookAmount123;
            }
        }
        if (bare) { wrf(pp + PAD_AIM_YAW_DEG, 0.0f); wrf(pp + PAD_YAW_450, 0.0f); }
    }
    orig(pad, actor, a, b, c, d);
```

### 4.4. World Translation Blocking (`apply_translation`)
Cancels any physical translation when a scoped weapon is used:
```c
static int apply_translation(void* actor, uint32_t kind) {
    PLAYER_SCOPE129(actor, 0);
    uint32_t serial, mode; float f, s; int any = 0;
    if (!action_allows_overlay(kind) || !local_actor_ok(actor) || native_melee_active(actor)) return 0;
    serial = g_snapshotSerial;
    if (is_scoped_resource(current_weapon_resource_raw(actor))) return 0;
    ...
```

### 4.5. Animation Overlay Bypass (`run_action`)
When aiming starts (`ACT_AIM_BEGIN`), is sustained (`ACT_AIM`), ends (`ACT_AIM_END`), or fires (`ACT_FIRE`), leg overlays are invalidated and execution passes directly to native game code:
```c
    if (is_scoped_resource(resource)) {
        if (kind == ACT_AIM_BEGIN || kind == ACT_AIM || kind == ACT_AIM_END || kind == ACT_FIRE) {
            if (g_legActor == actor && g_legMode != LEG_NONE) invalidate_leg_overlay(actor);
            g_pendingLegMode = LEG_NONE; g_pendingLegSubmit = 0u; g_overlayDepth = 0u; g_overlayActor = 0;
            g_firePhaseValid = 0u; g_firePhaseActor = 0; g_firePhaseMode = LEG_NONE; g_firePhaseNorm = 0.0f;
            return orig(action);
        }
    }
```

### 4.6. Uncapped Live Diagnostics
In `movement_camera_diagnostics`, unthrottled weapon state change logging was added to `RE5EnhancedMovement.log`:
```c
    res = current_weapon_resource_raw(actor);
    if (res != g_diagResource) {
        char b[128], *bp = b;
        bp = puts1(bp, "WEAPON");
        bp = trace_kv(bp, "resource", res);
        bp = trace_kv(bp, "scoped", (uint32_t)is_scoped_resource(res));
        *bp = 0;
        log_line(b);
        g_diagResource = res;
    }
```

---

## 5. Build and Verification Procedures

### 5.1. Build Environment
* **Compiler:** Zig 0.16.0 (includes Clang and LLD targeting x86 32-bit).
* **Script:** `build.py` with target `x86-windows-gnu`.
* **Build Commands:**
  ```powershell
  # 1. Compile production DLL:
  python build.py --zig "path\to\zig.exe"

  # 2. Compile test harness DLL:
  python build.py --zig "path\to\zig.exe" --tests --output "path\to\harness.dll"
  ```

### 5.2. Automated Validation
A native 32-bit test binary (`test_weapons.exe`) linked against `harness.dll` formally asserts:
```c
assert(Test_ScopedResource(0x105) == 1); // S75 Rifle
assert(Test_ScopedResource(0x11C) == 1); // PSG-1
assert(Test_ScopedResource(0x120) == 1); // Dragunov
assert(Test_ScopedResource(0x10D) == 1); // Rocket Launcher Standard/Infinite
assert(Test_ScopedResource(0x135) == 1); // RPG-7 NVS
assert(Test_ScopedResource(0x138) == 1); // RPG Variant
assert(Test_ScopedResource(0x144) == 1); // Variant wp44
assert(Test_ScopedResource(0x11B) == 0); // M92F Handgun -> Free Movement
assert(Test_ScopedResource(0x113) == 0); // Shotgun -> Free Movement
assert(Test_ScopedResource(0x10C) == 0); // Machine Gun -> Free Movement
assert(Test_ScopedResource(0x116) == 0); // Magnum -> Free Movement
```

---

## 6. Final Mod Package Structure and Deployment

Mod folder name:
`ENHANCED MOVEMENT - Remastered-compatible`

### Required Directory Structure:
```text
ENHANCED MOVEMENT - Remastered-compatible/
├── dinput8.dll                    (Ultimate ASI Loader v4.x or v5.x)
├── RE5EnhancedMovement.asi        (Compiled DLL renamed to .asi)
├── xinput1_3.dll                  (Clean official Microsoft DirectX 9)
├── Launcher.exe                   (Copy of re5dx9.exe patched with LAA 0x0123)
├── re5dx9.exe                     (Game binary patched with LAA 0x0123)
├── RE5Fix.asi                     (Plugin with 3000 ms delay for Enigma DRM)
├── RE5Fix.ini                     (Config with [Remove Colour Filter] Enabled=true)
├── plugins/
│   └── RE5EnhancedMovement.dll   (Same binary for compatibility)
├── nativePC_MT/
│   ├── Image/
│   │   └── Archive/
│   │       ├── uWp*.arc           (Player weapon animation archives)
│   │       └── uWp1f.arc          (Merged archive: movement anims + HD textures)
│   └── pawn/pl/pl00/motion/       (Locomotion LMT files for Chris and Sheva)
├── modinfo.ini                    (Metadata for Fluffy Mod Manager)
├── README_INSTALL.txt             (Default installation instructions)
├── README_INSTALL_ENG.txt         (English instructions)
├── README_INSTALL_ESP.txt         (Spanish instructions)
├── re5_mod_fix_prompt_ENG.md      (English AI Agent Prompt Guide)
└── re5_mod_fix_prompt_ESP.md      (Spanish AI Agent Prompt Guide)
```

### Strict Installation Order in Fluffy Mod Manager:
1. **Step 1:** Activate `Resident Evil 5 Remastered` in Fluffy.
2. **Step 2:** Activate `ENHANCED MOVEMENT - Remastered-compatible` in Fluffy.

*Result:* The second mod provides 4 GB LAA executables with launcher bypass, unified Ultimate ASI Loader, clean inputs, and corrected movement DLL without modifying or overwriting Remastered 4K textures.
