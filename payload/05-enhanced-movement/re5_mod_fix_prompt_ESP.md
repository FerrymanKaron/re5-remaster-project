# GUÍA MAESTRA / PROMPT PARA AGENTE IA: COMPATIBILIDAD TOTAL ENTRE "ENHANCED MOVEMENT" Y "RESIDENT EVIL 5 REMASTERED" (v5.0)

Este documento es una especificación técnica y directiva completa para que un **Agente IA de Programación/Modding** replique, entienda y aplique la solución definitiva para hacer compatibles simultáneamente el mod visual (**Resident Evil 5 Remastered**) y el mod de jugabilidad (**ENHANCED MOVEMENT**) en Resident Evil 5 (PC / Steam 2023+), resolviendo todos los conflictos de memoria, loaders, DRM, mandos, problemas de arranque en monitores de alta frecuencia y mecánicas de apuntado en armas con mira.

---

## 1. Contexto y Objetivos del Proyecto

| Elemento | Detalle |
|---|---|
| **Juego** | Resident Evil 5 (Steam v1.0.0.129 / DX9 / compilación 2023 Enigma DRM) |
| **Ruta del juego** | `N:\steam\steamapps\common\Resident Evil 5` |
| **Mod Visual** | *Resident Evil 5 Remastered* (14 GB texturas 4K, ReShade, ENB, RE5Fix) |
| **Mod de Movimiento** | *ENHANCED MOVEMENT* (Caminar mientras se apunta, dispara, recarga y cura) |
| **Gestor de Mods** | *Fluffy Mod Manager* |
| **Objetivo** | Ejecutar ambos mods en armonía, permitiendo gráficos remasterizados en 4K sin crasheos y movimiento libre fluido en armas normales, mientras se mantiene el apuntado nativo y bloqueo de traslación en armas con mira (Rifles y Lanzacohetes). |

---

## 2. Los Problemas Fundamentales y sus Soluciones Técnicas

### 2.1. Solución al Crasheo "ERR08: Memory overrun" (4K / Texturas HD)
* **Causa raíz:** `re5dx9.exe` es una aplicación de 32 bits compilada originalmente sin la bandera `IMAGE_FILE_LARGE_ADDRESS_AWARE` (LAA). Por defecto, Windows restringe a las aplicaciones de 32 bits un límite de 2 GB de espacio de direcciones virtuales. Al cargar mapas a 4K con las texturas HD de 14 GB de Remastered, el consumo de memoria supera rápidamente los 2 GB, colapsando el motor MT Framework con `ERR08: Memory overrun`.
* **Solución aplicada:**
  1. Modificar la cabecera PE (COFF File Header) en el campo `Characteristics` (offset `PE_HEADER + 0x16`).
  2. Cambiar el valor de `0x0103` a `0x0123` (activando el bit `0x0020 = IMAGE_FILE_LARGE_ADDRESS_AWARE`).
  3. Aplicar este parche tanto a `re5dx9.exe` como a `Launcher.exe`.
  4. Con LAA activo en Windows de 64 bits, el juego tiene acceso completo a 4 GB de memoria virtual, eliminando el error por completo.

### 2.2. Solución al Error de Inicio "res =1 err = 0x0000007e" y Crash por Monitores Modernos (>16 Tasas de Refresco)
* **Origen y Referencia de la Comunidad:**
  * Hilo de Steam Community: [Steam Community RE5 Fix Discussion](https://steamcommunity.com/app/21690/discussions/0/569291779856156022/)
  * Solución documentada en la comunidad:
    > *"Rename 'Launcher.exe' to 'Launcher.bak' and then Rename the 're5dx9' to 'Launcher.exe'.*  
    > *Additional step for if no longer get error text box but game still crashes:*  
    > *I managed to bypass the Enigma detection and get the game's assembly code. It was insanely hard, but I found the problem. It's a stack overflow and a return address overwrite in one of the functions. And you won't believe this, but the funny thing is that the game doesn't expect your primary monitor to have more than 16 refresh rates."*

* **Causas Técnicas en la Versión Limpia ("Vainilla") de Steam:**
  1. **Fallo de Módulo `res =1 err = 0x0000007e`:** En instalaciones limpias bajo Windows 10/11, el ejecutable intermediario de Capcom (`Launcher.exe`) falla al intentar resolver dependencias dinámicas o cargar el proceso secundario, arrojando el error de sistema *"res =1 err = 0x0000007e, the specified module could not be found"*.
  2. **Crash en Ensamblador por >16 Refresh Rates (Stack Overflow):** Al ejecutar el juego principal (`re5dx9.exe`), la función interna del motor MT Framework que consulta las frecuencias de refresco soportadas por el monitor primario a través de DirectX 9 (`EnumAdapterModes`) almacena los resultados en un búfer local estático de longitud fija (16 elementos). En monitores modernos para videojuegos (144Hz, 165Hz, 240Hz, o con tecnologías G-Sync / FreeSync activas), Windows reporta más de 16 frecuencias. Esto ocasiona un desbordamiento de búfer en la pila (stack overflow), sobreescribiendo la dirección de retorno en el stack y provocando que el proceso muera de manera fulminante e instantánea en el arranque sin generar ninguna ventana de error ni log.

* **Archivos Involucrados en el Fix Original:**
  * Localizados en la carpeta de respaldo: `MODS backups\display_fix_extracted` (extraídos de `MODS backups\re5_display_fix_d3d9.zip`):
    * `d3d9.dll` (14,848 bytes - hook interceptor de `EnumAdapterModes`).
    * `d3d9_real.dll` (1,535,608 bytes - biblioteca real de Direct3D 9 de Windows).

* **Estado de este Fix y Relación con la Versión Final del Mod (Nota Vital para el Agente IA):**
  * **Sustitución de Ejecutables (Activa y Obligatoria):**
    El paso de sustituir `Launcher.exe` es parte integral y obligatoria del mod final: se renombró el launcher original defectuoso a `Launcher.bak` y se colocó una copia directa de `re5dx9.exe` parcheado con LAA (Characteristics `0x0123`) nombrada como `Launcher.exe`. Esto garantiza que al dar "Jugar" en Steam, el cliente ejecute directamente el juego real de 4 GB sin el error `0x0000007e`.
  * **¿Por qué el wrapper `d3d9.dll` + `d3d9_real.dll` puede considerarse 'desactualizado' o redundante en el setup final?**
    El fix de visualización de la comunidad (`display_fix_extracted`) fue creado como una solución de emergencia para el juego base sin mods gráficos. Sin embargo, en la suite combinada con **Resident Evil 5 Remastered**, la cadena de renderizado ya cuenta con su propio `d3d9.dll` (wrapper gráfico / ENB de 65,024 bytes), asistido por ReShade (`reshade.asi`), Ultimate ASI Loader (`dinput8.dll`) y `RE5Fix.ini`, los cuales administran la resolución, pantalla completa y frecuencias directamente.  
    Colocar el `d3d9.dll` de 14 KB de `display_fix_extracted` en la raíz sobreescribiría y rompería por completo el pipeline gráfico de Remastered.
  * **Conclusión para la IA:** La otra IA debe conocer este antecedente para entender la arquitectura de los ejecutables del directorio (por qué `Launcher.exe` y `re5dx9.exe` son idénticos y por qué existe `Launcher.bak`), y saber que si alguna vez diagnostica una instalación limpia de Steam que crashea de inmediato en monitores de 144Hz+ sin Remastered, el motivo es este desbordamiento de 16 tasas de refresco en ensamblador.

### 2.3. Solución al Filtro Verdoso / Carga de Shaders (Bypass de Enigma DRM)
* **Causa raíz:** En la actualización de Steam de 2023, Capcom empaquetó el ejecutable con el software de protección Enigma DRM. El plugin `RE5Fix.asi` tradicional intentaba escanear y parchar la instrucción del filtro verdoso apenas iniciaba el juego (a 1 segundo), pero en ese instante el ejecutable aún no estaba descifrado en la memoria RAM, por lo que el escaneo fallaba silenciosamente y el tinte verde permanecía en pantalla.
* **Solución aplicada:**
  1. Configurar `RE5Fix.ini` con:
     ```ini
     [Remove Colour Filter]
     Enabled = true
     ```
  2. Ajustar el tiempo de espera/inyección de memoria a `3000 ms` para garantizar que el descifrado de Enigma haya finalizado.
  3. Al transcurrir los 3 segundos, se desactiva el switch de coloración en memoria en la dirección `0x0047BD08`, logrando que ReShade y Remastered luzcan con sus colores reales y nítidos.

### 2.4. Mando / Gamepad 100% Funcional (Steam Input / Xbox / DualSense)
* **Causa raíz:** El paquete original de Remastered incluía wrappers DLL modificados (`xinput1_3.dll`) que interceptaban indebidamente las señales de entrada de los sticks analógicos, bloqueando la compatibilidad con mandos modernos y Steam Input.
* **Solución aplicada:**
  1. Reemplazar cualquier wrapper modificado de XInput por el archivo oficial, limpio y firmado de Microsoft DirectX 9: `xinput1_3.dll` (versión limpia de 81 KB).
  2. Esto permite que Steam Input, mandos de Xbox y mandos de PlayStation / DirectInput envíen sus ejes de manera nativa y sin retrasos.

### 2.5. Unificación de Loaders (Ejecución Simultánea de Shaders y Movimiento)
* **Causa raíz:** Conflicto de proxy DLL:
  * Remastered utiliza **Ultimate ASI Loader** (`dinput8.dll`, 2.1 MB) para cargar archivos `*.asi` (como `reshade.asi`).
  * Enhanced Movement utilizaba un loader propietario pequeño (`dinput8.dll`, 217 KB) que sólo leía librerías desde la subcarpeta `plugins\`.
  * Instalar un mod sobre el otro sobreescribía `dinput8.dll`, deshabilitando por completo el mod opuesto.
* **Solución aplicada:**
  1. Estandarizar bajo **Ultimate ASI Loader** como el `dinput8.dll` definitivo en la raíz del juego.
  2. Desplegar el mod de movimiento bajo dos formatos equivalentes:
     * `RE5EnhancedMovement.asi` en la raíz (cargado automáticamente por Ultimate ASI Loader).
     * `plugins\RE5EnhancedMovement.dll` (mantenido para retrocompatibilidad).
  3. Desplegar `reshade.asi` en la raíz. De esta manera, Ultimate ASI Loader inicializa ambos mods de forma paralela en el mismo proceso.
  4. En `nativePC_MT\Image\Archive\uWp1f.arc`, fusionar los archivos internos de animación de movimiento del jugador sin sobreescribir las texturas HD de Remastered.

---

## 3. Lógica y Ajuste de Armas: Modo "Sniper / Precisión" vs. Armas Normales

### 3.1. Diagnóstico del Conflicto de Apuntado
En Resident Evil 5, las armas con mira telescópica o retícula de precisión cerrada (Rifles y Lanzacohetes) cambian la cámara a una interfaz dedicada:
* El **stick analógico derecho** controla los ángulos horizontales y verticales de la cruz de la mira.
* El **stick analógico izquierdo** controla exclusivamente el Zoom In / Zoom Out.

En el mod Enhanced Movement original:
* `PadAxisController123` sobreescribía los ángulos de rotación de la cámara (`a, b, c, d`) con `g_padLookAngle123`.
* Esto generaba un conflicto grave: mover verticalmente el stick derecho para apuntar disparaba el zoom involuntario, y el jugador se desplazaba físicamente al intentar apuntar.

### 3.2. Mapeo Exhaustivo de Identificadores de Recursos (IDs)

En el código fuente de Enhanced Movement, la función `current_weapon_resource_raw(actor)` consulta el slot `0x0E` (arma actualmente sostenida en mano):
```c
static uint32_t current_weapon_resource_raw(void* actor) {
    void* r;
    if (!actor) return 0;
    r = ((GetWeaponResourceFn)(uintptr_t)FN_GET_WEAPON_RESOURCE)((void*)((uintptr_t)actor + 0x21A0u), 0x0E);
    return r ? rd32((uintptr_t)r + 4u) : 0u;
}
```

A continuación se detalla la tabla de IDs de armas en Resident Evil 5:

| Categoría | Nombre del Arma / Archivo ARC | ID Recurso (Hex) | Tipo de Modo | Comportamiento Esperado |
|---|---|---|---|---|
| **Rifle Sniper** | S75 Rifle (`uWp05.arc` - `wp_snip`) | `0x105` | Scoped / Sniper | Bloqueo de traslación, cámara nativa, zoom en stick izq. |
| **Rifle Sniper** | PSG-1 (`uWp1c.arc` - `wp_snip`) | `0x11C` | Scoped / Sniper | Bloqueo de traslación, cámara nativa, zoom en stick izq. |
| **Rifle Sniper** | Dragunov SVD (`uWp20.arc` - `wp_snip`) | `0x120` | Scoped / Sniper | Bloqueo de traslación, cámara nativa, zoom en stick izq. |
| **Lanzacohetes** | RPG-7 Estándar e Infinito (`uWp0d.arc` - `wp0d`) | `0x10D` | Scoped / Retícula | Bloqueo de traslación, cámara nativa, zoom en stick izq. |
| **Lanzacohetes** | RPG-7 NVS (Visor Nocturno - Wesker) | `0x135` | Scoped / Retícula | Bloqueo de traslación, cámara nativa, zoom en stick izq. |
| **Lanzacohetes** | Variante RPG (`uWp38.arc` - `wp0d`) | `0x138` | Scoped / Retícula | Bloqueo de traslación, cámara nativa, zoom en stick izq. |
| **Lanzacohetes** | Modelo RPG-7 script (`uWp44.arc` - `wp_rckt`)| `0x144` | Scoped / Retícula | Bloqueo de traslación, cámara nativa, zoom en stick izq. |
| **Lanzacohetes** | RPG-7 Especial (`uWp4c.arc` - `wp_rckt`)| `0x14C` | Scoped / Retícula | Bloqueo de traslación, cámara nativa, zoom en stick izq. |
| **Lanzacohetes** | RPG-7 Variantes secundarias | `0x183`, `0x18A` | Scoped / Retícula | Bloqueo de traslación, cámara nativa, zoom en stick izq. |
| **Pistola** | M92F (`uWp1b.arc` / `uWp01.arc`) | `0x11B`, `0x101` | Normal | **Movimiento Libre Total (Enhanced Movement)** |
| **Pistola** | H&K P8 (`uWp10.arc`) | `0x110` | Normal | **Movimiento Libre Total (Enhanced Movement)** |
| **Pistola** | SIG P226 (`uWp11.arc`) | `0x111` | Normal | **Movimiento Libre Total (Enhanced Movement)** |
| **Pistola** | 93R (`uWp14.arc`) | `0x114` | Normal | **Movimiento Libre Total (Enhanced Movement)** |
| **Escopeta** | Ithaca M37 (`uWp13.arc` / `uWp02.arc`) | `0x113` | Normal | **Movimiento Libre Total (Enhanced Movement)** |
| **Escopeta** | M3 (`uWp12.arc`) | `0x112` | Normal | **Movimiento Libre Total (Enhanced Movement)** |
| **Escopeta** | Jail Breaker (`uWp15.arc`) | `0x115` | Normal | **Movimiento Libre Total (Enhanced Movement)** |
| **Escopeta** | Hydra (`uWp1f.arc`) | `0x11F` | Normal | **Movimiento Libre Total (Enhanced Movement)** |
| **Ametralladora** | VZ61 (`uWp0c.arc`) | `0x10C` | Normal | **Movimiento Libre Total (Enhanced Movement)** |
| **Ametralladora** | AK-74 (`uWp0e.arc`) | `0x10E` | Normal | **Movimiento Libre Total (Enhanced Movement)** |
| **Ametralladora** | H&K MP5 (`uWp0f.arc`) | `0x10F` | Normal | **Movimiento Libre Total (Enhanced Movement)** |
| **Ametralladora** | SIG 556 (`uWp21.arc`) | `0x121` | Normal | **Movimiento Libre Total (Enhanced Movement)** |
| **Mágnum** | S&W M29 (`uWp16.arc`) | `0x116` | Normal | **Movimiento Libre Total (Enhanced Movement)** |
| **Mágnum** | L. Hawk (`uWp17.arc`) | `0x117` | Normal | **Movimiento Libre Total (Enhanced Movement)** |
| **Mágnum** | S&W M500 (`uWp19.arc`) | `0x118` | Normal | **Movimiento Libre Total (Enhanced Movement)** |
| **Lanzagranadas** | Grenade Launcher (`uWp09.arc`) | `0x109` | Normal | **Movimiento Libre Total (Enhanced Movement)** |
| **Arrojadizos** | Granadas mano/inc/flash/minas | `0x106`-`0x108`, `0x10A` | Especial | Sistema de granadas de Enhanced Movement |
| **Huevos** | Huevos blanco/marrón/oro/podrido | `0x136`, `0x13C`-`0x13E` | Especial | Curación y lanzamiento en movimiento |

---

## 4. Modificaciones al Código Fuente (`re5_enhanced_movement_v03376135.c`)

### 4.1. Definición Exacta de `is_scoped_resource`
Se implementó una lista explícita que cubre todos los rifles sniper y todas las variantes del lanzacohetes:
```c
static int is_scoped_resource(uint32_t r) {
    /* Scoped weapons that enter 'sniper' mode / zoom reticle:
       Sniper Rifles (RFL / RIF):
         - 0x105: S75 Rifle (uWp05: wp_snip)
         - 0x11C: PSG-1 Rifle (uWp1c: wp_snip)
         - 0x120: Dragunov SVD Rifle (uWp20: wp_snip)
       Rocket Launchers (Lanza Cohetes / RPG-7):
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

### 4.2. Detección de Estado de Apuntado Activo (`is_scoped_aiming`)
Permite al jugador caminar libremente mientras transporta el rifle o lanzacohetes, pero activa el bloqueo en el instante en que presiona el gatillo de apuntar o dispara:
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

### 4.3. Restauración de Ejes del Mando (`PadAxisController123`)
Evita la sobreescritura de los ejes de mirada analógicos cuando se apunta con armas scoped:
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

### 4.4. Bloqueo de Movimiento / Desplazamiento (`apply_translation`)
Cancela cualquier traslación física en coordenadas mundiales si el arma es scoped:
```c
static int apply_translation(void* actor, uint32_t kind) {
    PLAYER_SCOPE129(actor, 0);
    uint32_t serial, mode; float f, s; int any = 0;
    if (!action_allows_overlay(kind) || !local_actor_ok(actor) || native_melee_active(actor)) return 0;
    serial = g_snapshotSerial;
    if (is_scoped_resource(current_weapon_resource_raw(actor))) return 0;
    ...
```

### 4.5. Omisión de Overlays de Animación (`run_action`)
Al iniciar el apuntado (`ACT_AIM_BEGIN`), mantenerlo (`ACT_AIM`), terminarlo (`ACT_AIM_END`) o disparar (`ACT_FIRE`), se invalida cualquier capa de animación de piernas y se pasa el control directo a la función nativa original del motor:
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

### 4.6. Diagnóstico en Vivo sin Límites
En `movement_camera_diagnostics`, se incorporó un registro independiente del límite de 2048 líneas para capturar inmediatamente cualquier cambio de arma en `RE5EnhancedMovement.log`:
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

## 5. Procedimiento de Compilación y Verificación

### 5.1. Entorno de Compilación
* **Compilador:** Zig 0.16.0 (incluye Clang y LLD para arquitectura x86 32-bit).
* **Script:** `build.py` con target `x86-windows-gnu`.
* **Comandos de compilación:**
  ```powershell
  # 1. Compilar DLL de producción:
  python build.py --zig "path\to\zig.exe"

  # 2. Compilar DLL de arnés de pruebas unitarias:
  python build.py --zig "path\to\zig.exe" --tests --output "path\to\harness.dll"
  ```

### 5.2. Validación Automatizada
Se compila un ejecutable nativo de 32 bits (`test_weapons.exe`) vinculado a `harness.dll` para comprobar formalmente:
```c
assert(Test_ScopedResource(0x105) == 1); // S75 Rifle
assert(Test_ScopedResource(0x11C) == 1); // PSG-1
assert(Test_ScopedResource(0x120) == 1); // Dragunov
assert(Test_ScopedResource(0x10D) == 1); // Rocket Launcher Estándar/Infinito
assert(Test_ScopedResource(0x135) == 1); // RPG-7 NVS
assert(Test_ScopedResource(0x138) == 1); // Variante RPG
assert(Test_ScopedResource(0x144) == 1); // Variante wp44
assert(Test_ScopedResource(0x11B) == 0); // M92F Pistola -> Libre
assert(Test_ScopedResource(0x113) == 0); // Escopeta -> Libre
assert(Test_ScopedResource(0x10C) == 0); // Ametralladora -> Libre
assert(Test_ScopedResource(0x116) == 0); // Mágnum -> Libre
```

---

## 6. Estructura Final del Paquete y Despliegue

La carpeta del mod modificado se denomina:
`ENHANCED MOVEMENT - Remastered-compatible`

### Estructura de archivos requerida:
```text
ENHANCED MOVEMENT - Remastered-compatible/
├── dinput8.dll                    (Ultimate ASI Loader v4.x o v5.x)
├── RE5EnhancedMovement.asi        (DLL compilada renombrada a .asi)
├── xinput1_3.dll                  (Limpia oficial de Microsoft DirectX 9)
├── Launcher.exe                   (Copia de re5dx9.exe parcheada con LAA 0x0123)
├── re5dx9.exe                     (Ejecutable parcheado con LAA 0x0123)
├── RE5Fix.asi                     (Plugin con retardo de 3000 ms para Enigma DRM)
├── RE5Fix.ini                     (Configuración con [Remove Colour Filter] Enabled=true)
├── plugins/
│   └── RE5EnhancedMovement.dll   (Mismo binario para compatibilidad)
├── nativePC_MT/
│   ├── Image/
│   │   └── Archive/
│   │       ├── uWp*.arc           (Archivos de animación de armas del jugador)
│   │       └── uWp1f.arc          (Archivo fusionado: animaciones de mov. + texturas HD)
│   └── pawn/pl/pl00/motion/       (Archivos LMT de locomoción de Chris y Sheva)
├── modinfo.ini                    (Metadatos para Fluffy Mod Manager)
└── README_INSTALL.txt             (Instrucciones de instalación y controles)
```

### Orden de Instalación Estricto en Fluffy Mod Manager:
1. **1er Paso:** Activar `Resident Evil 5 Remastered` en Fluffy.
2. **2do Paso:** Activar `ENHANCED MOVEMENT - Remastered-compatible` en Fluffy.

*Resultado:* El segundo mod provee los ejecutables LAA de 4 GB con bypass del launcher, el Ultimate ASI Loader unificado, los controles limpios y la DLL corregida de movimiento sin romper ni sobreescribir las texturas HD de Remastered.
