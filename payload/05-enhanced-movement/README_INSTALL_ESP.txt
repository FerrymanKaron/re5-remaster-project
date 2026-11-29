================================================================================
ENHANCED MOVEMENT - Remastered Compatible Setup (v5.0 Final All-in-One Fix)
Resident Evil 5 PC (Steam)
================================================================================

RESUMEN DE SOLUCIONES Y MEJORAS EN ESTA VERSION (v5.0):

1. SOLUCION AL ERROR "ERR08: Memory overrun" (A 4K / Altas Resoluciones):
   - Causa del problema: En ejecutables de 32 bits sin la bandera LARGE_ADDRESS_AWARE (LAA),
     Windows limita el espacio de memoria virtual a solo 2 GB. Al jugar a 4K con las texturas
     HD de 14 GB de Remastered, al cargar cualquier mapa el juego requeria >2 GB de memoria,
     provocando el colapso inmediato del motor MT Framework con "ERR08: Memory overrun".
   - Solucion implementada: Se parcharon las cabeceras PE de "Launcher.exe" y "re5dx9.exe"
     con la bandera LAA (Characteristics 0x0123), otorgando acceso completo a 4 GB de memoria
     virtual. Ahora el juego carga mapas a 4K sin ningun tipo de crasheo.

2. SOLUCION AL ERROR "res =1 err = 0x0000007e" Y CRASH POR MONITORES MODERNOS (>16 REFRESH RATES):
   - Causa del problema en la instalacion limpia de Steam:
     1) El ejecutable intermedio original de Capcom ("Launcher.exe") falla al invocar dependencias
        en Windows 10/11 mostrando "res =1 err = 0x0000007e, the specified module could not be found".
     2) Al iniciar el juego, el motor MT Framework en DX9 contiene un fallo en ensamblador: la funcion
        que enumera las tasas de refresco del monitor primario usa un buffer estatico de solo 16 modos.
        En monitores modernos (144Hz, 165Hz, 240Hz o con G-Sync/FreeSync habilitado) existen mas de 16
        frecuencias, lo que genera un desbordamiento de pila (stack overflow) y sobreescritura de la
        direccion de retorno, crasheando el juego de inmediato sin ventana de error.
   - Solucion implementada:
     * Se renombro el launcher original a "Launcher.bak" y se coloco una copia de "re5dx9.exe"
       (parcheado con LAA) renombrada a "Launcher.exe". Steam ahora abre directamente el juego real.
     * En la version final con Remastered, la gestion de resolucion y DirectX integrada previene este
       cuelgue. Los archivos del fix de la comunidad ("MODS backups\display_fix_extracted": d3d9.dll y
       d3d9_real.dll) se mantienen como referencia para instalaciones limpias de Steam sin mods.

3. SOLUCION AL FILTRO VERDOSO / CARGA COMPLETA DE SHADERS:
   - Causa del problema: El ejecutable de Steam 2023 esta empaquetado/cifrado por Enigma DRM.
     El plugin RE5Fix original intentaba escanear y parchar el filtro verdoso apenas iniciaba el
     proceso (a 1 segundo), antes de que el ejecutable estuviera desencriptado en memoria,
     fallando silenciosamente y dejando activo el filtro verde.
   - Solucion implementada: Se integro "RE5Fix.asi" con temporizador adaptado (3000 ms) para
     esperar el desempaquetado de memoria, activando en "RE5Fix.ini":
     [Remove Colour Filter] Enabled = true.
     Al comenzar el juego, el switch de coloracion en memoria (0x0047BD08) se desactiva
     automaticamente, permitiendo que ReShade y Remastered luzcan limpios, nitidos y sin tinte verde.

4. MANDO / CONTROLLER 100% FUNCIONAL (STEAM INPUT / XBOX / PLAYSTATION):
   - Incluye el "xinput1_3.dll" oficial y limpio de Microsoft DirectX 9 en la raiz, evitando
     que las entradas del mando sean interceptadas o bloqueadas. Los mandos funcionan de
     forma nativa y fluida.

5. MOTOR DE MOVIMIENTO Y SHADERS SIMULTANEOS:
   - "RE5EnhancedMovement.asi" y "reshade.asi" se ejecutan simultaneamente bajo
     Ultimate ASI Loader ("dinput8.dll"). Puedes apuntar, disparar, curarte y recargar
     en movimiento, mientras disfrutas de todas las mejoras visuales.

6. CONTROL DE APUNTADO PRECISO EN ARMAS CON MIRA (RIFLES Y LANZACOHETES):
   - Al apuntar con armas con mira telescópica (Rifles S75, Dragunov, PSG-1 y Lanzacohetes),
     el mod conmuta automáticamente al comportamiento nativo/vainilla del juego:
     * El movimiento de piernas se bloquea mientras se apunta para máxima precisión y estabilidad.
     * El stick analógico derecho controla plenamente la cámara de la mira (tanto horizontal como verticalmente).
     * El stick analógico izquierdo se utiliza exclusivamente para el zoom in/out (comportamiento original).
   - Con todas las demás armas (pistolas, escopetas, ametralladoras, mágnums, granadas, huevos, sprays),
     se mantiene el movimiento libre completo al apuntar, disparar, recargar y curarse.

--------------------------------------------------------------------------------
ORDEN DE INSTALACION EN FLUFFY MOD MANAGER:
--------------------------------------------------------------------------------
   1er Paso: Activar "Resident Evil 5 Remastered"
   2do Paso: Activar "ENHANCED MOVEMENT (Remastered Compatible)"

   * Fluffy aplicara los ejecutables LAA de 4GB, el corrector de filtro verde RE5Fix.asi,
     el XInput oficial y las animaciones de movimiento sin alterar las texturas de Remastered.

--------------------------------------------------------------------------------
CONTROLES EN JUEGO:
--------------------------------------------------------------------------------
- Movimiento: Apunta, dispara, recarga y curate mientras caminas normalmente.
- Rifles y Lanzacohetes: Movimiento bloqueado al apuntar; stick derecho apunta en ambos ejes y stick izquierdo hace zoom.
- ReShade:
  * Tecla F9 / Scroll Lock: Alternar efectos de ReShade on/off.
  * Tecla Inicio (Home): Abrir menu de configuracion de ReShade.
- Mando: Totalmente compatible mediante Steam Input o mando nativo DirectInput/XInput.
================================================================================
