# Codex conversation

## User

what improvements could we apply?

## Assistant

I’ll look through the game, recent changes, and tests to identify improvements worth prioritizing.

## Activity

    $ pwd; git status --short --branch; ls -la; git log -8 --oneline; rg --files -g 'AGENTS.md' -g 'README*' -g '*.md' | head -100
    /home/lucho/projects/luuchorocha/the-last-frequency
    ## main...origin/main [ahead 1]
     M README.md
    total 184
    drwxrwxr-x 21 lucho lucho  4096 Dec 18 21:58 .
    drwxrwxr-x 17 lucho lucho  4096 Dec 17 22:46 ..
    dr-xr-xr-x  2 lucho lucho    40 Dec 18 21:58 .agents
    dr-xr-xr-x  2 lucho lucho    40 Dec 18 21:58 .aws
    dr-xr-xr-x  2 lucho lucho    40 Dec 18 21:58 .codex
    drwxrwxr-x  8 lucho lucho  4096 Dec 18 19:49 .git
    drwxrwxr-x  3 lucho lucho  4096 Dec 17 11:04 .github
    -rw-rw-r--  1 lucho lucho   312 Dec 17 23:23 .gitignore
    drwxrwxr-x  6 lucho lucho  4096 Dec 18 20:06 .godot
    -rw-rw-r--  1 lucho lucho 23135 Dec 16 18:20 PERFORMANCE_OPTIMIZATION_PLAN.md
    -rw-rw-r--  1 lucho lucho  9621 Dec 18 20:06 README.md
    -rw-rw-r--  1 lucho lucho 35165 Dec 17 10:29 STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md
    -rw-rw-r--  1 lucho lucho  8273 Dec 18 18:43 VOICES.md
    drwxrwxr-x  3 lucho lucho  4096 Dec 17 23:18 android
    drwxrwxr-x  6 lucho lucho  4096 Dec 17 23:07 assets
    -rwxrwxr-x  1 lucho lucho  1716 Dec 18 19:45 build.sh
    drwxrwxr-x  3 lucho lucho  4096 Dec 18 20:06 dist
    drwxrwxr-x  2 lucho lucho  4096 Dec 17 09:38 docs
    -rw-------  1 lucho lucho 11505 Dec 18 20:06 export_presets.cfg
    drwxrwxr-x  2 lucho lucho  4096 Dec 15 15:57 fonts
    drwxrwxr-x  2 lucho lucho  4096 Dec 18 19:03 materials
    -rw-rw-r--  1 lucho lucho  5844 Dec 17 23:43 project.godot
    drwxrwxr-x  3 lucho lucho  4096 Dec 15 16:44 resources
    drwxrwxr-x  9 lucho lucho  4096 Dec 15 18:53 scenes
    drwxrwxr-x  7 lucho lucho  4096 Dec 18 19:31 scripts
    drwxrwxr-x  2 lucho lucho  4096 Dec 18 19:29 shaders
    drwxrwxr-x  3 lucho lucho  4096 Dec 17 11:04 site
    drwxrwxr-x  2 lucho lucho  4096 Dec 18 19:34 tests
    drwxrwxr-x  2 lucho lucho  4096 Dec 18 19:45 tools
    8a0d033 Add build script
    8f31b79 Add ambient sounds and foot steps
    2f574ec Wait for Godot's audio mixer before ending fixed-FPS tests
    3c5965e Rebuild the house and yard as one walkable level
    6655910 Add resolution probe and benchmark profiling flags
    635fd21 Restore VRAM compression on 3D textures
    75de104 Add new textures
    53f7ea9 Update .gitignore
    docs/CHAPTER1_NARRATIVE_PLAN.md
    docs/CHAPTER1_IMPLEMENTATION.md
    docs/CHAPTER1_PROGRESS.md
    README.md
    STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md
    VOICES.md
    PERFORMANCE_OPTIMIZATION_PLAN.md
    ✓ • 0ms

## Activity

    • Started `/root/gameplay`

## Activity

    • Started `/root/technical`

## Activity

    $ cat README.md; git diff -- README.md; ls -l tests; find scripts -name "*.gd" | xargs wc -l | sort -rn | head -60; ls tools; which godot
    # The Last Frequency — Prototype 0.1
    
    A first-person horror prototype built with Godot 4 and GDScript. The graphics use native primitives and generated tileable textures; no downloaded assets or addons are required.
    
    ## Run
    1. Install Godot 4.x (validated with Godot 4.8-stable).
    2. Import `project.godot` from the Godot Project Manager.
    3. Press F6/F5 or the Play button.
    
    ## Build
    Install the Godot 4.8 editor and matching export templates. Run the Bash
    script with one or more platform flags, or use `--all` for all three.
    
    ```sh
    ./build.sh --linux
    ./build.sh --windows --linux
    ./build.sh --android --debug
    ./build.sh --all
    ```
    
    Release builds go to `dist/`. Add `--debug` to write to `dist/debug/` instead.
    The outputs are `the-last-frequency.exe` and `the-last-frequency.x86_64`
    for x86-64 desktops and `the-last-frequency.apk` for ARM64 Android.
    Set `GODOT` to the editor executable if it isn't called `godot`.
    
    On first use, the script copies `tools/export_presets.cfg.example` to
    `export_presets.cfg` if missing. Existing presets are preserved. Keep the
    preset names `Windows Desktop`, `Linux` and `Android` when customizing them.
    
    For Android, configure the Java and Android SDK paths in Godot's editor
    settings. The script installs the Gradle build template if `android/build/`
    is missing. Use `--android --debug` to test before setting up release signing.
    
    If Godot 4.8 logs `EditorSettings not instantiated yet` for
    `export/android/shutdown_adb_on_exit` after a successful export, clear
    **Runnable** in **Project → Export → Android**. This avoids a
    [Godot shutdown issue](https://github.com/godotengine/godot/issues/126006).
    The sample presets already leave it off. Enable it again if you need
    one-click deployment to an Android device from the editor.
    
    ## Episode 1 audio
    Godot plays the included voice clips offline. See the [voice guide](VOICES.md)
    for the Spanish script, Qwen3-TTS Studio profiles and audio settings.
    The [episode checklist](docs/CHAPTER1_PROGRESS.md) tracks remaining playtests.
    
    The storm starts on arrival. Open the front door to hear the yard from the
    entry, then approach either window to hear individual raindrops. Rain and
    footsteps soften during speech. Turning off camera motion also dims lightning.
    The original weather and footstep samples ship in `assets/audio/storm/`.
    To regenerate them, run `python3 tools/generate_storm_audio.py` with NumPy,
    SciPy and SoundFile installed, then let Godot reimport the audio.
    
    ## Validation
    Run the episode, controls and graphics checks with Godot 4.8. The intro test uses real time to keep the video and voice in sync.
    
    ```sh
    godot --headless --path . -s res://tests/intro_voice_check.gd
    godot --headless --path . --fixed-fps 60 -s res://tests/arrival_check.gd
    godot --headless --path . --fixed-fps 60 -s res://tests/storm_check.gd
    godot --headless --path . --fixed-fps 60 -s res://tests/house_check.gd
    godot --headless --path . --fixed-fps 60 -s res://tests/chapter_one_check.gd
    godot --headless --path . --fixed-fps 60 -s res://tests/ux_regressions_check.gd
    godot --headless --path . --fixed-fps 60 -s res://tests/reveal_check.gd
    godot --headless --path . --fixed-fps 60 -s res://tests/graphics_check.gd
    ```
    
    ## Android release signing
    The Android export preset is local (`export_presets.cfg` is gitignored). Generate
    a release keystore once with Java's `keytool`; it prompts for passwords locally:
    
    ```sh
    mkdir -p android
    keytool -genkeypair -v -keystore android/release.keystore -alias upload \
      -keyalg RSA -keysize 2048 -validity 10000
    ```
    
    When prompted for the key password, press Enter to use the same password as the
    keystore.
    
    In Godot's **Project → Export → Android** preset, set the **Release** keystore
    to `res://android/release.keystore`, **User** to `upload`, and enter the
    keystore password in the editor. Keep the keystore and export preset out of Git;
    back up the keystore and password securely because future app updates must use
    the same signing key.
    
    For visual review, run the fixed camera capture harness on a machine with a
    desktop display and GPU. It saves lamp, window, corridor and flashlight views
    for Low, Medium and High to `user://captures` by default:
    
    ```sh
    godot --path . --resolution 1280x720 -s res://tools/capture_graphics.gd
    ```
    
    Each pose is captured with the flashlight off and on. Use separate output folders for the default unpowered interior, `--powered`, `--arrival` and `--arrival --powered`. The last two show the porch before and after the fuse box repair.
    
    Optional capture arguments go after `--`, for example
    `--out=user://captures --presets=medium --width=1920 --height=1080`.
    
    ## Landing page (GitHub Pages)
    The promotional landing page lives in `site/` and is deployed by
    `.github/workflows/pages.yml` to
    <https://luuchorocha.github.io/the-last-frequency/> on every push to `main`.
    Validate and preview it locally with:
    
    ```sh
    node --test tests/landing_page_check.mjs
    python3 -m http.server 8000 --directory site
    ```
    
    Open <http://localhost:8000>.
    
    One-time repository setup on GitHub:
    - In **Settings → Pages**, set **Build and deployment → Source** to **GitHub Actions**.
    - In **Settings → Environments → `github-pages`**, ensure **Deployment branches and tags** allows `main` (or **All branches** if you want to deploy manually from other branches).
    
    To run the deployment manually from GitHub Actions web:
    1. Open **Actions → Deploy landing page to GitHub Pages → Run workflow**.
    2. Choose the branch containing `.github/workflows/pages.yml` under **Use workflow from**, or keep `main` selected and pass a branch, tag, or commit SHA in **`ref`**.
    3. Optionally check **`validate_only`** to run `tests/landing_page_check.mjs` without deploying to GitHub Pages.
    
    ## Controls
    Menu (mouse or keyboard):
    - Jugar: start the game
    - Configuración: brightness, resolution and fullscreen settings
    - Volver: back to the main menu
    
    In game:
    - Opening cinematic: Esc, Space, Enter or click to skip
    - WASD: move
    - Mouse: look
    - Shift: run
    - F: toggle flashlight
    - Space or Enter: skip the radio close-up
    - Configuración → Movimiento de cámara: disable bob, roll and sprint FOV changes
    - E: interact with the object shown in the contextual prompt or open and close the front door from either side
    - Esc: pause menu (Continuar, Menú principal, Salir)
    - F11: toggle fullscreen
    
    ## Structure
    ```
    scenes/
      menu/          main menu, configuration and pause screens
      main/          level composition: room, props and player
      player/        reusable first-person player rig
      interactables/ reusable interactables (radio)
      environment/   room shell, furniture, lighting and exterior scenes
      fx/            world post-processing layer
    scripts/
      menu/          main menu logic, pause menu
      player/        player controller, camera, flashlight and HUD
      interactables/ Interactable contract base class + radio
      graphics/      graphics quality profiles and runtime application
      world/         code-built room shell and metre-scaled UV meshes
      settings.gd    persisted video and graphics settings
    materials/       shared PBR material library
    assets/textures/ generated albedo, roughness and normal maps
    shaders/         restrained screen-space finish
    tools/           texture generation and visual capture tools
    tests/           gameplay/settings, graphics and landing page checks
    site/            promotional landing page deployed to GitHub Pages
    ```
    
    ## Prototype scope
    - Main menu with Jugar/Configuración and a configuration screen for global
      brightness, window resolution, 3D render scale, graphics quality and
      fullscreen (persisted to `user://settings.cfg`), plus an F11 fullscreen hotkey
    - Desktop Forward+ rendering with a 1280x720 UI reference canvas. At the
      default 100% scale, 3D follows the actual window render target on resize and
      fullscreen; optional 75% and 50% scales are explicit performance choices.
    - Low, Medium and High graphics profiles. They scale shadow-map budget,
      antialiasing, anisotropic filtering, SSAO, glow, reflection probes,
      volumetric fog and film grain independently of the window resolution.
    - Pause menu on Esc: Continuar, Menú principal (back to the boot menu) and
      Salir; the world freezes while it is open
    - Walk between the yard and house without loading or resetting the chapter
    - Rain on both windows, distant thunder after lightning, occasional indoor
      creaks and footsteps on wood, wet stone and earth
    - Explorable 6 × 4.5 m entry room, gallery, kitchen, study and hidden stairwell
    - Modular FPS controller: WASD, sprint, mouse look, gravity, collision,
      normalized diagonals, independent yaw/pitch
    - Flashlight and camera interaction ray with a contextual prompt
    - Interaction contract `interact(actor)` — the player never couples to
      concrete interactable classes
    - Fuse gated story: restore power, hear the hidden radio's first warning,
      read one research notebook, tune to 88.7 MHz, then inspect the family photo
    - Textured plaster, wood, metal and fabric materials with generated albedo,
      roughness and normal maps, plus room trim, a covered porch and a fenced yard surrounded by pine trees
    - Warm ceiling practical, cool moonlight through the window, a corridor fill
      light and a shaped player flashlight, with configurable shadows and
      atmospheric effects
    - AgX tone mapping, depth and volumetric fog, restrained glow, and a subtle
      vignette/grain layer drawn below the HUD
    
    ## Next milestones
    1. Add dial-dependent radio interference.
    2. Add inventory and objective tracking.
    3. Add a simple enemy state machine and a short playable chapter.
    
    This is a prototype, not a finished art pass.
    diff --git a/README.md b/README.md
    index dc15ba8..4d86df9 100644
    --- a/README.md
    +++ b/README.md
    @@ -31,6 +31,13 @@ For Android, configure the Java and Android SDK paths in Godot's editor
     settings. The script installs the Gradle build template if `android/build/`
     is missing. Use `--android --debug` to test before setting up release signing.
    
    +If Godot 4.8 logs `EditorSettings not instantiated yet` for
    +`export/android/shutdown_adb_on_exit` after a successful export, clear
    +**Runnable** in **Project → Export → Android**. This avoids a
    +[Godot shutdown issue](https://github.com/godotengine/godot/issues/126006).
    +The sample presets already leave it off. Enable it again if you need
    +one-click deployment to an Android device from the editor.
    +
     ## Episode 1 audio
     Godot plays the included voice clips offline. See the [voice guide](VOICES.md)
     for the Spanish script, Qwen3-TTS Studio profiles and audio settings.
    total 168
    -rw-rw-r-- 1 lucho lucho  6954 Dec 18 19:31 arrival_check.gd
    -rw-rw-r-- 1 lucho lucho    20 Dec 18 18:43 arrival_check.gd.uid
    -rw-rw-r-- 1 lucho lucho  4706 Dec 18 19:31 chapter_one_check.gd
    -rw-r--r-- 1 lucho lucho    20 Dec 15 16:47 chapter_one_check.gd.uid
    -rw-rw-r-- 1 lucho lucho 28510 Dec 18 19:31 graphics_check.gd
    -rw-rw-r-- 1 lucho lucho    20 Dec 15 15:03 graphics_check.gd.uid
    -rw-rw-r-- 1 lucho lucho  4859 Dec 18 19:31 house_check.gd
    -rw-rw-r-- 1 lucho lucho    20 Dec 18 18:43 house_check.gd.uid
    -rw-rw-r-- 1 lucho lucho  1329 Dec 18 19:31 intro_voice_check.gd
    -rw-r--r-- 1 lucho lucho    19 Dec 17 17:17 intro_voice_check.gd.uid
    -rw-rw-r-- 1 lucho lucho 13546 Dec 17 17:59 landing_page_check.mjs
    -rw-rw-r-- 1 lucho lucho 40771 Dec 15 15:03 phase1_check.gd
    -rw-rw-r-- 1 lucho lucho    20 Dec 15 10:55 phase1_check.gd.uid
    -rw-rw-r-- 1 lucho lucho  2193 Dec 18 19:31 reveal_check.gd
    -rw-r--r-- 1 lucho lucho    20 Dec 17 10:18 reveal_check.gd.uid
    -rw-rw-r-- 1 lucho lucho  5675 Dec 18 19:36 storm_check.gd
    -rw-r--r-- 1 lucho lucho    20 Dec 18 19:34 storm_check.gd.uid
    -rw-rw-r-- 1 lucho lucho  5467 Dec 18 19:36 ux_regressions_check.gd
    -rw-r--r-- 1 lucho lucho    20 Dec 15 16:58 ux_regressions_check.gd.uid
      3237 total
      1000 scripts/world/chapter_one.gd
       294 scripts/world/arrival.gd
       199 scripts/settings.gd
       188 scripts/world/room.gd
       154 scripts/menu/pause_menu.gd
       142 scripts/world/storm.gd
       124 scripts/player/player_controller.gd
       120 scripts/player/hud.gd
       111 scripts/graphics/graphics.gd
        99 scripts/menu/main_menu.gd
        94 scripts/interactables/radio.gd
        83 scripts/graphics/quality_profiles.gd
        71 scripts/world/uv_mesh_factory.gd
        67 scripts/world/mesh_batcher.gd
        66 scripts/menu/intro_cinematic.gd
        62 scripts/player/player_camera.gd
        59 scripts/player/flashlight.gd
        54 scripts/scene_transition.gd
        52 scripts/world/footsteps.gd
        44 scripts/world/front_door.gd
        39 scripts/graphics/post_fx.gd
        31 scripts/world/uv_box_auto.gd
        31 scripts/world/house_layout.gd
        19 scripts/audio_teardown.gd
        14 scripts/interactables/interactable.gd
        11 scripts/interactables/radio_transmission.gd
         9 scripts/world/chapter_prop.gd
    benchmark_perf.gd
    benchmark_perf.gd.uid
    capture_graphics.gd
    capture_graphics.gd.uid
    export_presets.cfg.example
    generate_graphics_assets.py
    generate_storm_audio.py
    graphics_poses.gd
    graphics_poses.gd.uid
    resolution_probe.gd
    resolution_probe.gd.uid
    /home/lucho/.local/bin/godot
    ✓ • 0ms

## Activity

    $ cat docs/CHAPTER1_PROGRESS.md; cat scripts/world/chapter_one.gd | head -455
    # Episodio 1 — La casa todavía escucha
    
    Seguimiento de las cinco mejoras propuestas para el prototipo. Las casillas reflejan el avance del rediseño. La [implementación actual](CHAPTER1_IMPLEMENTATION.md) ya incluye el fusible, el dial, la foto y el acceso oculto.
    
    ## Progreso general
    
    - [ ] 1. Reescribir y ampliar la progresión narrativa. **En validación.**
    - [ ] 2. Convertir la radio en una herramienta de investigación.
    - [ ] 3. Incorporar inspección de objetos, documentos y puzzles. **En curso.**
    - [ ] 4. Implementar eventos paranormales y cambios ambientales.
    - [ ] 5. Construir la primera habitación del sótano y el nuevo final.
    
    Marcá cada tarea al verificarla. Para cerrar una mejora, completá sus tareas, probá el criterio de cierre y registrá el resultado al final del documento. Después marcá la casilla del resumen.
    
    ## 1. Progresión narrativa
    
    [Plan de trabajo, guion y pruebas](CHAPTER1_NARRATIVE_PLAN.md)
    
    - [x] Revisar los cambios propuestos con la [biblia narrativa](../STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md), especialmente la sintonía libre y el nuevo final. Documentar allí las decisiones aprobadas.
    - [x] Escribir el mensaje interrumpido de la llegada y su continuación en el sótano.
    - [x] Integrar la intro de 20 segundos con audio ambiente y subtítulos sincronizados con el celular. Verificar la transición a la casa y el resumen de Brian al omitirla.
    - [x] Incorporar la locución del mensaje inicial y comprobar la sincronización con los subtítulos.
    - [x] Distribuir indicios de la desaparición de los padres entre la entrada, la cocina y el estudio.
    - [x] Definir qué descubre Brian en cada acto y qué pistas son opcionales.
    - [x] Reemplazar las instrucciones inmediatas por pensamientos que den pistas graduales si el jugador se traba.
    - [ ] Escuchar las voces en contexto y revisar pronunciación, expresividad y volumen frente al ambiente. Repetir el recorrido sin audio para comprobar los subtítulos.
    - [ ] Observar una primera partida sin guía y registrar respuestas, duración y bloqueos.
    
    **Cierre.** En una primera partida sin guía, el jugador puede explicar por qué volvió Brian y qué investigaban sus padres. La identidad de la mujer sigue abierta.
    
    ## 2. Radio e investigación
    
    - [ ] Hacer que la estática, las voces y el indicador de señal respondan al movimiento del dial.
    - [ ] Agregar transmisiones opcionales con pistas sobre los padres y subtítulos que reflejen la recepción.
    - [ ] Permitir descubrir 88.7 MHz por experimentación o mediante las notas del estudio.
    - [ ] Emitir tres golpes y el sonido de un vaso que se rompe antes de que ocurran en la casa. Coordinar la secuencia con la mejora 4.
    
    **Cierre.** Probar ambas rutas a 88.7 MHz. En las dos se puede avanzar sin perder pistas esenciales ni repetir eventos únicos.
    
    ## 3. Objetos, documentos y puzzles
    
    - [x] Ampliar por separado la foto familiar y la de Brian junto al río. Al comparar ambas, Brian reconoce la tinta azul.
    - [x] Permitir mover el marco familiar después de la transmisión de 88,7 MHz. Verificar que Esc cancela y E descubre el botón, incluso si se examinó la foto antes.
    - [ ] Permitir acercar, girar y devolver objetos para inspeccionar ambas caras.
    - [ ] Crear un tablero con tres circuitos y capacidad para dos. Permitir corregir cualquier combinación.
    - [ ] Convertir el cuaderno en un registro de experimentos con pistas para deducir la frecuencia.
    - [ ] Conectar el dibujo infantil, el reverso de la foto y el botón oculto con un recuerdo de Brian.
    
    **Cierre.** El jugador puede deducir cómo abrir el acceso, incluso si examinó la foto antes de escuchar la transmisión o dejó el estudio sin corriente.
    
    ## 4. Eventos paranormales y ambiente
    
    - [x] Incorporar tormenta nocturna, lluvia en las ventanas, pisadas según el suelo y crujidos ocasionales dentro de la casa. Atenuar el ambiente durante las voces.
    - [ ] Definir los cambios de luz, sonido y objetos para la llegada, la vuelta de la electricidad, la primera conexión y la señal estable.
    - [ ] Hacer que el reloj detenido a las 03:17 avance tras el primer aviso y vuelva a esa hora más adelante.
    - [ ] Reproducir en la entrada y la cocina los sonidos anticipados por la radio, en el mismo orden.
    - [ ] Agregar eventos opcionales al revisitar habitaciones, como el teléfono sin línea que empieza a sonar.
    - [ ] Evitar que los eventos tapen diálogos importantes o se repitan al cruzar un umbral.
    
    **Cierre.** Probar una partida directa y otra con retrocesos. La anticipación de la radio se entiende en ambas y ningún evento opcional bloquea el avance.
    
    ## 5. Sótano y final
    
    - [ ] Extender la escalera hasta una habitación explorable con equipos de transmisión y una grabadora.
    - [ ] Preparar la cinta del padre y permitir que el jugador la reproduzca.
    - [ ] Retomar el mensaje de la llegada y revelar la advertencia que quedó cortada.
    - [ ] Encender el indicador «TRANSMITIENDO» y reproducir la voz de Brian antes de que hable.
    - [ ] Mover el cierre del episodio al final de la transmisión y verificar la transición a créditos.
    
    **Cierre.** Bajar las escaleras permite seguir jugando. La secuencia final ocurre una sola vez y preserva el misterio de la mujer.
    
    ## Registro de pruebas
    
    En las partidas completas, registrar la duración y dónde hicieron falta ayudas. El objetivo propuesto es de 20 a 30 minutos.
    
    | Fecha | Mejora o recorrido | Resultado y pendientes | Commit o evidencia |
    |---|---|---|---|
    | 2026-12-17 | 1 · Recorrido directo y exploración anticipada | Pruebas automáticas aprobadas. Video y fotos integrados. Pendiente una primera partida sin guía. | [Prueba del capítulo](../tests/chapter_one_check.gd) |
    | 2026-12-17 | 1 · Intro completa y omitida | En tiempo real, las dos rutas llegan a la casa. Brian recuerda el mensaje solo al omitir la intro. | [Cinemática](../scripts/menu/intro_cinematic.gd) |
    | 2026-12-17 | 3 · Fotografías | Pasaron la comparación opcional, la cancelación y el acceso por el botón oculto. | [Prueba del capítulo](../tests/chapter_one_check.gd) |
    | 2026-12-17 | 1 · Mensaje del celular | La voz de Valentina y los subtítulos se activan durante el video. Omitirlo detiene la voz y conserva el resumen. | [Prueba de locución](../tests/intro_voice_check.gd) |
    extends Node3D
    ## Chapter one extension. All narrative props use the project's interact(actor)
    ## contract; chapter flags live here so revisits and repeated inspection are safe.
    
    const Layout = preload("res://scripts/world/house_layout.gd")
    var last_safe := Layout.START
    var entered_house := false
    var recoveries := 0
    const InteractableScript = preload("res://scripts/world/chapter_prop.gd")
    const MAT_FLOOR := preload("res://materials/floor_wood.tres")
    const MAT_WALL := preload("res://materials/plaster_wall.tres")
    const MAT_CEILING := preload("res://materials/ceiling_boards.tres")
    const MAT_WOOD := preload("res://materials/furniture_wood.tres")
    const MAT_OUTDOOR_WOOD := preload("res://materials/outdoor_timber.tres")
    const MAT_METAL := preload("res://materials/painted_metal.tres")
    const MAT_BRASS := preload("res://materials/brass.tres")
    const MAT_PAPER := preload("res://materials/paper.tres")
    const MAT_STONE := preload("res://materials/stone.tres")
    const HIDDEN_RADIO_SCENE = preload("res://scenes/interactables/radio.tscn")
    const CHAPTER_TRANSMISSION = preload("res://resources/transmissions/chapter_one_call.tres")
    const Intro := preload("res://scripts/menu/intro_cinematic.gd")
    const THOUGHTS := {
        "recap": [preload("res://assets/audio/thoughts/recap.wav"), "Esa mujer no dijo quién era, pero sabía mi nombre. Me pidió que viniera a la casa... que hay algo que tengo que encontrar."],
        "spare": [preload("res://assets/audio/thoughts/spare.wav"), "Ni una luz en toda la casa. Si saltó un fusible, papá siempre dejaba alguno de repuesto."],
        "spare_room": [preload("res://assets/audio/thoughts/spare_room.wav"), "En el cuarto de la entrada había un escritorio... tal vez quedó alguno ahí."],
        "kitchen": [preload("res://assets/audio/thoughts/kitchen.wav"), "Creo que la caja de fusibles estaba en la cocina."],
        "sound": [preload("res://assets/audio/thoughts/sound.wav"), "Esa voz salió de una radio... venía del fondo."],
        "study": [preload("res://assets/audio/thoughts/study.wav"), "Al final del pasillo está el estudio de papá. Debe haber salido de ahí."],
        "notes": [preload("res://assets/audio/thoughts/notes.wav"), "Si estaban buscando algo en esa radio, papá seguro lo dejó anotado."],
        "notebook": [preload("res://assets/audio/thoughts/notebook.wav"), "Sobre el escritorio había un cuaderno abierto... tal vez anotaron algo ahí."],
        "parents": [preload("res://assets/audio/thoughts/parents.wav"), "Esta es la letra de papá. Y estas notas al margen son de mamá... los dos estaban siguiendo la misma señal."],
        "number": [preload("res://assets/audio/thoughts/number.wav"), "¿Por qué anotaron los dos exactamente la misma frecuencia?"],
        "photo": [preload("res://assets/audio/thoughts/photo.wav"), "¿Cómo puede saber que esa foto sigue colgada en el pasillo?"],
        "seen": [preload("res://assets/audio/thoughts/seen.wav"), "Esa foto... la acabo de ver colgada en el pasillo."],
        "frame": [preload("res://assets/audio/thoughts/frame.wav"), "¿Qué podría haber escondido detrás de un marco en el pasillo?"],
        "switch": [preload("res://assets/audio/thoughts/switch.wav"), "Había un botón escondido detrás del marco..."],
        "stairs": [preload("res://assets/audio/thoughts/stairs.wav"), "Nunca supe que hubiera algo detrás de esa pared..."],
        "descend": [preload("res://assets/audio/thoughts/descend.wav"), "Si escondieron esta bajada así, lo que buscaban tiene que estar abajo."],
        "power_hint": [preload("res://assets/audio/thoughts/power_hint.wav"), "Esto debería servir. Solo falta encontrar la caja de fusibles."],
        "frequency_hint": [preload("res://assets/audio/thoughts/frequency_hint.wav"), "Habría que probar en el dial ese ochenta y ocho coma siete que marcaron."],
        "button_hint": [preload("res://assets/audio/thoughts/button_hint.wav"), "Ese botón no está puesto por nada... tendría que probar qué acciona."],
    }
    const HINTS := {
        "fuse": ["spare", "spare_room"],
        "power": ["power_hint", "kitchen"],
        "study": ["sound", "study"],
        "notes": ["notes", "notebook"],
        "tune": ["number", "frequency_hint"],
        "photo": ["photo", "frame"],
        "button": ["switch", "button_hint"],
        "stairs": ["stairs", "descend"],
    }
    var hint_objective := ""
    var hint_elapsed := 0.0
    var hint_level := 0
    const FAMILY_PHOTO := preload("res://assets/photos/family_photo_1.png")
    const BRIAN_PHOTO := preload("res://assets/photos/brian_photo_1.png")
    const PHOTO_VIEW := preload("res://scenes/interactables/photo_view.tscn")
    var photo_view: CanvasLayer
    var can_move_frame := false
    var saw_brian_photo := false
    var saw_photo := false
    @onready var player_body: PlayerController = get_parent().get_node("Player")
    @onready var hud: PlayerHud = player_body.get_node("UI")
    
    static var _cylinder_cache: Dictionary = {}
    static var _sphere_cache: Dictionary = {}
    static var _box_mesh_cache: Dictionary = {}
    var flags := {"first_warning_heard": false,
        "hall_explored": false, "fuse_found": false, "power_restored": false,
        "study_discovered": false, "research_note_read": false,
        "radio_tuning_unlocked": false, "correct_frequency_found": false,
        "photographs_examined": false, "hidden_button_found": false,
        "hidden_access_revealed": false, "chapter_completed": false}
    var power_lights: Array[OmniLight3D] = []
    var bulb_materials := {}
    var static_batch_meshes: Array[MeshInstance3D] = []
    var _batching_static_visuals := true
    var radio_open := false
    var tuned_frequency := 87.5
    var radio_panel: PanelContainer
    var radio_readout: Label
    var radio_meter: ProgressBar
    var hidden_panel_body: StaticBody3D
    var family_photographs_body: StaticBody3D
    var family_photographs_collision: CollisionShape3D
    var hidden_button_body: StaticBody3D
    var hidden_button_collision: CollisionShape3D
    var spare_fuse_body: StaticBody3D
    var hidden_radio: Radio
    var generated_materials: Dictionary = {}
    
    func _ready() -> void:
        add_to_group("chapter_progression")
        _build_wings()
        StaticMeshBatcher.batch_meshes(self, static_batch_meshes, "BatchedChapterOne")
        static_batch_meshes.clear()
        _batching_static_visuals = false
        _set_scene_lighting(false)
        _add_prop("Clock", Vector3(2.65, 1.4, -1.5), "Examinar el reloj", "El reloj está detenido. La casa parece llevar mucho tiempo sin electricidad.", "hall_explored")
        family_photographs_body = _add_prop("Family photographs", Vector3(2.88, 1.55, -5.15), "Examinar la foto familiar", "", "photographs_examined")
        _add_prop("Brian photograph", Vector3(2.88, 1.55, -3.65), "Examinar la foto del río", "", "brian_photo")
        hidden_button_body = _add_prop("Hidden button", Vector3(2.92, 1.55, -5.15), "Presionar el botón", "", "hidden_button")
        spare_fuse_body = _add_prop("Spare fuse", Vector3(-2.68, 0.798, -1.0), "Tomar el fusible", "", "fuse_found")
        _add_prop("Fuse box", Vector3(-2.57, 1.5, -6.6), "Revisar la caja de fusibles", "", "fuse_box")
        _add_prop("Research notebook", Layout.DESK + Vector3(-.2,.835,.35), "Leer el cuaderno", "", "research_note_read")
        hidden_radio = HIDDEN_RADIO_SCENE.instantiate() as Radio
        hidden_radio.name="HiddenShortwaveRadio"
        hidden_radio.position=Layout.DESK + Vector3(.65,.83,-.4)
        add_child(hidden_radio)
        hidden_panel_body = _add_prop("Hidden panel", Vector3(3.075, 1.05, -6.5), "Examinar el panel", "", "hidden_access_revealed")
        _add_prop("Basement stair", Vector3(7.1, -0.74, -6.5), "Bajar los últimos escalones", "", "chapter_completed")
        _add_prop("Keys", Vector3(2.95, 1.28, 1.25), "Examinar los llaveros", "Las llaves de los dos. Papá nunca salía sin las suyas.", "keys")
        _add_prop("Dinner", Layout.TABLE + Vector3.UP*.865, "Examinar la mesa", "Dos platos. El café está frío. Ni siquiera levantaron la mesa.", "dinner")
        last_safe = player_body.position
        if Layout.inside(player_body.position):
            _enter_house()
        else:
            _arrival_guidance()
    
    func _arrival_guidance() -> void:
        await get_tree().create_timer(.8, false).timeout
        if not entered_house and not Intro.recap_pending:
            player_body.narrate_thought(preload("res://assets/audio/thoughts/return_home.wav"),
                    "Nunca pensé que fuera a volver a esta casa.")
    
    func _enter_house() -> void:
        entered_house = true
        _show_initial_guidance.call_deferred()
    
    func _show_initial_guidance() -> void:
        if Intro.recap_pending:
            Intro.recap_pending = false
            _think("recap")
            var recap_stream := THOUGHTS.recap[0] as AudioStream
            var wait_time := maxf(2.5, recap_stream.get_length() + 0.7) if recap_stream else 9.0
            await get_tree().create_timer(wait_time, false).timeout
        else:
            await get_tree().create_timer(0.8, false).timeout
        if Layout.inside(player_body.position) and not flags.fuse_found and hud.active_message_text.is_empty():
            hud.show_message("WASD: moverte · mouse: mirar · F: linterna · E: interactuar.", 4.0)
    
    func _think(key: String) -> void:
        var thought: Array = THOUGHTS[key]
        player_body.narrate_thought(thought[0], thought[1])
    
    func _objective() -> String:
        if not flags.fuse_found: return "fuse"
        if not flags.power_restored: return "power"
        if not flags.first_warning_heard: return ""
        if not flags.study_discovered: return "study"
        if not flags.research_note_read: return "notes"
        if not flags.correct_frequency_found: return "tune"
        if not flags.photographs_examined: return "photo"
        if not flags.hidden_access_revealed: return "button"
        return "stairs"
    
    func _process(delta: float) -> void:
        if flags.chapter_completed or not entered_house or not Layout.inside(player_body.position):
            return
        if Layout.STUDY.has_point(Vector2(player_body.position.x, player_body.position.z)):
            flags.study_discovered = true
        var objective := _objective()
        if objective != hint_objective:
            hint_objective = objective
            hint_elapsed = 0.0
            hint_level = 0
        if photo_view or objective.is_empty() or hint_level >= 2 or is_instance_valid(reveal):
            return
        if not hud.active_message_text.is_empty() or hidden_radio.voice_player.playing or player_body.thought_voice.playing:
            return
        hint_elapsed += delta
        if hint_elapsed >= 45.0:
            var key: String = HINTS[objective][hint_level]
            _think("seen" if key == "photo" and saw_photo else key)
            hint_elapsed = 0.0
            hint_level += 1
    
    func on_first_warning() -> void:
        if flags.first_warning_heard or not flags.power_restored:
            return
        flags.first_warning_heard=true
        var lamp:=get_parent().get_node_or_null("CeilingLamp/Light") as OmniLight3D
        if lamp:
            var tween:=create_tween()
            tween.tween_property(lamp,"light_energy",0.15,0.1)
            tween.tween_property(lamp,"light_energy",2.7,0.12).set_delay(0.12)
            tween.tween_property(lamp,"light_energy",0.0,0.08).set_delay(0.4)
            tween.tween_property(lamp,"light_energy",2.7,0.7).set_delay(0.3)
    
    func _play_first_warning_after_power() -> void:
        await get_tree().create_timer(1.0, false).timeout
        if not is_inside_tree() or not flags.power_restored or flags.first_warning_heard:
            return
        if is_instance_valid(hidden_radio):
            hidden_radio.play_first_warning()
            _start_reveal()
    
    func on_hidden_radio_interacted() -> void:
        flags.study_discovered = true
        if not flags.power_restored:
            hud.show_message("El receptor está apagado.")
        elif not flags.first_warning_heard:
            hud.show_message("Se oye un zumbido.")
        elif not flags.research_note_read:
            hud.show_message("Hay marcas a lápiz en el dial. ¿Dónde anotaron las frecuencias?")
        elif flags.correct_frequency_found:
            hud.show_message("La señal se perdió." if flags.photographs_examined else CHAPTER_TRANSMISSION.subtitles)
        else:
            _open_radio()
    
    func _input(event: InputEvent) -> void:
        if photo_view:
            if event.is_action_pressed("interact") or event.is_action_pressed("ui_cancel"):
                _close_photo(event.is_action_pressed("interact"))
                get_viewport().set_input_as_handled()
            return
        if is_instance_valid(reveal):
            if event is InputEventKey and event.pressed and event.keycode in [KEY_SPACE, KEY_ENTER]:
                _finish_reveal()
                get_viewport().set_input_as_handled()
            return
        if not radio_open:
            return
        if event is InputEventKey and event.pressed and not event.echo:
            if event.keycode == KEY_LEFT or event.keycode == KEY_A:
                tuned_frequency = maxf(87.5, tuned_frequency - 0.1)
                _update_radio_feedback()
                get_viewport().set_input_as_handled()
            elif event.keycode == KEY_RIGHT or event.keycode == KEY_D:
                tuned_frequency = minf(90.0, tuned_frequency + 0.1)
                _update_radio_feedback()
                get_viewport().set_input_as_handled()
            elif event.keycode == KEY_ESCAPE or event.keycode == KEY_ENTER:
                _close_radio()
                get_viewport().set_input_as_handled()
    
    var safeguards := true
    
    func _physics_process(_delta: float) -> void:
        if not entered_house and Layout.ENTRY.has_point(Vector2(player_body.position.x, player_body.position.z)):
            _enter_house()
        if not safeguards:
            return
        if not Layout.playable(player_body.position):
            recoveries += 1
            push_warning("Outside house at %s" % player_body.position)
            player_body.position = last_safe
            player_body.velocity = Vector3.ZERO
        elif player_body.is_on_floor():
            last_safe = player_body.position
    
    func _wall(n: String, x: float, z: float, w: float, d: float, bottom := 0.0) -> void:
        _box(n, Vector3(x,(Layout.HEIGHT+bottom)/2,z), Vector3(w,Layout.HEIGHT-bottom,d),MAT_WALL)
        if bottom != 0:
            return
        for trim in [Vector2(.06,.12),Vector2(2.69,.07)]:
            _add_box_visual(self,n+"Trim",Vector3(x,trim.x,z),Vector3(w+.04,trim.y,d+.04),MAT_WOOD)
    
    func _slab(n: String, area: Rect2) -> void:
        var center := area.get_center()
        var size := Vector3(area.size.x,.2,area.size.y)
        _box(n+" floor",Vector3(center.x,-.1,center.y),size,MAT_FLOOR)
        _box(n+" ceiling",Vector3(center.x,Layout.HEIGHT+.1,center.y),size,MAT_CEILING)
    
    func _doorway(label: String, center: Vector3, axis: Vector3, start: float, end: float) -> void:
        var normal := Vector3(axis.z,0,axis.x)
        var span := center.dot(axis)
        for signum in [-1,1]:
            var edge := start if signum < 0 else end
            var length := absf(edge-span)-.5
            var pos: Vector3 = center + axis*signum*(.5+length/2)
            var size := axis*length+normal*.15
            _wall(label+str(signum),pos.x,pos.z,size.x,size.z)
            for face in [-1,1]:
                var jamb: Vector3 = center + axis*signum*.535 + normal*face*.09
                _add_box_visual(self,label+"Casing",jamb+Vector3.UP*1.05,axis*.07+normal*.045+Vector3.UP*2.1,MAT_WOOD)
            var lintel: Vector3 = center + normal*signum*.09 + Vector3.UP*2.14
            _add_box_visual(self,label+"Lintel",lintel,axis*1.14+normal*.045+Vector3.UP*.08,MAT_WOOD)
        var header := axis + normal*.15
        _wall(label+" header",center.x,center.z,header.x,header.z,2.1)
    
    func _build_wings() -> void:
        _slab("Hall",Layout.HALL.grow_side(SIDE_LEFT,.15))
        _slab("Kitchen",Layout.KITCHEN)
        _slab("Study",Layout.STUDY.grow_side(SIDE_BOTTOM,.15))
        _wall("Kitchen west",-3.125,-5,.25,5)
        _wall("Kitchen back",-1.175,-7.575,4.15,.15)
        _wall("Study west",-2.175,-9.725,.25,4.15)
        _wall("Study back",.45,-11.775,5.5,.25)
        _wall("Study east",3.075,-9.425,.25,4.45)
        _doorway("Study",Vector3(Layout.DOOR,0,-7.575),Vector3.RIGHT,.9,2.95)
        _doorway("Kitchen",Vector3(1.275,0,-4.9),Vector3.BACK,-7.5,-2.5)
        _wall("Gallery",3.075,-4.15,.25,3.3)
        _wall("Panel header",3.075,-6.5,.25,1.4,2.1)
        _box("Service landing",Vector3(3.675,-.1,-6.5),Vector3(1.45,.2,1.4),MAT_STONE)
        _box("Service ceiling",Vector3(5.325,2.9,-6.5),Vector3(4.75,.2,1.4),MAT_CEILING)
        _wall("Service north",5.45,-7.325,4.5,.25,-1.1)
        _wall("Service south",5.45,-5.675,4.5,.25,-1.1)
        _wall("Service end",7.825,-6.5,.25,1.9,-1.1)
        # Secondary perimeter behind the exterior masonry.
        for span: Vector4 in [Vector4(-3.35,-2.6,.1,10.5),
                Vector4(-2.7,-7.85,1.5,.1),Vector4(-2.4,-10,.1,4.4),Vector4(.5,-12,6,.1),
                Vector4(3.35,-9.7,.1,4.7),Vector4(5.7,-7.55,4.8,.1),Vector4(8,-6.5,.1,2.2),
                Vector4(5.7,-5.45,4.8,.1),Vector4(3.35,-1.45,.1,8.2)]:
            var guard := StaticBody3D.new()
            guard.name = "Perimeter"
            guard.position = Vector3(span.x,.8,span.y)
            var col := CollisionShape3D.new()
            var shape := BoxShape3D.new()
            shape.size = Vector3(span.z,4,span.w)
            col.shape = shape
            guard.add_child(col)
            add_child(guard)
            guard.add_to_group("perimeter")
        _build_stairs()
        _build_kitchen_table()
        _build_kitchen_dressing()
        _build_study_desk()
        for seat: Vector3 in [Layout.TABLE+Vector3(.42,0,.83), Layout.TABLE+Vector3(-.42,0,-.77), Layout.DESK+Vector3(-.45,0,1.1)]:
            var chair := preload("res://scenes/environment/chair.tscn").instantiate() as StaticBody3D
            chair.position = seat
            if seat.z < Layout.TABLE.z and seat.z > -7.5:
                chair.rotation.y = PI
            add_child(chair)
        _box("Study bookcase",Vector3(-1.86,1,-9.32),Vector3(.38,2,2.25),MAT_WOOD)
        for shelf in 4:
            for book in 13:
                var h := .25 + .03*((book*7+shelf)%5)
                var pos := Vector3(-1.65,.1+shelf*.47+h*.5,-10.28+book*.155)
                _add_box_visual(self,"Journal",pos,Vector3(.13,h,.12),[MAT_WOOD,MAT_PAPER,MAT_OUTDOOR_WOOD][(book+shelf)%3])
            _add_box_visual(self,"Shelf",Vector3(-1.64,.08+shelf*.47,-9.32),Vector3(.19,.04,2.25),MAT_WOOD)
        for p in [Vector3(-1.8,2.55,-4), Vector3(.1,2.55,-6.4)]:
            _add_practical_light(p,"kitchen")
        _add_practical_light(Vector3(2.15,2.55,-6.4),"hall")
        for p in [Vector3(-.7,2.55,-10), Vector3(1.85,2.55,-9), Vector3(4.4,2.55,-6.5)]:
            _add_practical_light(p,"other")
        for mesh in find_children("*", "MeshInstance3D", true, false):
            var instance := mesh as MeshInstance3D
            if instance != null and _batching_static_visuals and not static_batch_meshes.has(instance):
                static_batch_meshes.append(instance)
    
    func _box_mesh(size: Vector3) -> ArrayMesh:
        var key := Vector3(snappedf(size.x, 0.0005), snappedf(size.y, 0.0005), snappedf(size.z, 0.0005))
        if not _box_mesh_cache.has(key):
            _box_mesh_cache[key] = UVMeshFactory.make_box(size)
        return _box_mesh_cache[key] as ArrayMesh
    
    func _box(n: String, p: Vector3, s: Vector3, material: Material) -> void:
        var body := StaticBody3D.new(); body.name=n; body.position=p
        var mesh := MeshInstance3D.new(); mesh.mesh=_box_mesh(s)
        mesh.material_override=material; body.add_child(mesh)
        if material == MAT_WALL:
            var occluder := OccluderInstance3D.new()
            var box_occluder := BoxOccluder3D.new()
            box_occluder.size=s
            occluder.occluder=box_occluder
            body.add_child(occluder)
        if _batching_static_visuals:
            static_batch_meshes.append(mesh)
        var collision:=CollisionShape3D.new(); var shape:=BoxShape3D.new(); shape.size=s; collision.shape=shape; body.add_child(collision); add_child(body)
    
    func _add_practical_light(p: Vector3, zone: String) -> void:
        var light:=OmniLight3D.new()
        light.position=p
        light.light_color=Color(1.0,.69,.42)
        light.light_energy=0.0
        light.omni_range=4.6
        light.omni_attenuation=1.35
        light.distance_fade_enabled=true
        light.distance_fade_begin=9.0
        light.distance_fade_length=3.0
        light.shadow_enabled=false
        light.add_to_group("graphics_quality_light")
        add_child(light)
        power_lights.append(light)
        light.set_meta("zone", zone)
        if not bulb_materials.has(zone):
            var power_bulb_material: StandardMaterial3D
            power_bulb_material=StandardMaterial3D.new()
            power_bulb_material.albedo_color=Color(1.0,.72,.48)
            power_bulb_material.emission_enabled=true
            power_bulb_material.emission=Color(1.0,.48,.2)
            power_bulb_material.emission_energy_multiplier=0.0
            bulb_materials[zone] = power_bulb_material
        var bulb:=MeshInstance3D.new()
        bulb.name="PracticalBulb"
        bulb.position=p
        bulb.mesh=_sphere_mesh(.055,.11,8,6)
        bulb.material_override=bulb_materials[zone]
        bulb.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(bulb)
        if _batching_static_visuals:
            static_batch_meshes.append(bulb)
    
    func _set_scene_lighting(powered: bool) -> void:
        _light_level(1.0 if powered else 0.0)
    
    func _light_level(level: float) -> void:
        var levels := {"kitchen": level, "hall": smoothstep(.25, 1, level), "other": smoothstep(.65, 1, level)}
        for light in power_lights:
            light.light_energy = 3.2 * levels[light.get_meta("zone")]
            light.visible = light.light_energy > 0
        for zone in bulb_materials:
            bulb_materials[zone].emission_energy_multiplier = 2.2 * levels[zone]
        level = levels.other
        var powered := level > 0.0
        var main := get_parent()
        if main == null:
            return
        var scene_light_levels := {
            "CeilingLamp/Light": 2.7,
            "Exterior/PorchLight": 2.1,
            "LightingRig/Moonlight": 1.5,
            "LightingRig/WindowFill": 0.8,
            "LightingRig/CorridorFill": 1.25,
        }
        for path in scene_light_levels:
            var light := main.get_node_or_null(path) as Light3D
            if light:
                var minimum := .35 if path == "LightingRig/Moonlight" else 0.0
                light.light_energy = lerpf(minimum, float(scene_light_levels[path]), level)
                light.visible = light.light_energy > 0
        var environment_node := main.get_node_or_null("WorldEnvironment") as WorldEnvironment
        if environment_node and environment_node.environment:
            var env := environment_node.environment
            env.ambient_light_energy = lerpf(.07, .18, level)
            env.ambient_light_color = Color(.72,.83,1).lerp(Color(.3,.36,.49), level)
            env.tonemap_exposure = lerpf(2.6, 1.25, level)
        _set_emission(main.get_node_or_null("CeilingLamp/Bulb"),powered,5.2 * level)
        _set_emission(main.get_node_or_null("CeilingLamp/Filament"),powered,5.2 * level)
        _set_emission(main.get_node_or_null("LightingRig/CorridorBulb"),powered,4.0 * level)
        _set_emission(main.get_node_or_null("Exterior/PorchGlass"), powered, 3.0 * level)
    
    func _set_emission(node: Node, enabled: bool, energy: float) -> void:
        var mesh := node as MeshInstance3D
        if mesh == null or mesh.mesh == null:
            return
        var source := mesh.material_override as StandardMaterial3D
        if source != null:
            if not mesh.has_meta("_chapter_emission_initialized"):
                source=source.duplicate() as StandardMaterial3D
                mesh.material_override=source
                mesh.set_meta("_chapter_emission_initialized", true)
            source.emission_enabled=enabled
            source.emission_energy_multiplier=energy if enabled else 0.0
            return
        # Scene-authored fixtures use per-surface overrides, so duplicate those too
        # instead of leaving an unpowered bulb visibly glowing at game start.
        for surface in mesh.mesh.get_surface_count():
            var surface_material := mesh.get_surface_override_material(surface) as StandardMaterial3D
            if surface_material == null:
                surface_material=mesh.mesh.surface_get_material(surface) as StandardMaterial3D
            if surface_material == null:
                continue
    ✓ • 0ms

## Activity

    $ sed -n '650,1000p' scripts/world/chapter_one.gd; cat scripts/player/player_controller.gd scripts/player/hud.gd scripts/interactables/radio.gd; cat project.godot
        if not _cylinder_cache.has(key):
            var mesh := CylinderMesh.new()
            mesh.top_radius=radius; mesh.bottom_radius=radius; mesh.height=height; mesh.radial_segments=segments
            _cylinder_cache[key]=mesh
        return _cylinder_cache[key] as CylinderMesh
    
    func _sphere_mesh(radius: float, height: float, segments: int, rings: int) -> SphereMesh:
        var key := "%.4f:%.4f:%d:%d" % [radius,height,segments,rings]
        if not _sphere_cache.has(key):
            var mesh := SphereMesh.new()
            mesh.radius=radius; mesh.height=height; mesh.radial_segments=segments; mesh.rings=rings
            _sphere_cache[key]=mesh
        return _sphere_cache[key] as SphereMesh
    
    func _mat(color: Color, roughness: float = .9, metallic: float = 0.0,
            emission: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
        var cache_key := "%s|%.3f|%.3f|%s|%.2f" % [color.to_html(true),roughness,metallic,emission.to_html(true),emission_energy]
        if generated_materials.has(cache_key):
            return generated_materials[cache_key] as StandardMaterial3D
        var material := StandardMaterial3D.new(); material.albedo_color=color; material.roughness=roughness; material.metallic=metallic
        if emission_energy>0.0:
            material.emission_enabled=true; material.emission=emission; material.emission_energy_multiplier=emission_energy
        generated_materials[cache_key]=material
        return material
    
    func _build_kitchen_table() -> void:
        var table := StaticBody3D.new(); table.name="OldTable"; table.position=Layout.TABLE
        var wood: Material = MAT_WOOD
        _add_box_visual(table,"WornTop",Vector3(0,.77,0),Vector3(1.62,.09,1.08),wood)
        _add_box_visual(table,"ApronFront",Vector3(0,.68,.47),Vector3(1.43,.13,.07),wood)
        _add_box_visual(table,"ApronBack",Vector3(0,.68,-.47),Vector3(1.43,.13,.07),wood)
        for x_side in [-1,1]:
            for z_side in [-1,1]:
                _add_box_visual(table,"Leg%d_%d"%[x_side,z_side],Vector3(float(x_side)*.71,.37,float(z_side)*.46),Vector3(.1,.74,.1),wood)
            _add_box_visual(table,"SideApron%d"%x_side,Vector3(float(x_side)*.69,.68,0),Vector3(.07,.13,.84),wood)
        var collision := CollisionShape3D.new(); var shape := BoxShape3D.new(); shape.size=Vector3(1.62,.09,1.08)
        collision.position=Vector3(0,.77,0); collision.shape=shape; table.add_child(collision); add_child(table)
    
    func _build_kitchen_dressing() -> void:
        # A worn counter run makes the room read as a kitchen and frames the small table as a place someone used.
        var counter := StaticBody3D.new(); counter.name="KitchenCounter"; counter.position=Vector3(-.9,0,-2.84); add_child(counter)
        _add_box_visual(counter,"CabinetCarcass",Vector3(0,.39,0),Vector3(4.02,.74,.52),MAT_WOOD)
        _add_box_visual(counter,"StoneWorktop",Vector3(0,.81,.015),Vector3(4.12,.1,.64),MAT_STONE)
        for i in 6:
            var x := -1.67+float(i)*.67
            _add_box_visual(counter,"CabinetDoor%d"%i,Vector3(x,.39,-.278),Vector3(.61,.55,.022),MAT_WOOD)
            _add_box_visual(counter,"DoorInset%d"%i,Vector3(x,.39,-.292),Vector3(.51,.45,.009),MAT_WOOD)
            _add_cylinder(counter,"CabinetKnob%d"%i,Vector3(x+.22,.4,-.3),.015,.02,Color(.48,.38,.23),Vector3(PI/2,0,0),0.0,MAT_BRASS)
        # A shallow steel sink and a simple old gooseneck tap.
        _add_box_visual(counter,"SinkRim",Vector3(-1.22,.865,.0),Vector3(.64,.024,.43),MAT_METAL)
        _add_box_visual(counter,"SinkBasin",Vector3(-1.22,.873,.0),Vector3(.53,.018,.33),MAT_METAL)
        _add_cylinder(counter,"TapBase",Vector3(-1.22,.89,-.015),.052,.025,Color(.42,.43,.39),Vector3.ZERO,0.0,MAT_BRASS)
        _add_cylinder(counter,"TapStem",Vector3(-1.22,.98,-.015),.018,.18,Color(.49,.5,.45),Vector3.ZERO,0.0,MAT_BRASS)
        _add_cylinder(counter,"TapSpout",Vector3(-1.13,1.06,-.015),.014,.16,Color(.49,.5,.45),Vector3(0,0,PI/2),0.0,MAT_BRASS)
        _add_cylinder(counter,"TapOutlet",Vector3(-1.04,1.04,-.015),.012,.045,Color(.43,.44,.4),Vector3.ZERO,0.0,MAT_BRASS)
        # The four-burner enamel hob is stained and slightly out of square.
        _add_box_visual(counter,"Hob",Vector3(.92,.866,0),Vector3(.74,.022,.48),MAT_METAL)
        for row in 2:
            for col in 2:
                var x := .72+float(col)*.38
                var z := -.12+float(row)*.24
                _add_cylinder(counter,"Burner%d_%d"%[row,col],Vector3(x,.883,z),.072,.012,Color(.19,.2,.18),Vector3.ZERO,0.0,MAT_METAL)
                _add_cylinder(counter,"BurnerCap%d_%d"%[row,col],Vector3(x,.891,z),.034,.006,Color(.11,.12,.11),Vector3.ZERO,0.0,MAT_METAL)
        # Two high wall cupboards leave room for the photograph and stains in the plaster.
        for cabinet in 2:
            var x := -1.6+float(cabinet)*1.15
            _add_box_visual(counter,"WallCupboard%d"%cabinet,Vector3(x,1.96,.14),Vector3(1.02,.7,.36),MAT_WOOD)
            _add_box_visual(counter,"WallCupboardDoor%d"%cabinet,Vector3(x,1.96,-.055),Vector3(.9,.58,.03),MAT_WOOD)
            _add_box_visual(counter,"UpperPanel%d"%cabinet,Vector3(x,1.96,-.075),Vector3(.76,.44,.009),MAT_WOOD)
            _add_cylinder(counter,"UpperKnob%d"%cabinet,Vector3(x+.34,1.96,-.095),.016,.022,Color(.47,.35,.19),Vector3(PI/2,0,0),0.0,MAT_BRASS)
        # The kitchen portrait is a small, yellowed print tucked beside the cupboards.
        var photo := Node3D.new(); photo.name="KitchenPolaroid"; photo.position=Vector3(.52,1.72,.3); counter.add_child(photo)
        _add_box_visual(photo,"CreamBorder",Vector3.ZERO,Vector3(.42,.52,.045),MAT_PAPER)
        _add_box_visual(photo,"FadedPrint",Vector3(0,.045,-.03),Vector3(.33,.34,.008),_mat(Color(.27,.28,.24),.98))
        _add_sphere(photo,"FigureA",Vector3(-.055,.03,-.03),.5,Color(.15,.14,.12),Vector3(.035,.16,.012))
        _add_sphere(photo,"FigureB",Vector3(.065,.02,-.03),.5,Color(.18,.16,.13),Vector3(.035,.14,.012))
        _add_sphere(photo,"HeadA",Vector3(-.055,.14,-.03),.5,Color(.2,.18,.15),Vector3(.03,.04,.01))
        _add_sphere(photo,"HeadB",Vector3(.065,.13,-.03),.5,Color(.2,.18,.15),Vector3(.03,.04,.01))
        var counter_collision := CollisionShape3D.new(); var counter_shape := BoxShape3D.new(); counter_shape.size=Vector3(4.12,.86,.64)
        counter_collision.position=Vector3(0,.43,.015); counter_collision.shape=counter_shape; counter.add_child(counter_collision)
        # The second plate is part of the optional dinner interaction.
        var notebook := Node3D.new(); notebook.name="KitchenNotebook"; notebook.position=Layout.TABLE + Vector3(.02,.834,-.03); add_child(notebook)
        _add_box_visual(notebook,"WornCover",Vector3.ZERO,Vector3(.43,.018,.34),MAT_WOOD)
        _add_box_visual(notebook,"PageBlock",Vector3(0,.01,0),Vector3(.405,.012,.32),MAT_PAPER)
        _add_box_visual(notebook,"Spine",Vector3(0,.01,-.165),Vector3(.025,.018,.34),MAT_WOOD)
        var mug := Node3D.new(); mug.name="KitchenMug"; mug.position=Layout.TABLE + Vector3(.62,.815,-.28); add_child(mug)
        _add_cylinder(mug,"CeramicCup",Vector3(0,.052,0),.052,.104,Color(.39,.34,.27))
        _add_cylinder(mug,"Coffee",Vector3(0,.105,0),.043,.004,Color(.12,.085,.052))
        _add_cylinder(mug,"GlazedRim",Vector3(0,.107,0),.054,.009,Color(.57,.49,.36),Vector3.ZERO,.08)
        var plate := MeshInstance3D.new(); plate.name="ChippedPlate"; plate.position=Layout.TABLE + Vector3(-.4,.822,.3)
        var plate_mesh := CylinderMesh.new(); plate_mesh.top_radius=.14; plate_mesh.bottom_radius=.14; plate_mesh.height=.018; plate_mesh.radial_segments=24
        plate.mesh=plate_mesh; plate.material_override=_mat(Color(.45,.41,.34),.83); add_child(plate)
        for i in 5:
            _add_sphere(self,"BreadCrumb%d"%i,Layout.TABLE + Vector3(-.36+float(i%3)*.035,.833,.28+float(i/3)*.035),.5,Color(.36,.22,.11),Vector3(.008,.003,.006))
    
    func _build_study_desk() -> void:
        var desk := StaticBody3D.new(); desk.name="StudyDesk"; desk.position=Layout.DESK
        var wood: Material = MAT_WOOD
        _add_box_visual(desk,"DeskTop",Vector3(0,.78,0),Vector3(2.4,.1,1.5),wood)
        _add_box_visual(desk,"FrontApron",Vector3(0,.68,.64),Vector3(2.2,.16,.09),wood)
        for x_side in [-1,1]:
            for z_side in [-1,1]:
                _add_box_visual(desk,"Leg%d_%d"%[x_side,z_side],Vector3(float(x_side)*1.08,.37,float(z_side)*.63),Vector3(.11,.74,.11),wood)
        for drawer in 2:
            var x := -.52+float(drawer)*.55
            _add_box_visual(desk,"Drawer%d"%drawer,Vector3(x,.67,.696),Vector3(.47,.12,.018),MAT_WOOD)
            _add_cylinder(desk,"DrawerPull%d"%drawer,Vector3(x,.67,.715),.018,.022,Color(.48,.36,.2),Vector3(PI/2,0,0),0.0,MAT_BRASS)
        var collision := CollisionShape3D.new(); var shape := BoxShape3D.new(); shape.size=Vector3(2.4,.1,1.5)
        collision.position=Vector3(0,.78,0); collision.shape=shape; desk.add_child(collision); add_child(desk)
    
    func _build_stairs() -> void:
        var tread_material: Material = MAT_FLOOR
        var wear_material: Material = MAT_OUTDOOR_WOOD
        var riser_material: Material = MAT_WOOD
        for step in 6:
            var x := 4.4+float(step)*.4
            var top_y := -float(step)*.16
            var z := -6.5
            _add_box_visual(self,"StairTread%d"%step,Vector3(x+(.1 if step==0 else (-.1 if step==5 else 0.0)),top_y-.06,z),Vector3(.2 if step in [0,5] else .4,.12,1.4),tread_material)
            _add_box_visual(self,"TreadWear%d"%step,Vector3(x,top_y+.004,z),Vector3(.36,.008,1.12),wear_material)
            if step < 5:
                _add_box_visual(self,"StairRiser%d"%step,Vector3(x+.2,top_y-.08,z),Vector3(.035,.16,1.4),riser_material)
        # The visible treads form a normal staircase. A thin sloped collider underneath
        # lets the CharacterBody walk it smoothly instead of catching on each riser.
        var ramp_body := StaticBody3D.new()
        ramp_body.name="WalkableStairSlope"
        ramp_body.position=Vector3(5.4,-.437,-6.5)
        var ramp_collision := CollisionShape3D.new()
        var ramp_shape := BoxShape3D.new()
        ramp_shape.size=Vector3(2.154,.08,1.4)
        ramp_collision.rotation.z=-atan(.4)
        ramp_collision.shape=ramp_shape
        ramp_body.add_child(ramp_collision)
        add_child(ramp_body)
        _box("Basement landing",Vector3(7.05,-.88,-6.5),Vector3(1.3,.16,1.4),MAT_STONE)
        var rail_material: Material = MAT_WOOD
        for side in [-1,1]:
            var side_z := -6.5+float(side)*.67
            _add_box_visual(self,"StairHandrail%d"%side,Vector3(5.4,.4,side_z),Vector3(2.5,.06,.06),rail_material,Vector3(0,0,-.322))
    
    func handle_prop(key: String, _prompt: String, line: String) -> void:
        if flags.chapter_completed:
            return
        match key:
            "fuse_box":
                if flags.power_restored:
                    line = "La corriente volvió."
                elif flags.fuse_found:
                    player_body.stop_thought()
                    flags.power_restored = true
                    _restore_power()
                    _play_first_warning_after_power()
                    return
                else:
                    line = "Falta un fusible. El soporte está vacío."
            "fuse_found":
                if flags.fuse_found: return
                flags.fuse_found = true
                spare_fuse_body.queue_free()
                line = "Un fusible de repuesto. El filamento está intacto."
            "research_note_read":
                flags.study_discovered = true
                if not flags.first_warning_heard:
                    line = "Reconozco la letra de los dos. Con esta luz apenas distingo las cifras."
                elif not flags.research_note_read:
                    flags.research_note_read = true
                    flags.radio_tuning_unlocked = true
                    _think("parents")
                    hud.show_message(THOUGHTS.parents[1] + "\n«03:17 — 88,7 MHz» · «Otra vez a las 03:17 — 88,7 MHz»", maxf(9.0, player_body.thought_voice.stream.get_length() + 0.5))
                    return
                else:
                    line = "Dos fechas distintas. La misma hora y la misma señal. 03:17 — 88,7 MHz."
            "photographs_examined", "brian_photo":
                _inspect_photo(key == "photographs_examined")
                return
            "hidden_button":
                if not flags.hidden_button_found or flags.hidden_access_revealed: return
                _reveal_hidden_access()
                line = "Una nota pegada al panel dice «Ya no podemos apagarla»."
            "hidden_access_revealed":
                line = "Una junta en la madera. No hay cerradura ni manija."
            "chapter_completed":
                if not flags.hidden_access_revealed: return
                flags.chapter_completed = true
                player_body.stop_thought()
                _play_ending()
                return
            "hall_explored":
                flags.hall_explored = true
        player_body.stop_thought()
        hud.show_message(line)
    
    func _reveal_hidden_access() -> void:
        flags.hidden_access_revealed=true
        if is_instance_valid(hidden_button_body):
            hidden_button_body.collision_layer=0
            hidden_button_body.collision_mask=0
            hidden_button_body.queue_free()
            hidden_button_body=null
            hidden_button_collision=null
        if not is_instance_valid(hidden_panel_body):
            hidden_panel_body=null
            return
        # Keep a stationary barrier until the sliding leaf clears the opening.
        var gate := StaticBody3D.new()
        gate.position = hidden_panel_body.position
        add_child(gate)
        hidden_panel_body.get_node("CollisionShape3D").reparent(gate)
        var panel_to_move := hidden_panel_body
        hidden_panel_body=null
        var open_position := panel_to_move.position + Vector3(0, 0, -1.45)
        var tween := create_tween()
        tween.tween_property(panel_to_move, "position", open_position, 0.85) \
            .set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN_OUT)
        tween.tween_callback(panel_to_move.queue_free)
        tween.tween_callback(gate.queue_free)
    
    func _reveal_hidden_button() -> void:
        if flags.hidden_button_found:
            return
        flags.hidden_button_found=true
        if is_instance_valid(family_photographs_collision):
            family_photographs_collision.disabled=true
        if is_instance_valid(family_photographs_body):
            var shifted_position := family_photographs_body.position + Vector3(0, 0, 0.55)
            var tween := create_tween()
            tween.tween_property(family_photographs_body, "position:z", -.018, .12).as_relative()
            tween.tween_property(family_photographs_body, "position", shifted_position + Vector3(0,0,.025), 0.45) \
                .set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
            tween.tween_property(family_photographs_body, "position", shifted_position, .14)
        if is_instance_valid(hidden_button_body):
            hidden_button_body.visible=true
        if is_instance_valid(hidden_button_collision):
            hidden_button_collision.disabled=false
    
    func _open_radio() -> void:
        if radio_panel == null:
            _build_radio_ui()
        radio_open=true
        radio_panel.visible=true
        add_to_group("modal_interaction")
        _update_radio_feedback()
    
    func _close_radio() -> void:
        radio_open=false
        if radio_panel: radio_panel.visible=false
        remove_from_group("modal_interaction")
    
    func _build_radio_ui() -> void:
        var layer:=CanvasLayer.new(); layer.layer=20; add_child(layer)
        radio_panel=PanelContainer.new(); radio_panel.set_anchors_preset(Control.PRESET_CENTER); radio_panel.position=Vector2(-250,-140); radio_panel.size=Vector2(500,280); radio_panel.visible=false; layer.add_child(radio_panel)
        var box:=VBoxContainer.new(); box.add_theme_constant_override("separation",16); radio_panel.add_child(box)
        var title:=Label.new(); title.text="RECEPTOR DE ONDA CORTA"; title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; box.add_child(title)
        radio_readout=Label.new(); radio_readout.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; radio_readout.add_theme_font_size_override("font_size",28); box.add_child(radio_readout)
        radio_meter=ProgressBar.new(); radio_meter.max_value=100; radio_meter.show_percentage=false; box.add_child(radio_meter)
        var controls:=Label.new(); controls.text="← / → o A / D: sintonizar\nEnter / Esc: cerrar"; controls.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; box.add_child(controls)
    
    func _update_radio_feedback() -> void:
        if not radio_panel: return
        hidden_radio.set_frequency(tuned_frequency)
        var distance:=absf(tuned_frequency-float(CHAPTER_TRANSMISSION.get("frequency_mhz")))
        var strength:=clampf(1.0-distance/0.75,0.0,1.0)
        var locked:=distance <= float(CHAPTER_TRANSMISSION.get("tolerance_mhz"))
        radio_meter.value=strength*100.0
        radio_readout.text="%.1f MHz   •   %s" % [tuned_frequency, "SEÑAL" if locked else ("INTERFERENCIA" if strength>0.15 else "ESTÁTICA")]
        if locked and not flags.correct_frequency_found and _transmission_conditions_met():
            flags.correct_frequency_found=true
            if is_instance_valid(hidden_radio):
                hidden_radio.play_transmission(str(CHAPTER_TRANSMISSION.get("subtitles")))
            _close_radio()
    
    func _transmission_conditions_met() -> bool:
        for flag in CHAPTER_TRANSMISSION.get("required_flags") as PackedStringArray:
            if not bool(flags.get(flag, false)):
                return false
        return true
    
    func _play_ending() -> void:
        var player := get_parent().get_node("Player")
        player.process_mode = Node.PROCESS_MODE_DISABLED
        player.get_node("UI").hide()
        var layer := CanvasLayer.new()
        layer.name = "ChapterEnding"
        layer.layer = 19 # Keep pause controls above the ending.
        add_child(layer)
        var black := ColorRect.new()
        black.color = Color(0, 0, 0, 0)
        black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        layer.add_child(black)
        var message := Label.new()
        message.text = "Desde abajo: «Brian... ¿estás ahí?»\n\nLa radio se enciende a tu espalda.\n\nNO DEBERÍAS HABER VUELTO."
        message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        message.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        layer.add_child(message)
    
        var sequence := create_tween()
        sequence.tween_interval(3.0)
        sequence.tween_property(black, "color:a", 1.0, 2.5)
        sequence.tween_interval(2.0)
        sequence.tween_callback(message.hide)
        sequence.tween_callback(get_parent().get_node("PauseMenu").show_chapter_end)
    
    var reveal: Camera3D
    var reveal_tween: Tween
    
    func _restore_power() -> void:
        var box := get_node("Fuse box")
        var fuse := Node3D.new()
        box.add_child(fuse)
        _build_fuse(fuse)
        fuse.position = Vector3(-.14,.015,-.035)
        fuse.rotation.x = PI / 2
        var sequence := create_tween()
        sequence.tween_property(fuse, "position:x", -.28, .22)
        sequence.tween_property(box.get_node("Handle"), "rotation:z", .65, .12)
        sequence.tween_method(_light_level, 0.0, .62, .09)
        sequence.tween_method(_light_level, .62, .13, .11)
        sequence.tween_method(_light_level, .13, 1.0, .38).set_trans(Tween.TRANS_SINE)
    
    func _start_reveal() -> void:
        add_to_group("modal_interaction")
        var player := get_parent().get_node("Player")
        player.get_node("UI/Crosshair").hide()
        player.get_node("UI/Prompt").hide()
        reveal = Camera3D.new()
        reveal.fov = 40
        hidden_radio.add_child(reveal)
        reveal.position = Vector3(.15,.29,.73)
        reveal.look_at(hidden_radio.global_position + Vector3(0,.125,.08))
        reveal.make_current()
        hidden_radio.animate_start()
        reveal_tween = create_tween()
        if get_node("/root/Settings").get("camera_motion"):
            reveal_tween.tween_property(reveal, "position", Vector3(.12,.257,.60), 2).set_trans(Tween.TRANS_SINE)
        else:
            reveal_tween.tween_interval(2)
        reveal_tween.tween_callback(_finish_reveal)
    
    func _finish_reveal() -> void:
        if not is_instance_valid(reveal):
            return
        reveal_tween.kill()
        hidden_radio.finish_start()
        var player := get_parent().get_node("Player")
        player.get_node("CameraPivot/Camera3D").make_current()
        player.get_node("UI/Crosshair").show()
        player.get_node("UI/Prompt").show()
        reveal.queue_free()
        reveal = null
        remove_from_group("modal_interaction")
    class_name PlayerController
    extends CharacterBody3D
    ## First-person player controller: WASD movement with acceleration,
    ## gravity, mouse capture handling and interaction dispatch.
    ## All tuning parameters are exported for inspector editing.
    
    @export_group("Movement")
    @export var walk_speed: float = 3.0
    @export var sprint_speed: float = 4.8
    @export var acceleration: float = 12.0
    @export var deceleration: float = 14.0
    @export var gravity: float = 18.0
    
    @export_group("Body")
    ## Total capsule height in metres (feet to head).
    @export var player_height: float = 1.7
    ## Height of the camera pivot above the player origin (feet level).
    @export var camera_height: float = 1.58
    
    @export_group("Interaction")
    @export var interaction_prompt_prefix: String = "[E] "
    
    @onready var collision_shape: CollisionShape3D = $CollisionShape3D
    @onready var camera_pivot: Node3D = $CameraPivot
    @onready var camera: Camera3D = $CameraPivot/Camera3D
    @onready var interaction_ray: RayCast3D = $CameraPivot/Camera3D/InteractionRay
    @onready var hud: PlayerHud = $UI
    @onready var thought_voice: AudioStreamPlayer = $ThoughtVoice
    var _last_prompt_text := ""
    
    func _ready() -> void:
        add_to_group("player_voice")
        _apply_body_dimensions()
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    
    func narrate_thought(stream: AudioStream, subtitles: String) -> void:
        if stream == null:
            return
        thought_voice.stop()
        thought_voice.stream = stream
        thought_voice.play()
        hud.show_message(subtitles, maxf(2.5, stream.get_length() + 0.5))
    
    func stop_thought() -> void:
        thought_voice.stop()
    
    func _apply_body_dimensions() -> void:
        var capsule := collision_shape.shape as CapsuleShape3D
        if capsule != null:
            capsule.height = player_height
        collision_shape.position.y = player_height * 0.5
        camera_pivot.position.y = camera_height
    
    func _physics_process(delta: float) -> void:
        var modal_active := get_tree().has_group("modal_interaction")
        if interaction_ray.enabled == modal_active:
            interaction_ray.enabled = not modal_active
        if modal_active:
            velocity = Vector3.ZERO
            _set_interaction_prompt("")
            return
        if not is_on_floor():
            velocity.y -= gravity * delta
        else:
            velocity.y = 0.0
    
        # get_vector already clamps to a unit circle, so diagonals stay normalized.
        var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
        var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
        var target_speed := sprint_speed if Input.is_action_pressed("run") else walk_speed
        var target_velocity := direction * target_speed
        var rate := acceleration if direction != Vector3.ZERO else deceleration
    
        velocity.x = move_toward(velocity.x, target_velocity.x, rate * delta)
        velocity.z = move_toward(velocity.z, target_velocity.z, rate * delta)
    
        move_and_slide()
        _update_interaction_prompt()
    
    func _unhandled_input(event: InputEvent) -> void:
        if get_tree().has_group("modal_interaction"):
            return
        # Esc is owned by the pause menu (it opens the menu and releases the
        # cursor); this controller only recaptures the mouse on click.
        if event is InputEventMouseButton and event.pressed \
                and event.button_index == MOUSE_BUTTON_LEFT \
                and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
            return
        # Event-driven dispatch: is_action_pressed() ignores key echo events, so a
        # single prolonged key press triggers exactly one interaction.
        if event.is_action_pressed("interact"):
            _try_interact()
    
    func _try_interact() -> void:
        var target := _get_interact_target()
        if target != null:
            target.interact(self)
    
    ## Duck-typed check: any collider exposing interact() qualifies, so the player
    ## never depends on concrete interactable classes.
    func _get_interact_target() -> Node:
        if not interaction_ray.is_colliding():
            return null
        var collider := interaction_ray.get_collider()
        if collider != null and collider.has_method("interact"):
            return collider
        return null
    
    func _update_interaction_prompt() -> void:
        var target := _get_interact_target()
        if target == null:
            _set_interaction_prompt("")
            return
        var label := "Interactuar"
        if "interaction_text" in target:
            label = str(target.get("interaction_text"))
        _set_interaction_prompt(interaction_prompt_prefix + label)
    
    func _set_interaction_prompt(text: String) -> void:
        if text == _last_prompt_text:
            return
        _last_prompt_text = text
        hud.set_interaction_prompt(text)
    class_name PlayerHud
    extends CanvasLayer
    ## Crosshair, contextual interaction prompt and timed narrative messages.
    ## Registered in the "message_ui" group so interactables can display text
    ## without knowing anything about the player or HUD internals.
    
    const MIN_MESSAGE_DURATION := 2.5
    const MAX_MESSAGE_DURATION := 8.5
    const BASE_MESSAGE_DURATION := 1.2
    const WORDS_PER_SECOND := 3.7
    
    @onready var prompt_label: Label = $Prompt
    @onready var message_label: Label = $Message
    @onready var fps_label: Label = $FpsCounter
    var active_message_id := 0
    var active_message_text := ""
    var _fps_elapsed := 0.0
    var _fps_frames := 0
    
    func _ready() -> void:
        add_to_group("message_ui")
        message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        message_label.visible = false
        message_label.text = ""
        get_viewport().size_changed.connect(_on_viewport_size_changed)
        fps_label.visible = Settings.show_fps
        set_process(Settings.show_fps)
        Settings.changed.connect(_on_settings_changed)
    
    func _on_settings_changed() -> void:
        fps_label.visible = Settings.show_fps
        set_process(Settings.show_fps)
        if not Settings.show_fps:
            fps_label.text = ""
            _fps_elapsed = 0.0
            _fps_frames = 0
    
    func _process(delta: float) -> void:
        _fps_elapsed += delta
        _fps_frames += 1
        if _fps_elapsed < 0.25:
            return
        var elapsed := _fps_elapsed
        var frames := _fps_frames
        _fps_elapsed = 0.0
        _fps_frames = 0
        if frames > 0 and elapsed > 0.0:
            var fps := float(frames) / elapsed
            var frame_ms := elapsed * 1000.0 / float(frames)
            fps_label.text = "%d FPS (%.1f ms)" % [roundi(fps), frame_ms]
    
    func set_interaction_prompt(text: String) -> void:
        prompt_label.text = text
    
    ## Shows a message for `duration` seconds (negative = estimate by reading time).
    ## Callable from any node via get_tree().call_group("message_ui", ...).
    func show_message(text: String, duration: float = -1.0) -> void:
        if duration < 0.0:
            duration = _estimate_duration(text)
        active_message_id += 1
        var message_id := active_message_id
        active_message_text = text
        _fit_message(text)
        message_label.visible = true
        var timer := get_tree().create_timer(duration, false)
        timer.timeout.connect(_on_message_timeout.bind(message_id))
    
    func _fit_message(text: String) -> void:
        message_label.remove_theme_font_size_override("font_size")
        var font := message_label.get_theme_font("font")
        var base_font_size := message_label.get_theme_font_size("font_size")
        var available_width := message_label.size.x
        if available_width <= 0.0:
            available_width = get_viewport().get_visible_rect().size.x * 0.92
        var available_height := message_label.size.y
        if available_height <= 0.0:
            available_height = 146.0
        var fitted_text := text
        var fitted_font_size := base_font_size
        for candidate_font_size in range(base_font_size, 13, -1):
            var candidate_text := _wrap_message(text, available_width, font, candidate_font_size)
            var line_count := candidate_text.split("\n", true).size()
            var required_height := float(line_count) * (font.get_height(candidate_font_size) + 2.0)
            fitted_text = candidate_text
            fitted_font_size = candidate_font_size
            if required_height <= available_height:
                break
        message_label.add_theme_font_size_override("font_size", fitted_font_size)
        message_label.text = fitted_text
    
    func _wrap_message(text: String, available_width: float, font: Font, font_size: int) -> String:
        var wrapped_paragraphs := PackedStringArray()
        for paragraph in text.replace("\t", " ").split("\n", true):
            var line := ""
            for word in paragraph.split(" ", false):
                var candidate := word if line.is_empty() else line + " " + word
                if not line.is_empty() and font.get_string_size(
                    candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > available_width:
                    wrapped_paragraphs.append(line)
                    line = word
                else:
                    line = candidate
            wrapped_paragraphs.append(line)
        return "\n".join(wrapped_paragraphs)
    
    func _on_viewport_size_changed() -> void:
        if message_label.visible:
            _fit_message.call_deferred(active_message_text)
    
    func _estimate_duration(text: String) -> float:
        var words := text.strip_edges().replace("\n", " ").replace("\t", " ").split(" ", false).size()
        return clampf(BASE_MESSAGE_DURATION + float(words) / WORDS_PER_SECOND,
            MIN_MESSAGE_DURATION, MAX_MESSAGE_DURATION)
    
    func _on_message_timeout(message_id: int) -> void:
        # Ignore stale timers if a newer message replaced this one meanwhile.
        if message_id == active_message_id:
            message_label.visible = false
            message_label.text = ""
            active_message_text = ""
    class_name Radio
    extends Interactable
    ## Hidden shortwave receiver. Its first warning plays automatically when power
    ## returns; player interaction is then routed to Chapter One's tuner.
    
    static var _cached_static_stream: AudioStreamWAV
    
    @onready var static_player: AudioStreamPlayer3D = $StaticPlayer
    @onready var voice_player: AudioStreamPlayer3D = $VoicePlayer
    @onready var power_indicator: MeshInstance3D = $UVCorrection/PowerIndicator
    @onready var tuning_window: MeshInstance3D = $UVCorrection/TuningWindow
    
    ## Times interact() has run; lets tests prove a held key does not re-trigger.
    var activation_count := 0
    var indicator_material: StandardMaterial3D
    var display_material: StandardMaterial3D
    
    func _ready() -> void:
        interaction_text = "Sintonizar la radio"
        static_player.stream = _build_static()
        indicator_material = power_indicator.get_surface_override_material(0).duplicate() as StandardMaterial3D
        display_material = tuning_window.get_surface_override_material(0).duplicate() as StandardMaterial3D
        power_indicator.set_surface_override_material(0, indicator_material)
        tuning_window.set_surface_override_material(0, display_material)
    
    func interact(_actor: Node3D) -> void:
        activation_count += 1
        get_tree().call_group("chapter_progression", "on_hidden_radio_interacted")
    
    func play_first_warning() -> void:
        _set_powered(true)
        play_transmission("No deberías haber vuelto.", preload("res://assets/audio/radio_warning.wav"))
        get_tree().call_group("chapter_progression", "on_first_warning")
    
    func play_transmission(subtitles: String, voice: AudioStream = preload("res://assets/audio/radio_call.wav")) -> void:
        _set_powered(true)
        get_tree().call_group("player_voice", "stop_thought")
        static_player.play()
        voice_player.stream = voice
        voice_player.play()
        get_tree().call_group("message_ui", "show_message", subtitles, maxf(3.0, voice.get_length() + 1.0))
    
    func _set_powered(powered: bool) -> void:
        indicator_material.emission_enabled = powered
        indicator_material.emission_energy_multiplier = 1.8 if powered else 0.0
        display_material.emission_enabled = powered
        display_material.emission = Color(0.18, 0.58, 0.32)
        display_material.emission_energy_multiplier = 0.55 if powered else 0.0
    
    ## Short static and a 120 Hz hum under the spoken transmission.
    func _build_static() -> AudioStreamWAV:
        if _cached_static_stream != null:
            return _cached_static_stream
        var rate := 11025
        var sample_count := rate # 1 second
        var stream := AudioStreamWAV.new()
        stream.format = AudioStreamWAV.FORMAT_16_BITS
        stream.mix_rate = rate
        stream.stereo = false
        var rng := RandomNumberGenerator.new()
        rng.seed = 1977
        var bytes := PackedByteArray()
        bytes.resize(sample_count * 2)
        for i in sample_count:
            var t := float(i) / float(rate)
            # Fade in/out over the first and last 50 ms to avoid clicks.
            var fade := minf(minf(float(i), float(sample_count - 1 - i)) / 55.0, 1.0)
            var hum := sin(TAU * 120.0 * t) * 900.0
            var noise := rng.randf_range(-1.0, 1.0) * 4500.0
            bytes.encode_s16(i * 2, int((hum + noise) * fade))
        stream.data = bytes
        _cached_static_stream = stream
        return _cached_static_stream
    
    @onready var needle: MeshInstance3D = $UVCorrection/ScaleNeedle
    var warmup: Tween
    
    func animate_start() -> void:
        display_material.emission_energy_multiplier = 0
        indicator_material.emission_energy_multiplier = 0
        warmup = create_tween().set_parallel()
        warmup.tween_property(indicator_material, "emission_energy_multiplier", 1.8, .25)
        warmup.tween_property(display_material, "emission_energy_multiplier", .55, .6)
        warmup.tween_property(needle, "position:x", .117, .35)
        warmup.chain().tween_property(needle, "position:x", .035, .75).set_trans(Tween.TRANS_SINE)
    
    func finish_start() -> void:
        if warmup:
            warmup.kill()
        _set_powered(true)
        set_frequency(87.5)
    
    func set_frequency(mhz: float) -> void:
        needle.position.x = remap(mhz, 87.5, 90.0, .035, .12)
    ; Engine configuration file.
    ; It's best edited using the editor UI and not directly,
    ; since the parameters that go here are not all obvious.
    ;
    ; Format:
    ;   [section] ; section goes between []
    ;   param=value ; assign values to parameters
    
    config_version=5
    
    [application]
    
    config/name="The Last Frequency - Prototype"
    run/main_scene="res://scenes/menu/main_menu.tscn"
    config/features=PackedStringArray("4.8")
    
    [autoload]
    
    Settings="*res://scripts/settings.gd"
    Graphics="*res://scripts/graphics/graphics.gd"
    SceneTransition="*res://scripts/scene_transition.gd"
    
    [display]
    
    window/size/viewport_width=1280
    window/size/viewport_height=720
    window/size/window_width_override=1280
    window/size/window_height_override=720
    window/stretch/mode="canvas_items"
    window/stretch/aspect="expand"
    
    [input]
    
    move_forward={
    "deadzone": 0.2,
    "events": [Object(InputEventKey,
    "resource_local_to_scene": false,
    "resource_name": "",
    "device": 16,
    "window_id": 0,
    "alt_pressed": false,
    "shift_pressed": false,
    "ctrl_pressed": false,
    "meta_pressed": false,
    "pressed": false,
    "keycode": 0,
    "physical_keycode": 87,
    "key_label": 0,
    "unicode": 0,
    "location": 0,
    "echo": false,
    "script": null
    ), Object(InputEventKey,
    "resource_local_to_scene": false,
    "resource_name": "",
    "device": 16,
    "window_id": 0,
    "alt_pressed": false,
    "shift_pressed": false,
    "ctrl_pressed": false,
    "meta_pressed": false,
    "pressed": false,
    "keycode": 0,
    "physical_keycode": 4194320,
    "key_label": 0,
    "unicode": 0,
    "location": 0,
    "echo": false,
    "script": null
    )]
    }
    move_backward={
    "deadzone": 0.2,
    "events": [Object(InputEventKey,
    "resource_local_to_scene": false,
    "resource_name": "",
    "device": 16,
    "window_id": 0,
    "alt_pressed": false,
    "shift_pressed": false,
    "ctrl_pressed": false,
    "meta_pressed": false,
    "pressed": false,
    "keycode": 0,
    "physical_keycode": 83,
    "key_label": 0,
    "unicode": 0,
    "location": 0,
    "echo": false,
    "script": null
    ), Object(InputEventKey,
    "resource_local_to_scene": false,
    "resource_name": "",
    "device": 16,
    "window_id": 0,
    "alt_pressed": false,
    "shift_pressed": false,
    "ctrl_pressed": false,
    "meta_pressed": false,
    "pressed": false,
    "keycode": 0,
    "physical_keycode": 4194322,
    "key_label": 0,
    "unicode": 0,
    "location": 0,
    "echo": false,
    "script": null
    )]
    }
    move_left={
    "deadzone": 0.2,
    "events": [Object(InputEventKey,
    "resource_local_to_scene": false,
    "resource_name": "",
    "device": 16,
    "window_id": 0,
    "alt_pressed": false,
    "shift_pressed": false,
    "ctrl_pressed": false,
    "meta_pressed": false,
    "pressed": false,
    "keycode": 0,
    "physical_keycode": 65,
    "key_label": 0,
    "unicode": 0,
    "location": 0,
    "echo": false,
    "script": null
    ), Object(InputEventKey,
    "resource_local_to_scene": false,
    "resource_name": "",
    "device": 16,
    "window_id": 0,
    "alt_pressed": false,
    "shift_pressed": false,
    "ctrl_pressed": false,
    "meta_pressed": false,
    "pressed": false,
    "keycode": 0,
    "physical_keycode": 4194319,
    "key_label": 0,
    "unicode": 0,
    "location": 0,
    "echo": false,
    "script": null
    )]
    }
    move_right={
    "deadzone": 0.2,
    "events": [Object(InputEventKey,
    "resource_local_to_scene": false,
    "resource_name": "",
    "device": 16,
    "window_id": 0,
    "alt_pressed": false,
    "shift_pressed": false,
    "ctrl_pressed": false,
    "meta_pressed": false,
    "pressed": false,
    "keycode": 0,
    "physical_keycode": 68,
    "key_label": 0,
    "unicode": 0,
    "location": 0,
    "echo": false,
    "script": null
    ), Object(InputEventKey,
    "resource_local_to_scene": false,
    "resource_name": "",
    "device": 16,
    "window_id": 0,
    "alt_pressed": false,
    "shift_pressed": false,
    "ctrl_pressed": false,
    "meta_pressed": false,
    "pressed": false,
    "keycode": 0,
    "physical_keycode": 4194321,
    "key_label": 0,
    "unicode": 0,
    "location": 0,
    "echo": false,
    "script": null
    )]
    }
    run={
    "deadzone": 0.2,
    "events": [Object(InputEventKey,
    "resource_local_to_scene": false,
    "resource_name": "",
    "device": 16,
    "window_id": 0,
    "alt_pressed": false,
    "shift_pressed": false,
    "ctrl_pressed": false,
    "meta_pressed": false,
    "pressed": false,
    "keycode": 0,
    "physical_keycode": 4194325,
    "key_label": 0,
    "unicode": 0,
    "location": 0,
    "echo": false,
    "script": null
    )]
    }
    interact={
    "deadzone": 0.2,
    "events": [Object(InputEventKey,
    "resource_local_to_scene": false,
    "resource_name": "",
    "device": 16,
    "window_id": 0,
    "alt_pressed": false,
    "shift_pressed": false,
    "ctrl_pressed": false,
    "meta_pressed": false,
    "pressed": false,
    "keycode": 0,
    "physical_keycode": 69,
    "key_label": 0,
    "unicode": 0,
    "location": 0,
    "echo": false,
    "script": null
    )]
    }
    flashlight={
    "deadzone": 0.2,
    "events": [Object(InputEventKey,
    "resource_local_to_scene": false,
    "resource_name": "",
    "device": 16,
    "window_id": 0,
    "alt_pressed": false,
    "shift_pressed": false,
    "ctrl_pressed": false,
    "meta_pressed": false,
    "pressed": false,
    "keycode": 0,
    "physical_keycode": 70,
    "key_label": 0,
    "unicode": 0,
    "location": 0,
    "echo": false,
    "script": null
    )]
    }
    fullscreen={
    "deadzone": 0.2,
    "events": [Object(InputEventKey,
    "resource_local_to_scene": false,
    "resource_name": "",
    "device": 16,
    "window_id": 0,
    "alt_pressed": false,
    "shift_pressed": false,
    "ctrl_pressed": false,
    "meta_pressed": false,
    "pressed": false,
    "keycode": 0,
    "physical_keycode": 4194342,
    "key_label": 0,
    "unicode": 0,
    "location": 0,
    "echo": false,
    "script": null
    )]
    }
    toggle_fps={
    "deadzone": 0.2,
    "events": [Object(InputEventKey,
    "resource_local_to_scene": false,
    "resource_name": "",
    "device": 0,
    "window_id": 0,
    "alt_pressed": false,
    "shift_pressed": false,
    "ctrl_pressed": false,
    "meta_pressed": false,
    "pressed": false,
    "keycode": 0,
    "physical_keycode": 4194334,
    "key_label": 0,
    "unicode": 0,
    "location": 0,
    "echo": false,
    "script": null
    )]
    }
    
    [rendering]
    
    textures/vram_compression/import_etc2_astc=true
    renderer/rendering_method.mobile="forward_plus"
    anti_aliasing/quality/use_debanding=true
    environment/defaults/default_clear_color=Color(0.012, 0.012, 0.018, 1)
    anti_aliasing/quality/screen_space_aa=1
    occlusion_culling/use_occlusion_culling=true
    ✓ • 0ms

## Activity

    $ nl -ba scripts/world/chapter_one.gd | tail -127; cat scripts/player/player_controller.gd scripts/menu/pause_menu.gd; cat tests/chapter_one_check.gd; ls -al .github/workflows; cat build.sh; godot --version; rg -n 'Touch|ScreenDrag|Joypad|mobile|android' scripts scenes; cat docs/CHAPTER1_IMPLEMENTATION.md
       874            var shifted_position := family_photographs_body.position + Vector3(0, 0, 0.55)
       875            var tween := create_tween()
       876            tween.tween_property(family_photographs_body, "position:z", -.018, .12).as_relative()
       877            tween.tween_property(family_photographs_body, "position", shifted_position + Vector3(0,0,.025), 0.45) \
       878                .set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
       879            tween.tween_property(family_photographs_body, "position", shifted_position, .14)
       880        if is_instance_valid(hidden_button_body):
       881            hidden_button_body.visible=true
       882        if is_instance_valid(hidden_button_collision):
       883            hidden_button_collision.disabled=false
       884
       885    func _open_radio() -> void:
       886        if radio_panel == null:
       887            _build_radio_ui()
       888        radio_open=true
       889        radio_panel.visible=true
       890        add_to_group("modal_interaction")
       891        _update_radio_feedback()
       892
       893    func _close_radio() -> void:
       894        radio_open=false
       895        if radio_panel: radio_panel.visible=false
       896        remove_from_group("modal_interaction")
       897
       898    func _build_radio_ui() -> void:
       899        var layer:=CanvasLayer.new(); layer.layer=20; add_child(layer)
       900        radio_panel=PanelContainer.new(); radio_panel.set_anchors_preset(Control.PRESET_CENTER); radio_panel.position=Vector2(-250,-140); radio_panel.size=Vector2(500,280); radio_panel.visible=false; layer.add_child(radio_panel)
       901        var box:=VBoxContainer.new(); box.add_theme_constant_override("separation",16); radio_panel.add_child(box)
       902        var title:=Label.new(); title.text="RECEPTOR DE ONDA CORTA"; title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; box.add_child(title)
       903        radio_readout=Label.new(); radio_readout.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; radio_readout.add_theme_font_size_override("font_size",28); box.add_child(radio_readout)
       904        radio_meter=ProgressBar.new(); radio_meter.max_value=100; radio_meter.show_percentage=false; box.add_child(radio_meter)
       905        var controls:=Label.new(); controls.text="← / → o A / D: sintonizar\nEnter / Esc: cerrar"; controls.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; box.add_child(controls)
       906
       907    func _update_radio_feedback() -> void:
       908        if not radio_panel: return
       909        hidden_radio.set_frequency(tuned_frequency)
       910        var distance:=absf(tuned_frequency-float(CHAPTER_TRANSMISSION.get("frequency_mhz")))
       911        var strength:=clampf(1.0-distance/0.75,0.0,1.0)
       912        var locked:=distance <= float(CHAPTER_TRANSMISSION.get("tolerance_mhz"))
       913        radio_meter.value=strength*100.0
       914        radio_readout.text="%.1f MHz   •   %s" % [tuned_frequency, "SEÑAL" if locked else ("INTERFERENCIA" if strength>0.15 else "ESTÁTICA")]
       915        if locked and not flags.correct_frequency_found and _transmission_conditions_met():
       916            flags.correct_frequency_found=true
       917            if is_instance_valid(hidden_radio):
       918                hidden_radio.play_transmission(str(CHAPTER_TRANSMISSION.get("subtitles")))
       919            _close_radio()
       920
       921    func _transmission_conditions_met() -> bool:
       922        for flag in CHAPTER_TRANSMISSION.get("required_flags") as PackedStringArray:
       923            if not bool(flags.get(flag, false)):
       924                return false
       925        return true
       926
       927    func _play_ending() -> void:
       928        var player := get_parent().get_node("Player")
       929        player.process_mode = Node.PROCESS_MODE_DISABLED
       930        player.get_node("UI").hide()
       931        var layer := CanvasLayer.new()
       932        layer.name = "ChapterEnding"
       933        layer.layer = 19 # Keep pause controls above the ending.
       934        add_child(layer)
       935        var black := ColorRect.new()
       936        black.color = Color(0, 0, 0, 0)
       937        black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
       938        layer.add_child(black)
       939        var message := Label.new()
       940        message.text = "Desde abajo: «Brian... ¿estás ahí?»\n\nLa radio se enciende a tu espalda.\n\nNO DEBERÍAS HABER VUELTO."
       941        message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
       942        message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
       943        message.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
       944        layer.add_child(message)
       945
       946        var sequence := create_tween()
       947        sequence.tween_interval(3.0)
       948        sequence.tween_property(black, "color:a", 1.0, 2.5)
       949        sequence.tween_interval(2.0)
       950        sequence.tween_callback(message.hide)
       951        sequence.tween_callback(get_parent().get_node("PauseMenu").show_chapter_end)
       952
       953    var reveal: Camera3D
       954    var reveal_tween: Tween
       955
       956    func _restore_power() -> void:
       957        var box := get_node("Fuse box")
       958        var fuse := Node3D.new()
       959        box.add_child(fuse)
       960        _build_fuse(fuse)
       961        fuse.position = Vector3(-.14,.015,-.035)
       962        fuse.rotation.x = PI / 2
       963        var sequence := create_tween()
       964        sequence.tween_property(fuse, "position:x", -.28, .22)
       965        sequence.tween_property(box.get_node("Handle"), "rotation:z", .65, .12)
       966        sequence.tween_method(_light_level, 0.0, .62, .09)
       967        sequence.tween_method(_light_level, .62, .13, .11)
       968        sequence.tween_method(_light_level, .13, 1.0, .38).set_trans(Tween.TRANS_SINE)
       969
       970    func _start_reveal() -> void:
       971        add_to_group("modal_interaction")
       972        var player := get_parent().get_node("Player")
       973        player.get_node("UI/Crosshair").hide()
       974        player.get_node("UI/Prompt").hide()
       975        reveal = Camera3D.new()
       976        reveal.fov = 40
       977        hidden_radio.add_child(reveal)
       978        reveal.position = Vector3(.15,.29,.73)
       979        reveal.look_at(hidden_radio.global_position + Vector3(0,.125,.08))
       980        reveal.make_current()
       981        hidden_radio.animate_start()
       982        reveal_tween = create_tween()
       983        if get_node("/root/Settings").get("camera_motion"):
       984            reveal_tween.tween_property(reveal, "position", Vector3(.12,.257,.60), 2).set_trans(Tween.TRANS_SINE)
       985        else:
       986            reveal_tween.tween_interval(2)
       987        reveal_tween.tween_callback(_finish_reveal)
       988
       989    func _finish_reveal() -> void:
       990        if not is_instance_valid(reveal):
       991            return
       992        reveal_tween.kill()
       993        hidden_radio.finish_start()
       994        var player := get_parent().get_node("Player")
       995        player.get_node("CameraPivot/Camera3D").make_current()
       996        player.get_node("UI/Crosshair").show()
       997        player.get_node("UI/Prompt").show()
       998        reveal.queue_free()
       999        reveal = null
      1000        remove_from_group("modal_interaction")
    class_name PlayerController
    extends CharacterBody3D
    ## First-person player controller: WASD movement with acceleration,
    ## gravity, mouse capture handling and interaction dispatch.
    ## All tuning parameters are exported for inspector editing.
    
    @export_group("Movement")
    @export var walk_speed: float = 3.0
    @export var sprint_speed: float = 4.8
    @export var acceleration: float = 12.0
    @export var deceleration: float = 14.0
    @export var gravity: float = 18.0
    
    @export_group("Body")
    ## Total capsule height in metres (feet to head).
    @export var player_height: float = 1.7
    ## Height of the camera pivot above the player origin (feet level).
    @export var camera_height: float = 1.58
    
    @export_group("Interaction")
    @export var interaction_prompt_prefix: String = "[E] "
    
    @onready var collision_shape: CollisionShape3D = $CollisionShape3D
    @onready var camera_pivot: Node3D = $CameraPivot
    @onready var camera: Camera3D = $CameraPivot/Camera3D
    @onready var interaction_ray: RayCast3D = $CameraPivot/Camera3D/InteractionRay
    @onready var hud: PlayerHud = $UI
    @onready var thought_voice: AudioStreamPlayer = $ThoughtVoice
    var _last_prompt_text := ""
    
    func _ready() -> void:
        add_to_group("player_voice")
        _apply_body_dimensions()
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    
    func narrate_thought(stream: AudioStream, subtitles: String) -> void:
        if stream == null:
            return
        thought_voice.stop()
        thought_voice.stream = stream
        thought_voice.play()
        hud.show_message(subtitles, maxf(2.5, stream.get_length() + 0.5))
    
    func stop_thought() -> void:
        thought_voice.stop()
    
    func _apply_body_dimensions() -> void:
        var capsule := collision_shape.shape as CapsuleShape3D
        if capsule != null:
            capsule.height = player_height
        collision_shape.position.y = player_height * 0.5
        camera_pivot.position.y = camera_height
    
    func _physics_process(delta: float) -> void:
        var modal_active := get_tree().has_group("modal_interaction")
        if interaction_ray.enabled == modal_active:
            interaction_ray.enabled = not modal_active
        if modal_active:
            velocity = Vector3.ZERO
            _set_interaction_prompt("")
            return
        if not is_on_floor():
            velocity.y -= gravity * delta
        else:
            velocity.y = 0.0
    
        # get_vector already clamps to a unit circle, so diagonals stay normalized.
        var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
        var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
        var target_speed := sprint_speed if Input.is_action_pressed("run") else walk_speed
        var target_velocity := direction * target_speed
        var rate := acceleration if direction != Vector3.ZERO else deceleration
    
        velocity.x = move_toward(velocity.x, target_velocity.x, rate * delta)
        velocity.z = move_toward(velocity.z, target_velocity.z, rate * delta)
    
        move_and_slide()
        _update_interaction_prompt()
    
    func _unhandled_input(event: InputEvent) -> void:
        if get_tree().has_group("modal_interaction"):
            return
        # Esc is owned by the pause menu (it opens the menu and releases the
        # cursor); this controller only recaptures the mouse on click.
        if event is InputEventMouseButton and event.pressed \
                and event.button_index == MOUSE_BUTTON_LEFT \
                and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
            return
        # Event-driven dispatch: is_action_pressed() ignores key echo events, so a
        # single prolonged key press triggers exactly one interaction.
        if event.is_action_pressed("interact"):
            _try_interact()
    
    func _try_interact() -> void:
        var target := _get_interact_target()
        if target != null:
            target.interact(self)
    
    ## Duck-typed check: any collider exposing interact() qualifies, so the player
    ## never depends on concrete interactable classes.
    func _get_interact_target() -> Node:
        if not interaction_ray.is_colliding():
            return null
        var collider := interaction_ray.get_collider()
        if collider != null and collider.has_method("interact"):
            return collider
        return null
    
    func _update_interaction_prompt() -> void:
        var target := _get_interact_target()
        if target == null:
            _set_interaction_prompt("")
            return
        var label := "Interactuar"
        if "interaction_text" in target:
            label = str(target.get("interaction_text"))
        _set_interaction_prompt(interaction_prompt_prefix + label)
    
    func _set_interaction_prompt(text: String) -> void:
        if text == _last_prompt_text:
            return
        _last_prompt_text = text
        hud.set_interaction_prompt(text)
    extends CanvasLayer
    ## In-game pause menu. Esc opens it and freezes the world (Continuar or
    ## Esc resumes), Menú principal discards the run and returns to the boot
    ## menu, Salir quits the game. Runs with PROCESS_MODE_ALWAYS so it keeps
    ## receiving input while the tree is paused.
    
    const MENU_SCENE := "res://scenes/menu/main_menu.tscn"
    
    @onready var continue_button: Button = $Panel/Center/ContentCenter/Box/ContinueButton
    @onready var settings_button: Button = $Panel/Center/ContentCenter/Box/SettingsButton
    @onready var pause_content: Control = $Panel/Center
    @onready var settings_content: Control = $Panel/SettingsCenter
    @onready var brightness_slider: HSlider = $Panel/SettingsCenter/SettingsBox/BrightnessRow/BrightnessSlider
    @onready var brightness_value: Label = $Panel/SettingsCenter/SettingsBox/BrightnessRow/BrightnessValue
    @onready var quality_option: OptionButton = $Panel/SettingsCenter/SettingsBox/QualityRow/QualityOption
    @onready var render_scale_option: OptionButton = $Panel/SettingsCenter/SettingsBox/RenderRow/RenderScaleOption
    @onready var window_size_option: OptionButton = $Panel/SettingsCenter/SettingsBox/WindowRow/WindowSizeOption
    @onready var fullscreen_toggle: CheckButton = $Panel/SettingsCenter/SettingsBox/FullscreenRow/FullscreenToggle
    @onready var vsync_toggle: CheckButton = $Panel/SettingsCenter/SettingsBox/VsyncRow/VsyncToggle
    @onready var motion_toggle: CheckButton = $Panel/SettingsCenter/SettingsBox/MotionRow/MotionToggle
    @onready var fps_toggle: CheckButton = $Panel/SettingsCenter/SettingsBox/FpsRow/FpsToggle
    
    var is_open := false
    var chapter_finished := false
    
    func _ready() -> void:
        _populate_settings_options()
        _sync_settings_controls()
        Settings.changed.connect(_sync_settings_controls)
    
    func _input(event: InputEvent) -> void:
        if not is_open or not event.is_action_pressed("ui_cancel"):
            return
        if settings_content.visible:
            _on_settings_back_pressed()
        else:
            close()
        get_viewport().set_input_as_handled()
    
    func _unhandled_input(event: InputEvent) -> void:
        if not is_open and event.is_action_pressed("ui_cancel"):
            open()
            get_viewport().set_input_as_handled()
    
    func show_chapter_end() -> void:
        chapter_finished = true
        $Panel/Center/ContentCenter/Box/Title.text = "Fin del capítulo 1"
        continue_button.hide()
        settings_button.hide()
        open()
    
    func open() -> void:
        if is_open:
            return
        is_open = true
        visible = true
        pause_content.visible = true
        settings_content.visible = false
        var player := get_parent().get_node_or_null("Player") as CharacterBody3D
        if player != null:
            player.velocity = Vector3.ZERO
        get_tree().paused = true
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
        if chapter_finished:
            $Panel/Center/ContentCenter/Box/MenuButton.grab_focus()
        else:
            continue_button.grab_focus()
    
    func close() -> void:
        if not is_open or chapter_finished:
            return
        is_open = false
        visible = false
        get_tree().paused = false
        get_viewport().gui_release_focus()
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    
    func _on_settings_pressed() -> void:
        pause_content.visible = false
        settings_content.visible = true
        quality_option.grab_focus()
    
    func _on_settings_back_pressed() -> void:
        settings_content.visible = false
        pause_content.visible = true
        settings_button.grab_focus()
    
    func _populate_settings_options() -> void:
        quality_option.clear()
        for id: String in Settings.QUALITY_IDS:
            quality_option.add_item(str(Settings.QUALITY_LABELS[id]))
        render_scale_option.clear()
        for label: String in Settings.RENDER_SCALE_LABELS:
            render_scale_option.add_item(label)
        window_size_option.clear()
        for size: Vector2i in Settings.WINDOW_SIZES:
            window_size_option.add_item("%dx%d" % [size.x, size.y])
    
    func _sync_settings_controls() -> void:
        brightness_slider.value = Settings.brightness
        brightness_value.text = "%.2f" % Settings.brightness
        quality_option.select(maxi(Settings.QUALITY_IDS.find(Settings.quality), 0))
        render_scale_option.select(_render_scale_index(Settings.render_scale))
        window_size_option.select(maxi(Settings.WINDOW_SIZES.find(Settings.window_size), 0))
        fullscreen_toggle.set_pressed_no_signal(Settings.fullscreen)
        vsync_toggle.set_pressed_no_signal(Settings.vsync)
        motion_toggle.set_pressed_no_signal(Settings.camera_motion)
        fps_toggle.set_pressed_no_signal(Settings.show_fps)
    
    func _render_scale_index(value: float) -> int:
        for i in Settings.RENDER_SCALES.size():
            if absf(Settings.RENDER_SCALES[i] - value) < 0.001:
                return i
        return 0
    
    func _on_brightness_changed(value: float) -> void:
        Settings.set_brightness(value)
        brightness_value.text = "%.2f" % value
    
    func _on_quality_selected(index: int) -> void:
        if index >= 0 and index < Settings.QUALITY_IDS.size():
            Settings.set_quality(Settings.QUALITY_IDS[index])
    
    func _on_render_scale_selected(index: int) -> void:
        if index >= 0 and index < Settings.RENDER_SCALES.size():
            Settings.set_render_scale(Settings.RENDER_SCALES[index])
    
    func _on_window_size_selected(index: int) -> void:
        if index >= 0 and index < Settings.WINDOW_SIZES.size():
            Settings.set_window_size(Settings.WINDOW_SIZES[index])
    
    func _on_fullscreen_toggled(toggled_on: bool) -> void:
        Settings.set_fullscreen(toggled_on)
    
    func _on_vsync_toggled(toggled_on: bool) -> void:
        Settings.set_vsync(toggled_on)
    
    func _on_fps_toggled(toggled_on: bool) -> void:
        Settings.set_show_fps(toggled_on)
    
    func _on_continue_pressed() -> void:
        close()
    
    func _on_main_menu_pressed() -> void:
        # Unpause first: the menu scene must not inherit the paused state.
        get_tree().paused = false
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
        SceneTransition.change_scene(MENU_SCENE)
    
    func _on_quit_pressed() -> void:
        SceneTransition.quit_game()
    
    func _on_motion_toggled(toggled_on: bool) -> void:
        Settings.set_camera_motion(toggled_on)
    extends SceneTree
    ## Run with --headless --fixed-fps 60 -s res://tests/chapter_one_check.gd
    
    const AudioTeardown = preload("res://scripts/audio_teardown.gd")
    var errors: Array[String] = []
    
    func _initialize() -> void:
        _run.call_deferred()
    
    func _run() -> void:
        var intro = load("res://scripts/menu/intro_cinematic.gd")
        for explore in [false, true]:
            intro.recap_pending = explore
            var scene := (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
            root.add_child(scene)
            await process_frame
            var chapter := scene.get_node("ChapterOne")
            var hud := scene.get_node("Player/UI")
            var voice := scene.get_node("Player/ThoughtVoice") as AudioStreamPlayer
            _check(hud.active_message_text.contains("mujer") == explore and not intro.recap_pending, "intro recap")
            if explore:
                chapter.get_node("Keys").interact(null)
                _check(hud.active_message_text.contains("llaves"), "keys")
                chapter.get_node("Dinner").interact(null)
                _check(hud.active_message_text.contains("platos"), "dinner")
                chapter.get_node("Family photographs").interact(null)
                _check(chapter.photo_view.get_node("Print").texture == chapter.FAMILY_PHOTO, "family preview")
                _photo_key(KEY_E)
                chapter.get_node("Brian photograph").interact(null)
                _check(chapter.photo_view.get_node("Print").texture == chapter.BRIAN_PHOTO, "river preview")
                _check(chapter.photo_view.get_node("Caption").text.contains("tinta"), "matching drawings")
                _photo_key(KEY_ESCAPE)
                chapter.get_node("Research notebook").interact(null)
                _check(not chapter.flags.photographs_examined and not chapter.flags.research_note_read, "early exploration")
                chapter._process(90)
                _check(chapter.hint_level == 0, "reading suppressed hints")
            await create_timer(10).timeout
            chapter.get_node("Fuse box").interact(null)
            _check(not chapter.flags.power_restored, "missing fuse")
            hud._on_message_timeout(hud.active_message_id)
            chapter.hint_elapsed = 44.9
            paused = true
            await create_timer(.3).timeout
            _check(chapter.hint_level == 0, "pause suspended hints")
            paused = false
            await create_timer(.3).timeout
            _check(chapter.hint_level == 1 and hud.active_message_text.contains("repuesto"), "first hint")
            if explore:
                voice.stop()
                hud._on_message_timeout(hud.active_message_id)
                chapter._process(45.0)
                _check(chapter.hint_level == 2 and hud.active_message_text.contains("escritorio"), "second hint")
                voice.stop()
                hud._on_message_timeout(hud.active_message_id)
                chapter._process(90.0)
                _check(hud.active_message_text.is_empty(), "exhausted hints repeated")
            chapter.get_node("Spare fuse").interact(null)
            await create_timer(.05).timeout
            _check(chapter.hint_objective == "power" and chapter.hint_level == 0, "obsolete hints")
            chapter.get_node("Fuse box").interact(null)
            await create_timer(1.3).timeout
            _check(hud.active_message_text == "No deberías haber vuelto.", "first warning")
            await create_timer(2.9).timeout
            chapter.get_node("Research notebook").interact(null)
            _check(hud.active_message_text.contains("mamá") and hud.active_message_text.contains("88,7"), "parents and frequency")
            chapter.on_hidden_radio_interacted()
            _check(chapter.radio_open, "tuner unlocked")
            chapter.tuned_frequency = 88.7
            chapter._update_radio_feedback()
            _check(not voice.playing and hud.active_message_text.contains("marco"), "transmission interrupts thoughts")
            _check(chapter.hidden_radio.voice_player.stream.resource_path.ends_with("radio_call.wav"), "second audio")
            chapter.get_node("Hidden panel").interact(null)
            _check(not chapter.flags.hidden_access_revealed, "panel bypass")
            chapter.get_node("Family photographs").interact(null)
            _photo_key(KEY_ESCAPE)
            _check(not chapter.flags.hidden_button_found and not paused, "cancel frame")
            chapter.get_node("Family photographs").interact(null)
            _photo_key(KEY_E)
            _check(chapter.flags.hidden_button_found, "button exposed")
            chapter.get_node("Hidden button").interact(null)
            _check(chapter.flags.hidden_access_revealed and hud.active_message_text.contains("apagarla"), "note at stairs")
            chapter.get_node("Basement stair").interact(null)
            _check(chapter.flags.chapter_completed, "chapter ending")
            scene.queue_free()
            await process_frame
        if not await AudioTeardown.drain(self):
            quit(1)
            return
        for error in errors: push_error(error)
        if errors.is_empty(): print("[chapter1] PASS")
        quit(0 if errors.is_empty() else 1)
    
    func _check(condition: bool, detail: String) -> void:
        if not condition: errors.append(detail)
    
    func _photo_key(code: Key) -> void:
        var event := InputEventKey.new()
        event.keycode = code
        event.physical_keycode = code
        event.pressed = true
        root.push_input(event)
        event.pressed = false
        root.push_input(event)
    total 12
    drwxrwxr-x 2 lucho lucho 4096 Dec 17 11:04 .
    drwxrwxr-x 3 lucho lucho 4096 Dec 17 11:04 ..
    -rw-rw-r-- 1 lucho lucho 1755 Dec 17 17:59 pages.yml
    #!/usr/bin/env bash
    set -euo pipefail
    
    usage() {
        cat <<'HELP'
    Usage: ./build.sh (--windows | --linux | --android | --all) ... [--debug]
    
    Combine platform flags to export any subset. Release builds go to dist/
    and debug builds to dist/debug/. Set GODOT to override the Godot executable.
    HELP
    }
    
    windows=false
    linux=false
    android=false
    mode=release
    for flag in "$@"; do
        case "$flag" in
            --windows) windows=true ;;
            --linux) linux=true ;;
            --android) android=true ;;
            --all) windows=true; linux=true; android=true ;;
            --debug) mode=debug ;;
            -h|--help) usage; exit 0 ;;
            *) echo "Unknown flag: $flag" >&2; usage >&2; exit 2 ;;
        esac
    done
    
    if ! ($windows || $linux || $android); then
        usage >&2
        exit 2
    fi
    
    godot=${GODOT:-godot}
    if ! command -v "$godot" >/dev/null; then
        echo "Cannot find $godot. Set GODOT to the Godot editor executable." >&2
        exit 1
    fi
    
    root=$(cd "$(dirname "$0")" && pwd)
    out="$root/dist"
    if [[ $mode == debug ]]; then
        out="$out/debug"
    fi
    mkdir -p "$out"
    if [[ ! -e "$root/export_presets.cfg" ]]; then
        cp "$root/tools/export_presets.cfg.example" "$root/export_presets.cfg"
    fi
    
    "$godot" --headless --path "$root" --import
    
    build() {
        local preset=$1 target="$out/the-last-frequency.$2"
        shift 2
        echo "Building $preset ($mode)"
        "$godot" --headless --path "$root" "$@" "--export-$mode" "$preset" "$target"
        echo "Built $target"
    }
    
    if $windows; then
        build "Windows Desktop" exe
    fi
    if $linux; then
        build Linux x86_64
    fi
    if $android; then
        options=()
        if [[ ! -d "$root/android/build" ]]; then
            options+=(--install-android-build-template)
        fi
        build Android apk "${options[@]}"
    fi
    4.8.stable.official.6b1d9928d
    scripts/menu/intro_cinematic.gd:36:    elif event is InputEventJoypadButton and event.pressed:
    # Capítulo 1 — estado de implementación
    
    [Seguimiento de las cinco mejoras del episodio 1](CHAPTER1_PROGRESS.md)
    
    La partida empieza en el patio. Mirá la puerta principal y presioná E para abrirla o cerrarla desde cualquiera de los dos lados. Si Brian bloquea el cierre, la puerta vuelve a abrirse. Se puede salir y volver a entrar sin perder el progreso de la partida.
    
    `arrival.tscn` hereda de `main.tscn` y solo cambia la posición inicial del jugador. Las dos escenas comparten la fachada, el patio y el interior. El primer ingreso activa el resumen si se omitió la intro. El tiempo de las pistas se detiene en el patio.
    
    El farol del porche arranca apagado. Tanto la luz como el brillo del vidrio se activan al restablecer la corriente en el tablero de la cocina. Los interiores combinan paredes de revoque mate y cielorrasos de machimbre pintado.
    
    La planta de `scripts/world/house_layout.gd` define los ambientes y los límites de recuperación. La sala de entrada da a un pasillo de 1,6 × 5 m con cocina a la izquierda, fotos a la derecha y estudio al fondo. El panel abre hacia una escalera con dos descansos. La prueba `house_check` desactiva las barreras de respaldo y la recuperación para controlar la arquitectura. Al final provoca una caída deliberada para probar la recuperación, que registra una advertencia.
    
    `scripts/world/chapter_one.gd` crea el contenido y centraliza el estado narrativo; `scripts/world/chapter_prop.gd` adapta las interacciones al contrato `interact(actor)` existente. El menú, el jugador, la linterna, el HUD y la pausa siguen siendo los sistemas originales. La radio ya no aparece en la primera habitación: está en el estudio.
    
    La introducción de 20 segundos usa `assets/videos/intro.ogv`, convertido desde el MP4 de la misma carpeta. Los subtítulos siguen el reloj del video desde el segundo 9. Si se omite, Brian recuerda el mensaje al entrar a la casa. La voz del celular se reproduce por separado y el volumen del video baja durante el mensaje. Las llaves y la mesa son interacciones opcionales.
    
    Instalar el fusible activa la advertencia de la radio. El cuaderno muestra dos registros de 88,7 MHz y habilita la sintonía. Al encontrar la señal, la voz indica revisar la foto familiar. Las dos fotos del pasillo se amplían con E. Al ver ambas, Brian reconoce la tinta azul. Después de la transmisión, E en la vista familiar desplaza el marco y Esc cancela. El botón abre el panel y revela la nota «Ya no podemos apagarla». Las escaleras conducen al cierre y al menú de salida.
    
    Cada objetivo tiene dos pensamientos de ayuda, separados por 45 segundos de exploración activa. La pausa, la lectura y las voces suspenden la cuenta. El cambio de objetivo descarta las ayudas anteriores.
    
    ## Validación
    
    La [guía de voces](../VOICES.md) enumera los audios y sus textos. Ejecutá la prueba de la intro en tiempo real para verificar la reproducción completa y el salto.
    
    ```sh
    godot --headless --path . -s res://tests/intro_voice_check.gd
    godot --headless --path . --fixed-fps 60 -s res://tests/arrival_check.gd
    godot --headless --path . --fixed-fps 60 -s res://tests/house_check.gd
    godot --headless --path . --fixed-fps 60 -s res://tests/chapter_one_check.gd
    godot --headless --path . --fixed-fps 60 -s res://tests/reveal_check.gd
    godot --headless --path . --fixed-fps 60 -s res://tests/ux_regressions_check.gd
    ```
    
    Queda por validar con una primera partida sin guía si se entienden el motivo del regreso y la investigación de los padres. Registrar tiempos y bloqueos en el checklist.
    ✓ • 0ms

## Activity

    $ cat scripts/player/player_camera.gd scripts/player/flashlight.gd scripts/menu/pause_menu.gd; cat scripts/world/house_layout.gd; cat scripts/world/storm.gd; cat scripts/menu/intro_cinematic.gd; cat resources/transmissions/chapter_one_call.tres; rg -n 'objetivo|88,7|enemig|pista|sintonía|03:17' STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md | head -60; cat tests/arrival_check.gd
    class_name PlayerCamera
    extends Node3D
    ## Camera pivot: owns the pitch axis (this node) while yaw is applied to the
    ## player body, keeping the two look axes fully independent. Also applies the
    ## configured FOV to the Camera3D child.
    
    @export var mouse_sensitivity: float = 0.002
    @export var fov: float = 75.0
    @export var pitch_limit_degrees: float = 82.0
    
    @onready var settings := get_node("/root/Settings")
    @onready var flashlight := $Camera3D/Flashlight as PlayerFlashlight
    @onready var camera: Camera3D = $Camera3D
    
    var _pitch := 0.0
    var stride := 0.0
    var breath := 0.0
    var lag := Vector2.ZERO
    var roll := 0.0
    var gait := 0.0
    
    func _ready() -> void:
        camera.fov = fov
    
    func _unhandled_input(event: InputEvent) -> void:
        if get_tree().has_group("modal_interaction"):
            return
        if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
            apply_look(event.relative)
    
    func apply_look(relative: Vector2) -> void:
        lag += Vector2(relative.y, relative.x) * mouse_sensitivity * 0.45
        var player := get_parent() as Node3D
        if player != null:
            player.rotate_y(-relative.x * mouse_sensitivity)
        _pitch = clampf(_pitch - relative.y * mouse_sensitivity,
                deg_to_rad(-pitch_limit_degrees), deg_to_rad(pitch_limit_degrees))
        rotation.x = _pitch
    
    func _process(delta: float) -> void:
        var player := get_parent() as PlayerController
        if not player.is_physics_processing():
            return
        var active := not get_tree().has_group("modal_interaction")
        var speed := player.get_real_velocity().slide(Vector3.UP).length() if active and player.is_on_floor() else 0.0
        var blend := 1.0 - exp(-12.0 * delta)
        gait = lerpf(gait, minf(speed / player.walk_speed, 1.6), blend)
        var sprint := smoothstep(1.0, 1.6, gait)
        stride += delta * (5.7 + 2.7 * sprint)
        breath += delta * 1.65
        lag = lag.limit_length(deg_to_rad(5.0)).lerp(Vector2.ZERO, blend)
        roll = lerpf(roll, clampf(lag.x * 0.5, -0.034, 0.034), blend)
        var sway := sin(stride) * gait
        var bounce := -cos(2.0 * stride) * gait
        var idle := sin(breath) * maxf(0, 1.0 - gait) if active else 0.0
        var enabled := bool(settings.get("camera_motion"))
        var offset := Vector3(sway * .023, bounce * .026 + idle * .005, 0)
        camera.position = camera.position.lerp(offset, blend) if enabled else Vector3.ZERO
        camera.rotation = Vector3(-sprint * .018, 0, clampf(roll + sway * .006, -.034, .034)) if enabled else Vector3.ZERO
        camera.fov = fov + sprint * 6.0 if enabled else fov
        var motion := Vector2(bounce * .016 + idle * .004, sway * .018) + lag
        flashlight.apply_motion(motion if enabled else motion * .25, delta)
    class_name PlayerFlashlight
    extends SpotLight3D
    ## Flashlight toggled with F. Light parameters (colour, energy, range, cone
    ## angle, shadows) use the built-in SpotLight3D inspector properties.
    
    @export var toggle_action: StringName = &"flashlight"
    @export var starts_on: bool = true
    
    @onready var low_quality_beam: MeshInstance3D = get_node_or_null("LowQualityBeam") as MeshInstance3D
    
    @onready var base_energy := light_energy
    @onready var aim := $"../InteractionRay" as RayCast3D
    var startup := 1.0
    
    func _ready() -> void:
        visible = starts_on
        var graphics := get_node_or_null("/root/Graphics")
        if graphics != null:
            apply_quality_profile(graphics.get("profile"))
    
    func _unhandled_input(event: InputEvent) -> void:
        if get_tree().has_group("modal_interaction"):
            return
        if event.is_action_pressed(toggle_action):
            toggle()
    
    func toggle() -> void:
        set_enabled(not visible)
        if visible:
            startup = 0.0
            light_energy = 0.0
    
    func apply_quality_profile(profile: Dictionary) -> void:
        if low_quality_beam == null:
            return
        low_quality_beam.visible = visible and not bool(profile.get("volumetric_fog", true))
    
    func _sync_low_quality_beam() -> void:
        if low_quality_beam == null:
            return
        var graphics := get_node_or_null("/root/Graphics")
        if graphics != null:
            apply_quality_profile(graphics.get("profile"))
    
    func apply_motion(motion: Vector2, delta: float) -> void:
        if not visible:
            return
        startup = minf(1.0, startup + delta / .12)
        rotation = Vector3(motion.x - (1.0 - startup) * .075, motion.y, 0)
        var distance := aim.global_position.distance_to(aim.get_collision_point()) if aim.is_colliding() else 3.0
        var target := base_energy * lerpf(.32, 1.0, smoothstep(.3, 1.65, distance))
        light_energy = lerpf(light_energy, target * startup, 1.0 - exp(-32.0 * delta))
    
    func set_enabled(value: bool) -> void:
        visible = value
        startup = 1.0
        light_energy = base_energy
        rotation = Vector3.ZERO
        _sync_low_quality_beam()
    extends CanvasLayer
    ## In-game pause menu. Esc opens it and freezes the world (Continuar or
    ## Esc resumes), Menú principal discards the run and returns to the boot
    ## menu, Salir quits the game. Runs with PROCESS_MODE_ALWAYS so it keeps
    ## receiving input while the tree is paused.
    
    const MENU_SCENE := "res://scenes/menu/main_menu.tscn"
    
    @onready var continue_button: Button = $Panel/Center/ContentCenter/Box/ContinueButton
    @onready var settings_button: Button = $Panel/Center/ContentCenter/Box/SettingsButton
    @onready var pause_content: Control = $Panel/Center
    @onready var settings_content: Control = $Panel/SettingsCenter
    @onready var brightness_slider: HSlider = $Panel/SettingsCenter/SettingsBox/BrightnessRow/BrightnessSlider
    @onready var brightness_value: Label = $Panel/SettingsCenter/SettingsBox/BrightnessRow/BrightnessValue
    @onready var quality_option: OptionButton = $Panel/SettingsCenter/SettingsBox/QualityRow/QualityOption
    @onready var render_scale_option: OptionButton = $Panel/SettingsCenter/SettingsBox/RenderRow/RenderScaleOption
    @onready var window_size_option: OptionButton = $Panel/SettingsCenter/SettingsBox/WindowRow/WindowSizeOption
    @onready var fullscreen_toggle: CheckButton = $Panel/SettingsCenter/SettingsBox/FullscreenRow/FullscreenToggle
    @onready var vsync_toggle: CheckButton = $Panel/SettingsCenter/SettingsBox/VsyncRow/VsyncToggle
    @onready var motion_toggle: CheckButton = $Panel/SettingsCenter/SettingsBox/MotionRow/MotionToggle
    @onready var fps_toggle: CheckButton = $Panel/SettingsCenter/SettingsBox/FpsRow/FpsToggle
    
    var is_open := false
    var chapter_finished := false
    
    func _ready() -> void:
        _populate_settings_options()
        _sync_settings_controls()
        Settings.changed.connect(_sync_settings_controls)
    
    func _input(event: InputEvent) -> void:
        if not is_open or not event.is_action_pressed("ui_cancel"):
            return
        if settings_content.visible:
            _on_settings_back_pressed()
        else:
            close()
        get_viewport().set_input_as_handled()
    
    func _unhandled_input(event: InputEvent) -> void:
        if not is_open and event.is_action_pressed("ui_cancel"):
            open()
            get_viewport().set_input_as_handled()
    
    func show_chapter_end() -> void:
        chapter_finished = true
        $Panel/Center/ContentCenter/Box/Title.text = "Fin del capítulo 1"
        continue_button.hide()
        settings_button.hide()
        open()
    
    func open() -> void:
        if is_open:
            return
        is_open = true
        visible = true
        pause_content.visible = true
        settings_content.visible = false
        var player := get_parent().get_node_or_null("Player") as CharacterBody3D
        if player != null:
            player.velocity = Vector3.ZERO
        get_tree().paused = true
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
        if chapter_finished:
            $Panel/Center/ContentCenter/Box/MenuButton.grab_focus()
        else:
            continue_button.grab_focus()
    
    func close() -> void:
        if not is_open or chapter_finished:
            return
        is_open = false
        visible = false
        get_tree().paused = false
        get_viewport().gui_release_focus()
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    
    func _on_settings_pressed() -> void:
        pause_content.visible = false
        settings_content.visible = true
        quality_option.grab_focus()
    
    func _on_settings_back_pressed() -> void:
        settings_content.visible = false
        pause_content.visible = true
        settings_button.grab_focus()
    
    func _populate_settings_options() -> void:
        quality_option.clear()
        for id: String in Settings.QUALITY_IDS:
            quality_option.add_item(str(Settings.QUALITY_LABELS[id]))
        render_scale_option.clear()
        for label: String in Settings.RENDER_SCALE_LABELS:
            render_scale_option.add_item(label)
        window_size_option.clear()
        for size: Vector2i in Settings.WINDOW_SIZES:
            window_size_option.add_item("%dx%d" % [size.x, size.y])
    
    func _sync_settings_controls() -> void:
        brightness_slider.value = Settings.brightness
        brightness_value.text = "%.2f" % Settings.brightness
        quality_option.select(maxi(Settings.QUALITY_IDS.find(Settings.quality), 0))
        render_scale_option.select(_render_scale_index(Settings.render_scale))
        window_size_option.select(maxi(Settings.WINDOW_SIZES.find(Settings.window_size), 0))
        fullscreen_toggle.set_pressed_no_signal(Settings.fullscreen)
        vsync_toggle.set_pressed_no_signal(Settings.vsync)
        motion_toggle.set_pressed_no_signal(Settings.camera_motion)
        fps_toggle.set_pressed_no_signal(Settings.show_fps)
    
    func _render_scale_index(value: float) -> int:
        for i in Settings.RENDER_SCALES.size():
            if absf(Settings.RENDER_SCALES[i] - value) < 0.001:
                return i
        return 0
    
    func _on_brightness_changed(value: float) -> void:
        Settings.set_brightness(value)
        brightness_value.text = "%.2f" % value
    
    func _on_quality_selected(index: int) -> void:
        if index >= 0 and index < Settings.QUALITY_IDS.size():
            Settings.set_quality(Settings.QUALITY_IDS[index])
    
    func _on_render_scale_selected(index: int) -> void:
        if index >= 0 and index < Settings.RENDER_SCALES.size():
            Settings.set_render_scale(Settings.RENDER_SCALES[index])
    
    func _on_window_size_selected(index: int) -> void:
        if index >= 0 and index < Settings.WINDOW_SIZES.size():
            Settings.set_window_size(Settings.WINDOW_SIZES[index])
    
    func _on_fullscreen_toggled(toggled_on: bool) -> void:
        Settings.set_fullscreen(toggled_on)
    
    func _on_vsync_toggled(toggled_on: bool) -> void:
        Settings.set_vsync(toggled_on)
    
    func _on_fps_toggled(toggled_on: bool) -> void:
        Settings.set_show_fps(toggled_on)
    
    func _on_continue_pressed() -> void:
        close()
    
    func _on_main_menu_pressed() -> void:
        # Unpause first: the menu scene must not inherit the paused state.
        get_tree().paused = false
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
        SceneTransition.change_scene(MENU_SCENE)
    
    func _on_quit_pressed() -> void:
        SceneTransition.quit_game()
    
    func _on_motion_toggled(toggled_on: bool) -> void:
        Settings.set_camera_motion(toggled_on)
    extends RefCounted
    ## Clear interior footprints (x,z). Shared thresholds belong to the adjoining slab.
    const ENTRY := Rect2(-3,-2.25,6,4.5)
    const HALL := Rect2(1.35,-7.5,1.6,5)
    const KITCHEN := Rect2(-3,-7.5,4.2,5)
    const STUDY := Rect2(-2.05,-11.65,5,4)
    const SERVICE := Rect2(3.2,-7.2,4.5,1.4)
    const THRESHOLD := Rect2(1.65,2.25,1,.25)
    const YARD := Rect2(-6.5,2.5,13,15)
    const HEIGHT := 2.8
    const DOOR := 2.15
    const PORCH := Rect2(-3.25,2.5,6.5,2)
    const PATH := Rect2(DOOR-.83,PORCH.end.y,1.66,17*.75)
    const TABLE := Vector3(-.9,0,-5.3)
    const DESK := Vector3(-.1,0,-10.7)
    const START := Vector3(2.15,0,1.45)
    
    static func inside(p: Vector3) -> bool:
        var q := Vector2(p.x,p.z)
        if SERVICE.grow(.13).has_point(q):
            return p.y >= -.95 and p.y < .5
        for area: Rect2 in [ENTRY,HALL,KITCHEN,STUDY]:
            if area.grow(.13).has_point(q):
                return p.y >= -.15 and p.y < .5
        return false
    
    static func playable(p: Vector3) -> bool:
        if inside(p):
            return true
        var q := Vector2(p.x,p.z)
        return p.y >= -.15 and p.y < .5 and (THRESHOLD.has_point(q) or YARD.has_point(q))
    extends Node3D
    ## One storm across the yard and house. All clocks inherit the scene's pause.
    const Layout = preload("res://scripts/world/house_layout.gd")
    const Quality = preload("res://scripts/graphics/quality_profiles.gd")
    const THUNDER := [
        preload("res://assets/audio/storm/thunder_0.ogg"),
        preload("res://assets/audio/storm/thunder_1.ogg"),
    ]
    const CREAKS := [
        preload("res://assets/audio/storm/creak_0.wav"),
        preload("res://assets/audio/storm/creak_1.wav"),
    ]
    
    @onready var player: PlayerController = $"../Player"
    @onready var chapter = $"../ChapterOne"
    @onready var door: Node3D = $"../FrontDoor"
    @onready var yard: AudioStreamPlayer = $Yard
    @onready var roof: AudioStreamPlayer = $Roof
    @onready var glass: AudioStreamPlayer3D = $"../Window/GlassRain"
    @onready var front_glass: AudioStreamPlayer3D = $"../FrontWindow/GlassRain"
    @onready var creak: AudioStreamPlayer3D = $Creak
    @onready var thunder: AudioStreamPlayer = $Thunder
    @onready var lightning: DirectionalLight3D = $Lightning
    @onready var environment: Environment = $"../WorldEnvironment".environment
    @onready var sky_energy := environment.background_energy_multiplier
    @onready var fog_energy := environment.fog_light_energy
    @onready var rain: MultiMeshInstance3D = $Rain
    @onready var materials: Array[ShaderMaterial] = [
        rain.material_override, $"../Window/Raindrops".material_override,
        $"../FrontWindow/Raindrops".material_override,
    ]
    
    var elapsed := 0.0
    var quiet_db := 0.0
    var next_flash := randf_range(6.0, 10.0)
    var flash_left := 0.0
    var thunder_delay := 0.0
    var next_creak := randf_range(10.0, 18.0)
    
    func _ready() -> void:
        var drops := MultiMesh.new()
        drops.transform_format = MultiMesh.TRANSFORM_3D
        drops.mesh = QuadMesh.new()
        drops.instance_count = Quality.PROFILES[Quality.HIGH].rain_streaks
        var rng := RandomNumberGenerator.new()
        rng.seed = 317
        for i in drops.instance_count:
            var seed_point := Vector3(rng.randf_range(-11, 11), rng.randf(), rng.randf_range(-5, 22))
            drops.set_instance_transform(i, Transform3D(Basis.IDENTITY, seed_point))
        rain.multimesh = drops
        Settings.changed.connect(_apply_quality)
        _apply_quality()
        _mix_rain()
        yard.play()
        roof.play()
        glass.play()
        front_glass.play(5.4)
    
    func _apply_quality() -> void:
        rain.multimesh.visible_instance_count = Graphics.profile.rain_streaks
    
    func _physics_process(_delta: float) -> void:
        $Steps.advance(player, quiet_db)
    
    func _process(delta: float) -> void:
        elapsed += delta
        var quiet: bool = player.thought_voice.playing or chapter.hidden_radio.voice_player.playing \
                or get_tree().has_group("modal_interaction") or chapter.flags.chapter_completed
        quiet_db = move_toward(quiet_db, -11.0 if quiet else 0.0, delta * (75.0 if quiet else 13.0))
        _mix_rain()
        _update_lightning(delta, quiet)
        if not quiet and Layout.inside(player.position) and not thunder.playing and thunder_delay <= 0.0:
            next_creak -= delta
            if next_creak <= 0.0:
                _play_creak()
    
    func _mix_rain() -> void:
        var p := Vector2(player.position.x, player.position.z)
        var outside := smoothstep(2.28, 2.65, p.y)
        var exposed := outside * maxf(smoothstep(4.4, 5.4, p.y), smoothstep(3.1, 3.8, absf(p.x)))
        var distance := p.distance_to(Layout.THRESHOLD.get_center())
        var opening := absf(sin(door.rotation.y)) * (1.0 - smoothstep(0.0, 4.5, distance))
        var air := maxf(exposed, maxf(outside, opening) * 0.55)
        yard.volume_db = lerpf(-35.0, -10.0, sqrt(air)) + quiet_db
        roof.volume_db = lerpf(-18.0, -36.0, exposed) + quiet_db
        glass.volume_db = -6.0 + quiet_db
        front_glass.volume_db = -9.0 + quiet_db
        thunder.volume_db = lerpf(-13.0, -7.0, air) + quiet_db
        creak.volume_db = -7.0 + quiet_db
    
    func _update_lightning(delta: float, quiet: bool) -> void:
        if thunder_delay > 0.0:
            thunder_delay -= delta
            if thunder_delay <= 0.0:
                thunder.stream = THUNDER.pick_random()
                thunder.pitch_scale = randf_range(0.9, 1.04)
                thunder.play()
        next_flash -= delta
        if next_flash <= 0.0 and not quiet and not creak.playing:
            next_flash = randf_range(24.0, 52.0)
            flash_left = 0.85
            thunder_delay = randf_range(1.2, 3.4)
        var flash := 0.0
        if flash_left > 0.0:
            flash_left = maxf(0.0, flash_left - delta)
            flash = smoothstep(0.0, 0.7, flash_left) * (1.0 - smoothstep(0.7, 0.85, flash_left))
            if not Settings.camera_motion:
                flash *= 0.25
            lightning.light_energy = flash * 2.4 * _lightning_exposure()
            lightning.visible = lightning.light_energy > 0.0
            environment.background_energy_multiplier = sky_energy * (1.0 + 5.0 * flash)
            environment.fog_light_energy = fog_energy * (1.0 + 2.8 * flash)
        for i in materials.size():
            materials[i].set_shader_parameter("elapsed", elapsed + i * 6.7)
            materials[i].set_shader_parameter("flash", flash)
    
    func _lightning_exposure() -> float:
        # On Low the walls cannot cast shadows. Fade direct light away from
        # openings so a flash outside doesn't light the kitchen or the study.
        if lightning.shadow_enabled or not Layout.inside(player.position):
            return 1.0
        var eye := player.camera.global_position
        var distance := minf(eye.distance_to(glass.global_position), eye.distance_to(front_glass.global_position))
        var window_light := 1.0 - smoothstep(0.5, 3.6, distance)
        var door_light := absf(sin(door.rotation.y)) * (1.0 - smoothstep(0.0, 3.0,
                player.global_position.distance_to(door.global_position)))
        return maxf(window_light * 0.45, door_light)
    
    func _play_creak() -> void:
        # Choose a nearby board, keeping its source within the house.
        var angle := randf_range(0.0, TAU)
        var offset := Vector3(cos(angle), 0, sin(angle)) * randf_range(1.6, 3.5)
        var source := player.position + offset
        if not Layout.inside(source):
            source = player.position - offset
        if not Layout.inside(source):
            source = player.position + Vector3.UP * Layout.HEIGHT
        creak.position = source
        creak.stream = CREAKS.pick_random()
        creak.pitch_scale = randf_range(0.81, 1.12)
        creak.play()
        next_creak = randf_range(25.0, 55.0)
    extends Control
    ## Plays the opening movie before loading the first playable scene.
    
    const GAME_SCENE := "res://scenes/main/arrival.tscn"
    # Cue against the movie clock so decoding delays don't desynchronize the message.
    const CUES := [
        [9.0, "Brian... necesito que vuelvas a la casa de tus padres."],
        [12.5, "Algo pasó ahí."],
        [13.9, "Hay algo que tenés que encontrar."],
        [15.7, "Y si escuchás mi voz ahí adentro..."],
    ]
    var next_cue := 0
    
    @onready var video_player: VideoStreamPlayer = $VideoPlayer
    @onready var phone_voice: AudioStreamPlayer = $PhoneVoice
    @onready var subtitle: Label = $Subtitle
    
    static var recap_pending := false
    var leaving_intro := false
    
    func _ready() -> void:
        recap_pending = true
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
        video_player.finished.connect(_on_video_finished)
        if video_player.stream == null:
            _continue_to_game()
            return
        video_player.play()
    
    func _unhandled_input(event: InputEvent) -> void:
        var skip := false
        if event is InputEventKey and event.pressed and not event.echo:
            skip = event.keycode in [KEY_ESCAPE, KEY_ENTER, KEY_SPACE]
        elif event is InputEventMouseButton and event.pressed:
            skip = true
        elif event is InputEventJoypadButton and event.pressed:
            skip = true
        if skip:
            get_viewport().set_input_as_handled()
            _continue_to_game()
    
    func _process(_delta: float) -> void:
        while next_cue < CUES.size() and video_player.stream_position >= CUES[next_cue][0]:
            if next_cue == 0:
                var delay := video_player.stream_position - float(CUES[0][0])
                if delay < phone_voice.stream.get_length():
                    phone_voice.play(delay)
                    create_tween().tween_property(video_player, "volume_db", -8.0, 0.25)
            subtitle.text = CUES[next_cue][1]
            subtitle.show()
            next_cue += 1
        if subtitle.visible and video_player.stream_position >= 18.2:
            subtitle.hide()
            create_tween().tween_property(video_player, "volume_db", 0.0, 0.6)
    
    func _on_video_finished() -> void:
        recap_pending = false
        _continue_to_game()
    
    func _continue_to_game() -> void:
        if leaving_intro:
            return
        leaving_intro = true
        phone_voice.stop()
        video_player.stop()
        SceneTransition.change_scene(GAME_SCENE)
    [gd_resource type="Resource" script_class="RadioTransmission" load_steps=2 format=3]
    
    [ext_resource type="Script" path="res://scripts/interactables/radio_transmission.gd" id="1"]
    
    [resource]
    script = ExtResource("1")
    identifier = &"chapter_one_call"
    frequency_mhz = 88.7
    tolerance_mhz = 0.08
    subtitles = "Brian... en el pasillo todavía está la foto de ustedes tres. Mirá detrás del marco."
    required_flags = PackedStringArray("power_restored", "first_warning_heard", "research_note_read")
    priority = 10
    one_shot = true
    19:Este archivo concentra la continuidad narrativa de *La Última Frecuencia*. Su objetivo es evitar contradicciones entre capítulos y servir como contexto permanente para desarrolladores, escritores y agentes de IA que trabajen en el repositorio.
    83:- reconocimiento, porque las pistas estaban presentes desde el principio;
    172:- La familiaridad de su voz debe adquirir sentido retrospectivamente, no por pistas obvias sobre parentesco.
    326:# 7. Misterios, pistas y revelaciones
    377:La escena definitiva y la prueba concreta todavía deben diseñarse. No incluir pistas tempranas demasiado explícitas, como documentos que mencionen una hija desconocida, registros de embarazo o una partida de nacimiento visible desde el primer capítulo.
    435:Al leer el cuaderno, Brian distingue dos caligrafías. Sus padres registraron la misma señal en fechas distintas a las 03:17. Ambas entradas señalan 88,7 MHz. En esta versión la lectura habilita el dial. La sintonía libre se evaluará en la mejora 2.
    498:- monstruos o enemigos introducidos solo para mantener acción;
    513:No usar ruido de radio aleatorio como decoración cuando pueda confundirse con una pista narrativa.
    615:- Mantener un registro de qué pistas ya fueron presentadas y qué revelaciones habilitan.
    extends SceneTree
    ## Run with --headless --fixed-fps 60 -s res://tests/arrival_check.gd
    
    const AudioTeardown = preload("res://scripts/audio_teardown.gd")
    const Layout = preload("res://scripts/world/house_layout.gd")
    var errors: Array[String] = []
    var player: CharacterBody3D
    var door: StaticBody3D
    var ray: RayCast3D
    
    func _initialize() -> void:
        _run.call_deferred()
    
    func _check(ok: bool, message: String) -> void:
        if not ok:
            errors.append("%s at %s" % [message,player.position])
    
    func _check_porch(powered: bool) -> void:
        var lamp := current_scene.get_node("Exterior/PorchLight") as OmniLight3D
        var glass := current_scene.get_node("Exterior/PorchGlass").material_override as StandardMaterial3D
        _check(lamp.visible == powered and is_equal_approx(lamp.light_energy, 2.1 if powered else 0.0),
                "Porch light does not match the fuse box")
        _check(glass.emission_enabled == powered and is_equal_approx(glass.emission_energy_multiplier, 3.0 if powered else 0.0),
                "Lantern glass does not match the fuse box")
    
    func _frames(count: int) -> void:
        for i in count:
            await physics_frame
            if not Layout.playable(player.position):
                _check(false,"Outside playable footprint")
                return
    
    func _walk(action: String, count: int) -> void:
        Input.action_press(action)
        Input.action_press("run")
        await _frames(count)
        Input.action_release(action)
        Input.action_release("run")
        player.velocity = Vector3.ZERO
    
    func _use_door(expected: String, frames := 55) -> void:
        var leaf := door.get_node("CollisionShape3D") as CollisionShape3D
        ray.look_at(leaf.global_position)
        ray.force_raycast_update()
        _check(ray.get_collider() == door, "Door out of reach")
        _check(door.get("interaction_text").begins_with(expected),"Wrong door prompt")
        var event := InputEventAction.new()
        event.action = "interact"
        event.pressed = true
        root.push_input(event)
        event.pressed = false
        root.push_input(event)
        ray.rotation = Vector3.ZERO
        await _frames(frames)
    
    func _run() -> void:
        var intro = load("res://scripts/menu/intro_cinematic.gd")
        intro.recap_pending = true
        var scene := (load("res://scenes/main/arrival.tscn") as PackedScene).instantiate()
        root.add_child(scene)
        current_scene = scene
        player = scene.get_node("Player")
        ray = player.get_node("CameraPivot/Camera3D/InteractionRay")
        door = scene.get_node("FrontDoor")
        var chapter := scene.get_node("ChapterOne")
        await _frames(60)
        _check(player.position.z > 14 and player.is_on_floor(),"Arrival spawn")
        _check_porch(false)
        _check(not chapter.entered_house and intro.recap_pending and chapter.hint_elapsed == 0,"Premature chapter")
        _check(get_nodes_in_group("player_voice").size() == 1,"Duplicate player")
        # Test the entire playable fence including the two returns to the facade.
        chapter.safeguards = false
        for guard in get_nodes_in_group("perimeter"):
            guard.collision_layer = 0
            guard.collision_mask = 0
        for normal: Vector2 in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
            var along := normal.orthogonal()
            var length := absf(along.dot(Layout.YARD.size))
            for i in roundi(length*10)+1:
                var offset := clampf(.1*i,.31,length-.31)-length*.5
                var p := Layout.YARD.get_center()+normal*(absf(normal.dot(Layout.YARD.size))*.5-.45)+along*offset
                var pose := Transform3D(Basis.IDENTITY,Vector3(p.x,.03,p.y))
                _check(player.test_move(pose,Vector3(normal.x,0,normal.y)*.85),"Unsealed fence or facade at %s" % p)
        for guard in get_nodes_in_group("perimeter"):
            guard.collision_layer = 1
            guard.collision_mask = 1
        chapter.safeguards = true
        await _walk("move_forward",190)
        _check(player.position.z > 2.65 and player.position.z < 2.8,"Closed front door")
        await _use_door("Abrir")
        await _walk("move_forward",39)
        _check(chapter.entered_house and not intro.recap_pending and player.position.z < 1,"First entry")
        _check(player.get_node("UI").active_message_text.contains("mujer"),"Missing intro recap")
        await _use_door("Cerrar")
        await _walk("move_backward",60)
        _check(player.position.z < 2.1,"Closed from inside")
        await _use_door("Abrir")
        chapter.handle_prop("fuse_box","","")
        _check_porch(false)
        chapter.handle_prop("fuse_found","","")
        _check_porch(false)
        chapter.handle_prop("fuse_box","","")
        await _frames(210)
        _check_porch(true)
        _check(chapter.flags.first_warning_heard,"Missing radio warning")
        chapter.handle_prop("research_note_read","","")
        var flash := player.get_node("CameraPivot/Camera3D/Flashlight")
        flash.toggle()
        await _walk("move_backward",80)
        _check(player.position.z > 6,"Exit to yard")
        _check_porch(true)
        var elapsed: float = chapter.hint_elapsed
        await _frames(120)
        _check(chapter.hint_elapsed == elapsed,"Indoor hints advanced in yard")
        await _walk("move_forward",86)
        _check(player.position.z < 2.25,"Re-entry")
        _check(chapter.flags.research_note_read and chapter.flags.power_restored and not flash.visible,"Lost progress")
        _check(not chapter.has_node("Spare fuse") and scene.get_node("CeilingLamp/Light").visible,"Lost room state")
        _check(not player.get_node("UI").active_message_text.contains("mujer"),"Repeated recap")
        # Try closing while standing in the sweep. The leaf must return to open.
        player.position = Vector3(Layout.DOOR,0,2.375)
        await _frames(3)
        await _use_door("Cerrar")
        _check(absf(door.rotation.y)>1.5,"Door trapped player")
        await _walk("move_backward",230)
        _check(player.position.z > 17 and player.position.z < Layout.YARD.end.y,"Far fence")
        await _walk("move_forward",220)
        _check(player.position.z < 2.25,"Return from far fence")
        _check(chapter.recoveries == 0 and current_scene == scene,"Recovery or reload crossing threshold")
        # Start another game without skipping the film. Hold forward through
        # the opening animation, including a pause while the leaf is moving.
        scene.queue_free()
        await process_frame
        scene = (load("res://scenes/main/arrival.tscn") as PackedScene).instantiate()
        root.add_child(scene)
        current_scene = scene
        player = scene.get_node("Player")
        ray = player.get_node("CameraPivot/Camera3D/InteractionRay")
        door = scene.get_node("FrontDoor")
        chapter = scene.get_node("ChapterOne")
        await _frames(60)
        _check(player.get_node("UI").active_message_text.contains("volver a esta casa"),"Missing arrival thought")
        _check_porch(false)
        await _walk("move_forward",185)
        Input.action_press("move_forward")
        await _use_door("Abrir",8)
        var angle := door.rotation.y
        scene.get_node("PauseMenu").open()
        await _frames(15)
        _check(angle > .1 and angle < 1.5 and is_equal_approx(door.rotation.y,angle),"Pause during swing")
        scene.get_node("PauseMenu").close()
        await _frames(67)
        Input.action_release("move_forward")
        _check(player.position.z < 1 and chapter.entered_house and chapter.recoveries == 0,"Continuous entry")
        _check(not player.get_node("UI").active_message_text.contains("mujer"),"Unrequested recap")
        if not await AudioTeardown.drain(self, scene):
            quit(1)
            return
        for error in errors: push_error(error)
        if errors.is_empty(): print("[arrival] PASS")
        quit(int(not errors.is_empty()))
    ✓ • 0ms

## Activity

    $ cat /tmp/tlf-review.EoDVVGEU/*.log | tail -55; cat scripts/world/storm.gd; sed -n '415,518p' STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md; sed -n '463,579p' scripts/world/chapter_one.gd; cat scenes/main/arrival.tscn; ls -lh dist; git status --short
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [arrival] PASS
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [chapter1] PASS
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [graphics] RESULT: PASS (all checks green)
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    WARNING: Outside house at (1.988431, -4.0, 2.037126)
         at: push_warning (core/variant/variant_utility.cpp:1034)
         GDScript backtrace (most recent call first):
             [0] _physics_process (res://scripts/world/chapter_one.gd:247)
    [house] PASS
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [reveal] PASS
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [storm] PASS
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [ux-regressions] RESULT: PASS
    extends Node3D
    ## One storm across the yard and house. All clocks inherit the scene's pause.
    const Layout = preload("res://scripts/world/house_layout.gd")
    const Quality = preload("res://scripts/graphics/quality_profiles.gd")
    const THUNDER := [
        preload("res://assets/audio/storm/thunder_0.ogg"),
        preload("res://assets/audio/storm/thunder_1.ogg"),
    ]
    const CREAKS := [
        preload("res://assets/audio/storm/creak_0.wav"),
        preload("res://assets/audio/storm/creak_1.wav"),
    ]
    
    @onready var player: PlayerController = $"../Player"
    @onready var chapter = $"../ChapterOne"
    @onready var door: Node3D = $"../FrontDoor"
    @onready var yard: AudioStreamPlayer = $Yard
    @onready var roof: AudioStreamPlayer = $Roof
    @onready var glass: AudioStreamPlayer3D = $"../Window/GlassRain"
    @onready var front_glass: AudioStreamPlayer3D = $"../FrontWindow/GlassRain"
    @onready var creak: AudioStreamPlayer3D = $Creak
    @onready var thunder: AudioStreamPlayer = $Thunder
    @onready var lightning: DirectionalLight3D = $Lightning
    @onready var environment: Environment = $"../WorldEnvironment".environment
    @onready var sky_energy := environment.background_energy_multiplier
    @onready var fog_energy := environment.fog_light_energy
    @onready var rain: MultiMeshInstance3D = $Rain
    @onready var materials: Array[ShaderMaterial] = [
        rain.material_override, $"../Window/Raindrops".material_override,
        $"../FrontWindow/Raindrops".material_override,
    ]
    
    var elapsed := 0.0
    var quiet_db := 0.0
    var next_flash := randf_range(6.0, 10.0)
    var flash_left := 0.0
    var thunder_delay := 0.0
    var next_creak := randf_range(10.0, 18.0)
    
    func _ready() -> void:
        var drops := MultiMesh.new()
        drops.transform_format = MultiMesh.TRANSFORM_3D
        drops.mesh = QuadMesh.new()
        drops.instance_count = Quality.PROFILES[Quality.HIGH].rain_streaks
        var rng := RandomNumberGenerator.new()
        rng.seed = 317
        for i in drops.instance_count:
            var seed_point := Vector3(rng.randf_range(-11, 11), rng.randf(), rng.randf_range(-5, 22))
            drops.set_instance_transform(i, Transform3D(Basis.IDENTITY, seed_point))
        rain.multimesh = drops
        Settings.changed.connect(_apply_quality)
        _apply_quality()
        _mix_rain()
        yard.play()
        roof.play()
        glass.play()
        front_glass.play(5.4)
    
    func _apply_quality() -> void:
        rain.multimesh.visible_instance_count = Graphics.profile.rain_streaks
    
    func _physics_process(_delta: float) -> void:
        $Steps.advance(player, quiet_db)
    
    func _process(delta: float) -> void:
        elapsed += delta
        var quiet: bool = player.thought_voice.playing or chapter.hidden_radio.voice_player.playing \
                or get_tree().has_group("modal_interaction") or chapter.flags.chapter_completed
        quiet_db = move_toward(quiet_db, -11.0 if quiet else 0.0, delta * (75.0 if quiet else 13.0))
        _mix_rain()
        _update_lightning(delta, quiet)
        if not quiet and Layout.inside(player.position) and not thunder.playing and thunder_delay <= 0.0:
            next_creak -= delta
            if next_creak <= 0.0:
                _play_creak()
    
    func _mix_rain() -> void:
        var p := Vector2(player.position.x, player.position.z)
        var outside := smoothstep(2.28, 2.65, p.y)
        var exposed := outside * maxf(smoothstep(4.4, 5.4, p.y), smoothstep(3.1, 3.8, absf(p.x)))
        var distance := p.distance_to(Layout.THRESHOLD.get_center())
        var opening := absf(sin(door.rotation.y)) * (1.0 - smoothstep(0.0, 4.5, distance))
        var air := maxf(exposed, maxf(outside, opening) * 0.55)
        yard.volume_db = lerpf(-35.0, -10.0, sqrt(air)) + quiet_db
        roof.volume_db = lerpf(-18.0, -36.0, exposed) + quiet_db
        glass.volume_db = -6.0 + quiet_db
        front_glass.volume_db = -9.0 + quiet_db
        thunder.volume_db = lerpf(-13.0, -7.0, air) + quiet_db
        creak.volume_db = -7.0 + quiet_db
    
    func _update_lightning(delta: float, quiet: bool) -> void:
        if thunder_delay > 0.0:
            thunder_delay -= delta
            if thunder_delay <= 0.0:
                thunder.stream = THUNDER.pick_random()
                thunder.pitch_scale = randf_range(0.9, 1.04)
                thunder.play()
        next_flash -= delta
        if next_flash <= 0.0 and not quiet and not creak.playing:
            next_flash = randf_range(24.0, 52.0)
            flash_left = 0.85
            thunder_delay = randf_range(1.2, 3.4)
        var flash := 0.0
        if flash_left > 0.0:
            flash_left = maxf(0.0, flash_left - delta)
            flash = smoothstep(0.0, 0.7, flash_left) * (1.0 - smoothstep(0.7, 0.85, flash_left))
            if not Settings.camera_motion:
                flash *= 0.25
            lightning.light_energy = flash * 2.4 * _lightning_exposure()
            lightning.visible = lightning.light_energy > 0.0
            environment.background_energy_multiplier = sky_energy * (1.0 + 5.0 * flash)
            environment.fog_light_energy = fog_energy * (1.0 + 2.8 * flash)
        for i in materials.size():
            materials[i].set_shader_parameter("elapsed", elapsed + i * 6.7)
            materials[i].set_shader_parameter("flash", flash)
    
    func _lightning_exposure() -> float:
        # On Low the walls cannot cast shadows. Fade direct light away from
        # openings so a flash outside doesn't light the kitchen or the study.
        if lightning.shadow_enabled or not Layout.inside(player.position):
            return 1.0
        var eye := player.camera.global_position
        var distance := minf(eye.distance_to(glass.global_position), eye.distance_to(front_glass.global_position))
        var window_light := 1.0 - smoothstep(0.5, 3.6, distance)
        var door_light := absf(sin(door.rotation.y)) * (1.0 - smoothstep(0.0, 3.0,
                player.global_position.distance_to(door.global_position)))
        return maxf(window_light * 0.45, door_light)
    
    func _play_creak() -> void:
        # Choose a nearby board, keeping its source within the house.
        var angle := randf_range(0.0, TAU)
        var offset := Vector3(cos(angle), 0, sin(angle)) * randf_range(1.6, 3.5)
        var source := player.position + offset
        if not Layout.inside(source):
            source = player.position - offset
        if not Layout.inside(source):
            source = player.position + Vector3.UP * Layout.HEIGHT
        creak.position = source
        creak.stream = CREAKS.pick_random()
        creak.pitch_scale = randf_range(0.81, 1.12)
        creak.play()
        next_creak = randf_range(25.0, 55.0)
    > «Brian... necesito que vuelvas a la casa de tus padres. Algo pasó ahí. Hay algo que tenés que encontrar. Y si escuchás mi voz ahí adentro...»
    
    La comunicación se corta. Si se omite el mensaje, Brian recuerda el motivo de su regreso al entrar en la casa. La continuación propuesta para la mejora 5, «no me contestes», queda reservada para la revisión del sótano.
    
    ### 1. La casa a oscuras
    
    Brian llega a la casa deshabitada sin electricidad. Puede reconocer las llaves de ambos padres junto a la entrada y encontrar la mesa puesta para dos en la cocina. Son indicios de una interrupción. No confirman qué ocurrió ni cuándo.
    
    El fusible de repuesto está en el escritorio de la primera habitación. Al instalarlo en el tablero de la cocina vuelve la corriente.
    
    ### 2. La primera transmisión
    
    La radio del estudio se enciende sola.
    
    > «No deberías haber vuelto.»
    
    Brian puede haber visitado el estudio a oscuras. En ese caso ya reconoce la letra de sus padres y la ubicación del receptor.
    
    ### 3. El cuaderno y la segunda transmisión
    
    Al leer el cuaderno, Brian distingue dos caligrafías. Sus padres registraron la misma señal en fechas distintas a las 03:17. Ambas entradas señalan 88,7 MHz. En esta versión la lectura habilita el dial. La sintonía libre se evaluará en la mejora 2.
    
    > «Brian... en el pasillo todavía está la foto de ustedes tres. Mirá detrás del marco.»
    
    ### 4. Las fotografías
    
    En el pasillo hay una foto familiar y otra de Brian sentado en un banco junto al río. En las dos, alguien dibujó una figura a su lado con tinta azul. Brian recuerda haber estado solo en el banco. Compararlas es opcional. Después de escuchar la transmisión, puede desplazar el marco familiar para descubrir un botón. Al pulsarlo, se abre el panel. La voz conoce a Brian y su casa. El jugador todavía desconoce cómo.
    
    ### 5. El acceso oculto
    
    La escalera conduce a un espacio oculto relacionado con el equipamiento de radio de sus padres.
    
    Una nota dice:
    
    > «Ya no podemos apagarla».
    
    Desde abajo se escucha:
    
    > «Brian...»
    >
    > «¿Estás ahí?»
    
    Brian se acerca a la escalera descendente. La radio del estudio vuelve a emitir:
    
    > **«No deberías haber vuelto»**.
    
    La voz parece estar detrás de Brian. Corte a negro.
    
    **FIN DEL CAPÍTULO 1**
    
    ## Resultado esperado
    
    El jugador termina con preguntas concretas:
    
    - ¿Dónde están los padres de Brian?
    - ¿Qué investigaban?
    - ¿Quién le habla por la radio?
    - ¿Por qué la señal conoce su nombre?
    - ¿Qué hay debajo de la casa?
    - ¿Por qué alguien le advierte que no abra la puerta?
    
    No debe terminar preguntándose si Brian tiene una hija. Esa posibilidad no debe estar disponible todavía.
    
    ---
    
    # 10. Dirección de tono y puesta en escena
    
    ## 10.1. Terror
    
    El terror debe surgir de la incertidumbre, la exploración, la escucha y los cambios sutiles en espacios familiares.
    
    Priorizar:
    
    - silencio y pausas;
    - sonidos con una ubicación difícil de determinar;
    - pequeñas anomalías ambientales;
    - interferencias que aparecen de forma significativa;
    - objetos cotidianos que adquieren un sentido extraño;
    - espacios que parecen haber cambiado cuando Brian no miraba.
    
    Evitar:
    
    - sustos constantes;
    - monstruos o enemigos introducidos solo para mantener acción;
    - explicaciones sobrenaturales genéricas;
    - diálogos que describen lo que el jugador acaba de ver;
    - documentos extensos que sustituyan la exploración.
    
    ## 10.2. Voz y diálogo
    
    Los diálogos deben ser breves y naturales. Las voces pueden comunicar emociones contradictorias, pero no deben explicar la mitología de manera directa.
    
    La voz de Mara debe conservar continuidad interpretativa. La distorsión pertenece al canal, no a su identidad.
    
    ## 10.3. Audio como narrativa
    
    El sonido es una fuente de información y una mecánica del juego. Cada patrón sonoro recurrente debe tener un propósito o una posible relectura.
    
    No usar ruido de radio aleatorio como decoración cuando pueda confundirse con una pista narrativa.
    
    ## 10.4. Estética
    
    El juego tiene perspectiva en primera persona y una dirección retro. La casa debe sentirse como una vivienda real, con una historia familiar, no como un decorado de terror genérico.
    
    func _add_prop(n: String, p: Vector3, prompt: String, message: String, key: String) -> StaticBody3D:
        var prop := StaticBody3D.new(); prop.name=n; prop.position=p; prop.set_script(InteractableScript)
        prop.set_meta("prompt",prompt); prop.set_meta("line",message); prop.set_meta("key",key); prop.set_meta("owner",self)
        var shape_size := Vector3(.55,.4,.35)
        var collider_offset := Vector3.ZERO
        match key:
            "keys":
                shape_size = Vector3(.2, .23, .36)
                _add_box_visual(prop, "Rack", Vector3.ZERO, Vector3(.07,.08,.32), _mat(Color(.24,.13,.06),.8))
                var brass := _mat(Color(.76,.52,.21),.4,.7)
                for side in [-1, 1]:
                    var z := float(side) * .075
                    _add_cylinder(prop, "Head", Vector3(-.055,0,z), .028, .02, Color(.76,.52,.21), Vector3(0,0,PI/2), .7)
                    _add_box_visual(prop, "Stem", Vector3(-.055,-.055,z), Vector3(.012,.09,.012), brass)
                    _add_box_visual(prop, "Tooth", Vector3(-.055,-.09,z+.012), Vector3(.012,.018,.025), brass)
            "dinner":
                shape_size = Vector3(1.4, .1, .9)
                _add_cylinder(prop, "SecondPlate", Vector3(.43,-.04,.21), .14, .018, Color(.45,.41,.34))
            "hall_explored":
                shape_size = Vector3(.5,.55,.42)
                _build_clock(prop)
            "photographs_examined", "brian_photo":
                shape_size = Vector3(.1, .5, .64)
                _build_photo(prop, FAMILY_PHOTO if key == "photographs_examined" else BRIAN_PHOTO)
            "hidden_button":
                shape_size=Vector3(.16,.18,.16); _build_hidden_button(prop)
                prop.visible=false
            "fuse_found":
                shape_size=Vector3(.3,.2,.22); _build_fuse(prop)
            "fuse_box":
                shape_size=Vector3(.3,.62,.5); collider_offset=Vector3(-.35,0,0); _build_fuse_box(prop)
            "research_note_read":
                shape_size=Vector3(.5,.1,.42); _build_document(prop,"research_note")
            "hidden_access_revealed":
                shape_size=Vector3(.25,2.1,1.4); _build_hidden_panel(prop)
            "chapter_completed":
                shape_size=Vector3(.65,.55,.45)
                prop.collision_layer=2; prop.collision_mask=0
                var marker := MeshInstance3D.new(); marker.mesh=UVMeshFactory.make_box(Vector3(.42,.12,.34))
                marker.material_override=MAT_STONE; prop.add_child(marker)
        var col:=CollisionShape3D.new(); col.name="CollisionShape3D"; var shape:=BoxShape3D.new(); shape.size=shape_size
        col.position=collider_offset; col.shape=shape; prop.add_child(col)
        if key == "photographs_examined":
            family_photographs_collision=col
        elif key == "hidden_button":
            hidden_button_collision=col
            col.disabled=true
        add_child(prop)
        return prop
    
    func _build_clock(prop: Node3D) -> void:
        _add_cylinder(prop,"ClockCase",Vector3(.28,0,0),.245,.055,Color(.12,.09,.065),Vector3(0,0,-PI/2),0.0,MAT_WOOD)
        _add_cylinder(prop,"ClockBezel",Vector3(.245,0,0),.221,.018,Color(.48,.34,.17),Vector3(0,0,-PI/2),0.0,MAT_BRASS)
        _add_cylinder(prop,"ClockFace",Vector3(.228,0,0),.202,.012,Color(.65,.56,.39),Vector3(0,0,-PI/2),0.0,MAT_PAPER)
        for i in 12:
            var angle := TAU*float(i)/12.0
            _add_box_visual(prop,"HourMark%d"%i,Vector3(.218,cos(angle)*.166,sin(angle)*.166),Vector3(.012,.035,.009),_mat(Color(.17,.13,.09),.8),Vector3(angle,0,0))
        _add_box_visual(prop,"ClockHourHand",Vector3(.209,.035,-.01),Vector3(.012,.095,.014),_mat(Color(.13,.1,.07),.75),Vector3(.25,0,0))
        _add_box_visual(prop,"ClockMinuteHand",Vector3(.207,.065,.018),Vector3(.009,.135,.012),_mat(Color(.13,.1,.07),.75),Vector3(-.55,0,0))
        _add_sphere(prop,"ClockPin",Vector3(.196,0,0),.022,Color(.58,.39,.17),Vector3(.012,.022,.022))
    
    func _build_photo(prop: Node3D, texture: Texture2D) -> void:
        _add_box_visual(prop, "WoodFrame", Vector3(.035,0,0), Vector3(.07,.5,.64), MAT_WOOD)
        var print_mesh := MeshInstance3D.new()
        var quad := QuadMesh.new()
        quad.size = Vector2(.56, .42)
        print_mesh.mesh = quad
        print_mesh.rotation.y = -PI / 2
        print_mesh.position.x = -.002
        var paper := StandardMaterial3D.new()
        paper.albedo_texture = texture
        paper.roughness = .95
        print_mesh.material_override = paper
        prop.add_child(print_mesh)
    
    func _inspect_photo(family: bool) -> void:
        player_body.stop_thought()
        add_to_group("modal_interaction")
        photo_view = PHOTO_VIEW.instantiate()
        add_child(photo_view)
        photo_view.get_node("Print").texture = FAMILY_PHOTO if family else BRIAN_PHOTO
        can_move_frame = family and flags.correct_frequency_found and not flags.hidden_button_found
        var caption := ""
        if family:
            saw_photo = true
            caption = "Mamá, papá y yo. ¿Quién dibujó a alguien más a mi lado?"
        else:
            saw_brian_photo = true
            caption = "Ese día en el río estaba solo. Me acuerdo de este banco."
        if saw_photo and saw_brian_photo:
            caption = "La misma tinta azul en las dos fotos. Siempre a mi lado."
        photo_view.get_node("Caption").text = caption
        photo_view.get_node("Action").text = "[E] Mover el marco     [Esc] Volver" if can_move_frame else "[E] Volver"
    
    func _close_photo(confirm: bool) -> void:
        photo_view.queue_free()
        photo_view = null
        remove_from_group("modal_interaction")
        if confirm and can_move_frame:
            flags.photographs_examined = true
            _reveal_hidden_button()
            hud.show_message("Hay una marca en la pared, justo donde estaba el marco.")
    
    func _build_fuse(prop: Node3D) -> void:
        _add_cylinder(prop,"GlassFuse",Vector3.ZERO,.018,.075,Color(.72,.68,.55),Vector3(PI/2,0,0))
        for end in [-1,1]:
            _add_cylinder(prop,"MetalEnd%d"%end,Vector3(0,0,float(end)*.039),.019,.014,Color(.42,.38,.29),Vector3(PI/2,0,0),0.0,MAT_BRASS)
        _add_box_visual(prop,"PaperWrap",Vector3(0,.02,.005),Vector3(.056,.008,.027),_mat(Color(.68,.58,.4),1.0),Vector3(0,.08,0))
        _add_box_visual(prop,"InkMark",Vector3(0,.025,.005),Vector3(.014,.002,.019),_mat(Color(.24,.18,.12),.95))
    
    func _build_fuse_box(prop: Node3D) -> void:
        _add_box_visual(prop,"Cabinet",Vector3(-.38,0,0),Vector3(.1,.55,.4),MAT_METAL)
        _add_box_visual(prop,"DoorInset",Vector3(-.322,0,0),Vector3(.018,.47,.33),MAT_METAL)
        _add_box_visual(prop,"Label",Vector3(-.309,.13,0),Vector3(.006,.1,.19),MAT_PAPER)
        for i in 4:
            _add_box_visual(prop,"FuseSlot%d"%i,Vector3(-.305,.015,-.105+float(i)*.07),Vector3(.008,.05,.042),_mat(Color(.12,.14,.13),.75,.2))
            _add_sphere(prop,"Fastener%d"%i,Vector3(-.302,-.22 if i<2 else .22,-.14 if i%2==0 else .14),.5,Color(.62,.5,.31),Vector3(.01,.014,.014))
    [gd_scene load_steps=2 format=3]
    
    [ext_resource type="PackedScene" path="res://scenes/main/main.tscn" id="1_house"]
    
    [node name="Arrival" instance=ExtResource("1_house")]
    
    [node name="Player" parent="."]
    position = Vector3(2.15, 0, 14.5)
    total 275M
    drwxrwxr-x 2 lucho lucho 4.0K Dec 18 20:06 debug
    -rw-rw-r-- 1 lucho lucho  51M Dec 18 19:50 the-last-frequency.apk
    -rw-r--r-- 1 lucho lucho 127M Dec 18 19:49 the-last-frequency.exe
    -rwxr-xr-x 1 lucho lucho  99M Dec 18 19:50 the-last-frequency.x86_64
     M README.md
    ✓ • 0ms

## Activity

    • Completed `/root/gameplay`

## Activity

    $ cat tests/house_check.gd; cat tests/ux_regressions_check.gd; cat scenes/player/player.tscn | grep -A8 -B3 -E 'RayCast|target_position'; rg -n 'collision_layer|collision_mask' scenes/interactables/radio.tscn; rg -n 'tuner|radio_open|HiddenShortwaveRadio|Research notebook|frequency|Spare fuse' tests; cat /tmp/tlf-review.EoDVVGEU/intro_voice.log; cat scripts/world/house_layout.gd
    extends SceneTree
    
    const Layout = preload("res://scripts/world/house_layout.gd")
    const AudioTeardown = preload("res://scripts/audio_teardown.gd")
    var player: CharacterBody3D
    var errors: Array[String] = []
    
    func _initialize() -> void:
        _run.call_deferred()
    
    func _walk(action: String, frames: int) -> void:
        Input.action_press(action)
        Input.action_press("run")
        for i in frames:
            await physics_frame
            if not Layout.inside(player.position):
                errors.append("Escaped at %s" % player.position)
                break
        Input.action_release(action)
        Input.action_release("run")
        player.velocity = Vector3.ZERO
    
    func _run() -> void:
        var scene := (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
        root.add_child(scene)
        var chapter := scene.get_node("ChapterOne")
        player = scene.get_node("Player")
        chapter.safeguards = false
        for guard in get_nodes_in_group("perimeter"):
            guard.collision_layer = 0
            guard.collision_mask = 0
        await physics_frame
        await physics_frame
        var space := player.get_world_3d().direct_space_state
        for area: Rect2 in [Layout.ENTRY,Layout.HALL,Layout.STUDY,Layout.KITCHEN,Layout.SERVICE]:
            for ix in roundi(area.size.x*5):
                for iz in roundi(area.size.y*5):
                    var q := area.position + Vector2(ix+.5,iz+.5)*.2
                    var foot := Vector3(q.x,.04,q.y)
                    var top := Vector3(q.x,2.72,q.y)
                    for segment in [[foot,foot-Vector3.UP*1.1],[top,top+Vector3.UP*.2]]:
                        var query := PhysicsRayQueryParameters3D.create(segment[0],segment[1],1,[player.get_rid()])
                        if space.intersect_ray(query).is_empty():
                            errors.append("Missing slab at %s" % segment[0])
            # Probe each edge and both corners with the real player capsule.
            for normal: Vector2 in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
                var tangent := normal.orthogonal()
                var length := absf(tangent.dot(area.size))
                for i in ceili(length*10)+1:
                    var offset := clampf(i*.1,.31,length-.31)-length/2
                    var q: Vector2 = area.get_center()+normal*(absf(normal.dot(area.size))/2-.4)+tangent*offset
                    var end: Vector2 = q+normal*.78
                    # Only the three public openings may connect adjacent rooms.
                    var crossing := (q+end)*.5
                    if normal.x != 0 and absf(crossing.x-1.275)<.1 and absf(q.y+4.9)<.5:
                        continue
                    if normal.y != 0 and absf(q.x-2.15)<.5 and (absf(crossing.y+2.375)<.16 or absf(crossing.y+7.575)<.1):
                        continue
                    var y := clampf((4.4-q.x)*.4,-.8,0) if area == Layout.SERVICE else 0.0
                    var pose := Transform3D(Basis.IDENTITY,Vector3(q.x,y+.03,q.y))
                    if not player.test_move(pose,Vector3(normal.x,0,normal.y)*.8):
                        errors.append("Unsealed edge %s" % q)
        # Verify interaction lines of sight from standing height with the actual ray.
        var ray := player.get_node("CameraPivot/Camera3D/InteractionRay") as RayCast3D
        var stations := {
            "Spare fuse": Vector3(-1.45,0,.05), "Keys": Vector3(2,0,1),
            "Clock": Vector3(2,0,-1.3), "Dinner": Vector3(.64,0,-5),
            "Fuse box": Vector3(-1.8,0,-6.7), "Research notebook": Vector3(.45,0,-9.2),
            "HiddenShortwaveRadio": Vector3(.65,0,-9.25),
            "Family photographs": Vector3(2,0,-5.15), "Brian photograph": Vector3(2,0,-3.65),
            "Hidden panel": Vector3(2.15,0,-6.5)
        }
        for key in stations:
            var target := chapter.get_node(key) as Node3D
            player.position = stations[key]
            var shape := target.find_children("*","CollisionShape3D",true,false)[0] as CollisionShape3D
            ray.look_at(shape.global_position)
            ray.force_raycast_update()
            if ray.get_collider() != target: errors.append("Cannot reach %s" % key)
        ray.rotation = Vector3.ZERO
        player.position = Vector3(2.15,0,-6.5)
        await _walk("move_right",60)
        if player.position.x > 2.95: errors.append("Closed panel bypass")
        chapter._reveal_hidden_access()
        await _walk("move_right",20)
        if player.position.x > 2.95: errors.append("Moving panel bypass")
        await create_timer(1).timeout
        for i in 2:
            await _walk("move_right",110)
            if player.position.x < 7 or player.position.y > -.7: errors.append("Descent %s" % player.position)
            await _walk("move_left",110)
            if player.position.x > 2.95: errors.append("Ascent %s" % player.position)
        for side in ["move_left","move_right"]:
            player.position = Vector3(2.15,0,-3.15)
            Input.action_press(side)
            await _walk("move_backward",50)
            Input.action_release(side)
        player.position = Layout.START
        await _walk("move_forward",190)
        if player.position.z > -8: errors.append("Study unreachable")
        await _walk("move_backward",190)
        if player.position.z < 0: errors.append("Return blocked")
        chapter.safeguards = true
        player.position.y = -4
        await physics_frame
        await physics_frame
        if chapter.recoveries != 1 or not Layout.inside(player.position): errors.append("Recovery failed")
        if not await AudioTeardown.drain(self, scene):
            errors.append("Audio did not finish")
        for message in errors: push_error(message)
        if errors.is_empty(): print("[house] PASS")
        quit(int(not errors.is_empty()))
    extends SceneTree
    
    ## Checks the first-scene props, spawn height, and pause/resume regression.
    ## Run: godot --headless --path . -s res://tests/ux_regressions_check.gd
    
    const AudioTeardown = preload("res://scripts/audio_teardown.gd")
    const MAIN := "res://scenes/main/main.tscn"
    var errors: Array[String] = []
    
    func _initialize() -> void:
        var packed := load(MAIN) as PackedScene
        if packed == null:
            push_error("Could not load main scene")
            quit(1)
            return
        var main := packed.instantiate()
        root.add_child(main)
        current_scene = main
        await process_frame
        var player := main.get_node("Player") as CharacterBody3D
        var chapter := main.get_node("ChapterOne")
        var pause := main.get_node("PauseMenu")
        var room := main.get_node("Room")
        await physics_frame
        if not is_zero_approx(player.position.y): errors.append("player spawn origin is not aligned to floor y=0")
        if chapter.get_node_or_null("Phone message") != null: errors.append("duplicate physical intro message prop still exists")
        if chapter.get_node_or_null("HiddenShortwaveRadio") == null: errors.append("desk radio is missing")
        if room.get_node_or_null("CorridorEndWall") != null: errors.append("corridor extension is blocked by the original end wall")
        if chapter.power_lights.size() < 6: errors.append("chapter rooms are missing practical light sources")
        for light: OmniLight3D in chapter.power_lights:
            if light.light_energy > 0.01: errors.append("chapter practical light was on before the fuse was replaced")
        var flashlight := player.get_node_or_null("CameraPivot/Camera3D/Flashlight") as SpotLight3D
        if flashlight == null or not flashlight.visible: errors.append("flashlight should start on")
        for path in ["CeilingLamp/Light", "LightingRig/WindowFill", "LightingRig/CorridorFill"]:
            var scene_light := main.get_node_or_null(path) as Light3D
            if scene_light != null and scene_light.light_energy > 0.01:
                errors.append("scene light %s was on before the fuse was replaced" % path)
        Input.action_press("move_forward")
        for _frame in range(108): await physics_frame
        Input.action_release("move_forward")
        if player.global_position.z > -3.4: errors.append("player could not walk from the bedroom into the hall")
        Input.action_press("move_forward")
        for _frame in range(20): await physics_frame
        Input.action_release("move_forward")
        Input.action_press("move_left")
        for _frame in range(42): await physics_frame
        Input.action_release("move_left")
        if player.global_position.x > .95: errors.append("player could not enter the kitchen through the west opening")
        var original_position := player.global_position
        player.velocity = Vector3(1.0, 0.0, 0.0)
        pause.open()
        if not paused: errors.append("pause did not freeze the tree")
        if player.velocity != Vector3.ZERO: errors.append("player velocity was not cleared on pause")
        pause.close()
        await process_frame
        if paused: errors.append("continue left the tree paused")
        if pause.visible: errors.append("pause menu stayed visible after continue")
        if not is_instance_valid(main) or not main.is_inside_tree(): errors.append("continue replaced the running scene")
        if player.global_position.distance_to(original_position) > 0.01: errors.append("player position changed across pause/resume")
        var position_after_resume := player.global_position
        Input.action_press("move_backward")
        for _frame in range(20): await physics_frame
        Input.action_release("move_backward")
        if player.global_position.distance_to(position_after_resume) < 0.1: errors.append("player did not regain movement after resume")
        if DisplayServer.get_name() != "headless" and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
            errors.append("mouse was not recaptured on resume")
        if pause.has_node("Panel/Background") or not pause.get_node("Panel/Dim").material is ShaderMaterial:
            errors.append("pause must overlay the gameplay")
        for key in ["power_restored", "research_note_read", "correct_frequency_found", "photographs_examined", "hidden_access_revealed"]:
            chapter.flags[key] = true
        chapter.handle_prop("chapter_completed", "", "")
        await process_frame
        _press_escape()
        await process_frame
        if not paused or not pause.visible or chapter.get_node("ChapterEnding").layer >= pause.layer:
            errors.append("ending obscures pause")
        _press_escape()
        if paused: errors.append("Esc did not resume the ending")
        await create_timer(8.0).timeout
        var menu := pause.get_node("Panel/Center/ContentCenter/Box/MenuButton") as Button
        if not paused or not pause.visible or not menu.has_focus() or pause.continue_button.visible:
            errors.append("chapter end did not offer an exit (paused=%s, visible=%s, focus=%s, finished=%s)" % [paused, pause.visible, menu.has_focus(), pause.chapter_finished])
        _press_escape()
        await process_frame
        if not pause.visible: errors.append("Esc dismissed chapter exit controls")
        menu.pressed.emit()
        await create_timer(1.0).timeout
        if paused or current_scene == null or current_scene.scene_file_path != "res://scenes/menu/main_menu.tscn":
            errors.append("could not return to main menu after chapter end")
        if not await AudioTeardown.drain(self, current_scene):
            errors.append("Audio did not finish")
        if errors.is_empty():
            print("[ux-regressions] RESULT: PASS")
        else:
            for error in errors: push_error("[ux-regressions] " + error)
        quit(0 if errors.is_empty() else 1)
    
    func _press_escape() -> void:
        var event := InputEventKey.new()
        event.keycode = KEY_ESCAPE
        event.pressed = true
        root.push_input(event)
        event.pressed = false
        root.push_input(event)
    fov = 75.0
    current = true
    
    [node name="InteractionRay" type="RayCast3D" parent="CameraPivot/Camera3D"]
    target_position = Vector3(0, 0, -2.5)
    collision_mask = 3
    collide_with_areas = true
    
    [node name="Flashlight" type="SpotLight3D" parent="CameraPivot/Camera3D" groups=["graphics_quality_light"]]
    position = Vector3(0.12, -0.08, -0.18)
    light_color = Color(0.86, 0.92, 1, 1)
    light_energy = 5.5
    light_specular = 0.65
    tests/chapter_one_check.gd:33:            chapter.get_node("Research notebook").interact(null)
    tests/chapter_one_check.gd:57:        chapter.get_node("Spare fuse").interact(null)
    tests/chapter_one_check.gd:64:        chapter.get_node("Research notebook").interact(null)
    tests/chapter_one_check.gd:65:        _check(hud.active_message_text.contains("mamá") and hud.active_message_text.contains("88,7"), "parents and frequency")
    tests/chapter_one_check.gd:67:        _check(chapter.radio_open, "tuner unlocked")
    tests/chapter_one_check.gd:68:        chapter.tuned_frequency = 88.7
    tests/arrival_check.gd:118:    _check(not chapter.has_node("Spare fuse") and scene.get_node("CeilingLamp/Light").visible,"Lost room state")
    tests/ux_regressions_check.gd:27:    if chapter.get_node_or_null("HiddenShortwaveRadio") == null: errors.append("desk radio is missing")
    tests/ux_regressions_check.gd:69:    for key in ["power_restored", "research_note_read", "correct_frequency_found", "photographs_examined", "hidden_access_revealed"]:
    tests/landing_page_check.mjs:12:const repositoryUrl = "https://github.com/luuchorocha/the-last-frequency";
    tests/landing_page_check.mjs:13:const pagesUrl = "https://luuchorocha.github.io/the-last-frequency/";
    tests/landing_page_check.mjs:145:test("radio tuner interaction has an accessible, no-JavaScript baseline", () => {
    tests/landing_page_check.mjs:150:    assert.ok(button, "missing tuner button");
    tests/landing_page_check.mjs:154:    assert.ok(status, "missing tuner status region");
    tests/landing_page_check.mjs:186:    const frequency = {
    tests/landing_page_check.mjs:195:        "radio-frecuencia": frequency,
    tests/landing_page_check.mjs:223:    return { attributes, button, frequency, label, status, timers, widget };
    tests/landing_page_check.mjs:226:test("tuner scans the dial and settles on 88.7 MHz", () => {
    tests/landing_page_check.mjs:227:    const tuner = runTuner(false);
    tests/landing_page_check.mjs:229:    assert.equal(tuner.widget.classList.contains("is-tuning"), true);
    tests/landing_page_check.mjs:230:    assert.equal(tuner.button.getAttribute("aria-pressed"), "true");
    tests/landing_page_check.mjs:231:    assert.equal(tuner.widget.getAttribute("aria-busy"), "true");
    tests/landing_page_check.mjs:232:    assert.equal(tuner.label.textContent, "Buscando señal…");
    tests/landing_page_check.mjs:235:        tuner.timers.interval();
    tests/landing_page_check.mjs:237:    assert.equal(tuner.timers.interval, null, "scan should stop after sampling the dial");
    tests/landing_page_check.mjs:238:    assert.equal(typeof tuner.timers.timeout, "function", "tuner should schedule settling on the signal");
    tests/landing_page_check.mjs:239:    tuner.timers.timeout();
    tests/landing_page_check.mjs:241:    assert.equal(tuner.widget.classList.contains("is-tuning"), false);
    tests/landing_page_check.mjs:242:    assert.equal(tuner.widget.classList.contains("is-tuned"), true);
    tests/landing_page_check.mjs:243:    assert.equal(tuner.widget.getAttribute("aria-busy"), null);
    tests/landing_page_check.mjs:244:    assert.equal(tuner.button.getAttribute("aria-pressed"), "false");
    tests/landing_page_check.mjs:245:    assert.equal(tuner.frequency.textContent, "88.7 MHz");
    tests/landing_page_check.mjs:246:    assert.equal(tuner.label.textContent, "Sintonizar de nuevo");
    tests/landing_page_check.mjs:247:    assert.equal(tuner.status.textContent, "Señal encontrada. «No deberías haber vuelto.»");
    tests/landing_page_check.mjs:250:test("tuner respects reduced-motion preferences", () => {
    tests/landing_page_check.mjs:251:    const tuner = runTuner(true);
    tests/landing_page_check.mjs:253:    assert.equal(tuner.widget.classList.contains("is-tuning"), true);
    tests/landing_page_check.mjs:254:    assert.equal(tuner.timers.interval, null, "reduced motion should skip the ticking dial");
    tests/landing_page_check.mjs:255:    assert.equal(typeof tuner.timers.timeout, "function");
    tests/landing_page_check.mjs:256:    tuner.timers.timeout();
    tests/landing_page_check.mjs:258:    assert.equal(tuner.widget.classList.contains("is-tuned"), true);
    tests/landing_page_check.mjs:259:    assert.equal(tuner.frequency.textContent, "88.7 MHz");
    tests/landing_page_check.mjs:260:    assert.equal(tuner.status.textContent, "Señal encontrada. «No deberías haber vuelto.»");
    tests/house_check.gd:66:        "Spare fuse": Vector3(-1.45,0,.05), "Keys": Vector3(2,0,1),
    tests/house_check.gd:68:        "Fuse box": Vector3(-1.8,0,-6.7), "Research notebook": Vector3(.45,0,-9.2),
    tests/house_check.gd:69:        "HiddenShortwaveRadio": Vector3(.65,0,-9.25),
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    extends RefCounted
    ## Clear interior footprints (x,z). Shared thresholds belong to the adjoining slab.
    const ENTRY := Rect2(-3,-2.25,6,4.5)
    const HALL := Rect2(1.35,-7.5,1.6,5)
    const KITCHEN := Rect2(-3,-7.5,4.2,5)
    const STUDY := Rect2(-2.05,-11.65,5,4)
    const SERVICE := Rect2(3.2,-7.2,4.5,1.4)
    const THRESHOLD := Rect2(1.65,2.25,1,.25)
    const YARD := Rect2(-6.5,2.5,13,15)
    const HEIGHT := 2.8
    const DOOR := 2.15
    const PORCH := Rect2(-3.25,2.5,6.5,2)
    const PATH := Rect2(DOOR-.83,PORCH.end.y,1.66,17*.75)
    const TABLE := Vector3(-.9,0,-5.3)
    const DESK := Vector3(-.1,0,-10.7)
    const START := Vector3(2.15,0,1.45)
    
    static func inside(p: Vector3) -> bool:
        var q := Vector2(p.x,p.z)
        if SERVICE.grow(.13).has_point(q):
            return p.y >= -.95 and p.y < .5
        for area: Rect2 in [ENTRY,HALL,KITCHEN,STUDY]:
            if area.grow(.13).has_point(q):
                return p.y >= -.15 and p.y < .5
        return false
    
    static func playable(p: Vector3) -> bool:
        if inside(p):
            return true
        var q := Vector2(p.x,p.z)
        return p.y >= -.15 and p.y < .5 and (THRESHOLD.has_point(q) or YARD.has_point(q))
    ✓ • 0ms

## Activity

    $ work=$(mktemp -d /tmp/tlf-review.XXXXXXXX)
        echo "$work"
        export XDG_DATA_HOME="$work/data"
        for test in arrival storm house chapter_one ux_regressions reveal graphics intro_voice; do
          opts=(--fixed-fps 60)
          if [[ "$test" == intro_voice ]]; then opts=(); fi
          timeout 50 godot --headless --path . "${opts[@]}" -s "res://tests/${test}_check.gd" > "$work/$test.log" 2>&1
          echo "$test status $?"
          tail -10 "$work/$test.log"
        done
    /tmp/tlf-review.EoDVVGEU
    arrival status 0
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [arrival] PASS
    storm status 0
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [storm] PASS
    house status 0
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    WARNING: Outside house at (1.988431, -4.0, 2.037126)
         at: push_warning (core/variant/variant_utility.cpp:1034)
         GDScript backtrace (most recent call first):
             [0] _physics_process (res://scripts/world/chapter_one.gd:247)
    [house] PASS
    chapter_one status 0
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [chapter1] PASS
    ux_regressions status 0
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [ux-regressions] RESULT: PASS
    reveal status 0
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [reveal] PASS
    graphics status 0
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [graphics] RESULT: PASS (all checks green)
    intro_voice status 0
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [intro-voice] PASS
    ✓ • 38.47s

## User

continue

## Assistant

I found a few places where the game asks players to know something before it teaches them. I’ll check those against the running game and verify a possible issue with the performance benchmark.

## Activity

    $ cat tools/benchmark_perf.gd | head -223; cat scripts/graphics/graphics.gd; head -122 tests/graphics_check.gd; cat scripts/settings.gd | head -129; rg -n 'unique_name|package/name' tools/export_presets.cfg.example; cat tests/intro_voice_check.gd
    extends SceneTree
    ## Windowed performance capture for arrival and Chapter One.
    ## Run with: godot --path . -s res://tools/benchmark_perf.gd -- --size=1280x720 --presets=low,medium,high
    ## --size selects the measured window resolution (defaults to 1280x720).
    ## --scale selects the 3D render scale (defaults to 1.0; e.g. 0.75 with FSR).
    ## --no=ssao,glow forces those quality-profile keys off for the run.
    ## --set=positional_shadow_atlas_size=1024 overrides profile keys to a value.
    
    const ARRIVAL_SCENE := "res://scenes/main/arrival.tscn"
    const AudioTeardown = preload("res://scripts/audio_teardown.gd")
    const MAIN_SCENE := "res://scenes/main/main.tscn"
    const GRAPHICS_POSES := preload("res://tools/graphics_poses.gd")
    const POSES: Dictionary = GRAPHICS_POSES.POSES
    const WARMUP_FRAMES := 10
    const SAMPLED_FRAMES := 60
    const SAMPLE_KEYS := ["frame_times_ms", "cpu_render_ms", "gpu_render_ms", "draw_calls", "objects", "primitives", "video_mem_bytes"]
    
    var _latest_delta := 0.0
    var _out_path := "user://perf_report.json"
    var _presets: Array[String] = ["low", "medium", "high"]
    var _size := Vector2i(1280, 720)
    var _render_scale := 1.0
    var _disable: Array[String] = []
    var _set: Dictionary = {}
    
    func _initialize() -> void:
        _parse_args()
        if DisplayServer.get_name() == "headless":
            push_error("The performance benchmark requires a windowed rendering device.")
            quit(2)
            return
        call_deferred("_run")
    
    func _process(delta: float) -> bool:
        _latest_delta = delta
        return false
    
    func _parse_args() -> void:
        for arg: String in OS.get_cmdline_user_args():
            var value := arg.get_slice("=", 1)
            if arg.begins_with("--out="):
                _out_path = value
            elif arg.begins_with("--presets="):
                _presets.clear()
                for preset: String in value.split(",", false):
                    if preset in ["low", "medium", "high"]:
                        _presets.append(preset)
                if _presets.is_empty():
                    _presets = ["low", "medium", "high"]
            elif arg.begins_with("--size="):
                var width := int(value.get_slice("x", 0))
                var height := int(value.get_slice("x", 1))
                if width >= 320 and height >= 240:
                    _size = Vector2i(width, height)
            elif arg.begins_with("--scale="):
                var scale := float(value)
                if scale > 0.0 and scale <= 1.0:
                    _render_scale = scale
            elif arg.begins_with("--no="):
                # Force individual quality-profile keys off, e.g. --no=ssao,glow
                _disable.clear()
                for key: String in value.split(",", false):
                    if not key.is_empty():
                        _disable.append(key)
            elif arg.begins_with("--set="):
                # Override profile keys to a value, e.g. --set=ssao_quality=0
                var pair := value.split("=", false)
                if pair.size() == 2 and not pair[0].is_empty():
                    _set[pair[0]] = pair[1]
    
    func _run() -> void:
        await process_frame
        var settings := root.get_node_or_null("Settings")
        if settings == null:
            push_error("Settings autoload missing.")
            quit(2)
            return
        var old_settings := {
            "brightness": settings.get("brightness"),
            "window_size": settings.get("window_size"),
            "render_scale": settings.get("render_scale"),
            "quality": settings.get("quality"),
            "fullscreen": settings.get("fullscreen"),
            "vsync": settings.get("vsync"),
            "show_fps": settings.get("show_fps"),
        }
        settings.call("set_fullscreen", false)
        settings.call("set_window_size", _size)
        settings.call("set_render_scale", _render_scale)
        settings.call("set_show_fps", false)
        DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
        var viewport_rid := root.get_viewport_rid()
        RenderingServer.viewport_set_measure_render_time(viewport_rid, true)
        var report := {
            "format_version": 1,
            "renderer": str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "unknown")),
            "adapter": RenderingServer.get_video_adapter_name(),
            "resolution": {"width": _size.x, "height": _size.y},
            "render_scale": _render_scale,
            "disabled_profile_keys": _disable.duplicate(),
            "profile_overrides": _set.duplicate(),
            "warmup_frames_per_pose": WARMUP_FRAMES,
            "sampled_frames_per_pose": SAMPLED_FRAMES,
            "poses": {
                "arrival": GRAPHICS_POSES.ARRIVAL_POSES.keys(),
                "main": POSES.keys(),
            },
            "scenes": {},
        }
        for preset: String in _presets:
            settings.call("set_quality", preset)
            _apply_profile_overrides()
            for i in 3:
                await process_frame
            var arrival_result := await _benchmark_variant(ARRIVAL_SCENE, "arrival", "dark", viewport_rid)
            _add_variant_report(report, "arrival", preset, "dark", arrival_result)
            var dark_result := await _benchmark_variant(MAIN_SCENE, "main", "dark", viewport_rid)
            _add_variant_report(report, "main", preset, "dark", dark_result)
            var powered_result := await _benchmark_variant(MAIN_SCENE, "main", "powered", viewport_rid)
            _add_variant_report(report, "main", preset, "powered", powered_result)
        _write_report(report)
        settings.call("set_brightness", old_settings["brightness"])
        settings.call("set_quality", old_settings["quality"])
        settings.call("set_render_scale", old_settings["render_scale"])
        settings.call("set_window_size", old_settings["window_size"])
        settings.call("set_fullscreen", old_settings["fullscreen"])
        settings.call("set_vsync", old_settings["vsync"])
        settings.call("set_show_fps", old_settings["show_fps"])
        RenderingServer.viewport_set_measure_render_time(viewport_rid, false)
        print("[benchmark] report -> ", ProjectSettings.globalize_path(_out_path))
        quit(0 if await AudioTeardown.drain(self) else 1)
    
    func _apply_profile_overrides() -> void:
        # Forces the listed quality-profile keys off, and/or sets them to a given
        # value, so individual effects can be priced against each other. Graphics
        # re-derives its profile only on Settings.changed, and later scene nodes
        # inherit it on node add.
        if _disable.is_empty() and _set.is_empty():
            return
        var graphics := root.get_node_or_null("Graphics")
        if graphics == null:
            return
        var profile: Dictionary = (graphics.get("profile") as Dictionary).duplicate()
        for key: String in _disable:
            if not profile.has(key):
                push_warning("Unknown quality-profile key ignored: " + key)
                continue
            var value: Variant = profile[key]
            profile[key] = false if value is bool else 0
        for key: String in _set:
            if not profile.has(key):
                push_warning("Unknown quality-profile key ignored: " + key)
                continue
            var raw := str(_set[key])
            var current: Variant = profile[key]
            if current is bool:
                profile[key] = raw == "true" or raw == "1"
            elif current is int:
                profile[key] = int(raw)
            elif current is float:
                profile[key] = float(raw)
            else:
                push_warning("Cannot override non-numeric quality-profile key: " + key)
        graphics.set("profile", profile)
    
    func _benchmark_variant(scene_path: String, scene_name: String, state: String, viewport_rid: RID) -> Dictionary:
        var started_usec := Time.get_ticks_usec()
        var packed := load(scene_path) as PackedScene
        if packed == null:
            push_error("Failed to load benchmark scene: " + scene_path)
            return {"load_ms": 0.0, "poses": [], "aggregate": _summarize(_new_samples())}
        var scene := packed.instantiate() as Node3D
        root.add_child(scene)
        var load_ms := float(Time.get_ticks_usec() - started_usec) / 1000.0
        for i in 3:
            await process_frame
        var player := scene.get_node_or_null("Player") as CharacterBody3D
        var camera := player.get_node_or_null("CameraPivot/Camera3D") as Camera3D if player != null else null
        var flashlight := player.get_node_or_null("CameraPivot/Camera3D/Flashlight") as SpotLight3D if player != null else null
        if player == null or camera == null:
            push_error("Player camera missing in " + scene_path)
            scene.queue_free()
            return {"load_ms": load_ms, "poses": [], "aggregate": _summarize(_new_samples())}
        player.set_physics_process(false)
        if scene_name == "main":
            var chapter := scene.get_node_or_null("ChapterOne")
            if chapter != null:
                chapter.call("_set_scene_lighting", state == "powered")
            for i in 3:
                await process_frame
        _apply_profile_overrides()
        var pose_results: Array[Dictionary] = []
        var aggregate_samples := _new_samples()
        var poses: Dictionary = GRAPHICS_POSES.ARRIVAL_POSES if scene_name == "arrival" else POSES
        for pose_name: String in poses:
            var pose: Dictionary = poses[pose_name]
            _place_camera(player, camera, flashlight, pose)
            for warmup in WARMUP_FRAMES:
                await process_frame
            var samples := _new_samples()
            for frame in SAMPLED_FRAMES:
                await process_frame
                _record_sample(samples, viewport_rid)
            for key: String in SAMPLE_KEYS:
                aggregate_samples[key].append_array(samples[key])
            var pose_result := _summarize(samples)
            pose_result["pose"] = pose_name
            pose_results.append(pose_result)
            print("[benchmark] %s/%s/%s/%s: %.1f FPS, p99 %.2f ms" % [
                    scene_name, state, pose_name, root.get_node("Settings").get("quality"),
                    float(pose_result["mean_fps"]), float(pose_result["p99_frame_time_ms"])])
        var result := {
            "load_ms": load_ms,
            "poses": pose_results,
            "aggregate": _summarize(aggregate_samples),
        }
        scene.queue_free()
        await process_frame
        return result
    
    func _place_camera(player: CharacterBody3D, camera: Camera3D, flashlight: SpotLight3D, pose: Dictionary) -> void:
        var position: Vector3 = pose["position"]
    extends Node
    ## Applies rendering preferences from Settings. Owns the root viewport's 3D
    ## scaling, antialiasing and shadow atlas; the brightness and quality switches
    ## of WorldEnvironment nodes; registered reflection probes; and registered
    ## post-process layers. Scenes register optional features via groups, so this
    ## controller never needs fixed scene paths.
    
    const QualityProfiles = preload("res://scripts/graphics/quality_profiles.gd")
    const PROBE_GROUP := &"graphics_reflection_probe"
    const POST_FX_GROUP := &"graphics_post_fx"
    const QUALITY_LIGHT_GROUP := &"graphics_quality_light"
    
    var profile: Dictionary = {}
    
    func _ready() -> void:
        process_mode = Node.PROCESS_MODE_ALWAYS
        Settings.changed.connect(_on_settings_changed)
        get_tree().node_added.connect(_on_node_added)
        apply()
    
    func _on_settings_changed() -> void:
        apply()
    
    func _on_node_added(node: Node) -> void:
        apply_to_node(node)
    
    ## Reapplies everything after a scene changed or a registered feature became
    ## ready. Cheap enough to call from scene _ready() methods.
    func apply() -> void:
        profile = QualityProfiles.get_profile(Settings.quality)
        _apply_viewport()
        for node in get_tree().root.find_children("*", "WorldEnvironment", true, false):
            _apply_environment((node as WorldEnvironment).environment)
        for node in get_tree().get_nodes_in_group(PROBE_GROUP):
            _apply_reflection_probe(node as ReflectionProbe)
        for node in get_tree().get_nodes_in_group(POST_FX_GROUP):
            _apply_post_fx(node)
        for node in get_tree().get_nodes_in_group(QUALITY_LIGHT_GROUP):
            _apply_light(node as Light3D)
    
    ## Applies this controller's ownership to one node. Also called by feature
    ## scripts when they finish _ready() and join their group.
    func apply_to_node(node: Node) -> void:
        if node == null or not is_instance_valid(node) or not node.is_inside_tree():
            return
        if not (node is WorldEnvironment or node is Light3D or node is ReflectionProbe or node is CanvasLayer):
            return
        if node is WorldEnvironment:
            _apply_environment((node as WorldEnvironment).environment)
        if node.is_in_group(PROBE_GROUP) and node is ReflectionProbe:
            _apply_reflection_probe(node as ReflectionProbe)
        if node.is_in_group(POST_FX_GROUP):
            _apply_post_fx(node)
        if node.is_in_group(QUALITY_LIGHT_GROUP) and node is Light3D:
            _apply_light(node as Light3D)
    
    func _apply_viewport() -> void:
        var win := get_window()
        win.scaling_3d_scale = Settings.render_scale
        win.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if Settings.render_scale < 0.999 else Viewport.SCALING_3D_MODE_BILINEAR
        win.msaa_3d = int(profile["msaa_3d"]) as Viewport.MSAA
        win.screen_space_aa = int(profile["screen_space_aa"]) as Viewport.ScreenSpaceAA
        win.use_taa = false
        win.use_debanding = true
        win.anisotropic_filtering_level = int(profile["anisotropic_filtering_level"]) as Viewport.AnisotropicFiltering
        win.positional_shadow_atlas_size = int(profile["positional_shadow_atlas_size"])
        RenderingServer.directional_shadow_atlas_set_size(int(profile["directional_shadow_size"]), false)
        RenderingServer.directional_soft_shadow_filter_set_quality(int(profile["shadow_filter_quality"]))
        RenderingServer.positional_soft_shadow_filter_set_quality(int(profile["shadow_filter_quality"]))
    
    func _apply_environment(env: Environment) -> void:
        if env == null:
            return
        # Brightness is the user's final world-display control. Quality toggles
        # capabilities without rewriting the authored look (colours, densities,
        # exposure, radii and intensities).
        env.adjustment_enabled = true
        env.adjustment_brightness = Settings.brightness
        env.ssao_enabled = bool(profile["ssao"])
        RenderingServer.environment_set_ssao_quality(int(profile["ssao_quality"]), true, 0.5, 2, 50.0, 300.0)
        env.glow_enabled = bool(profile["glow"])
        RenderingServer.environment_glow_set_use_bicubic_upscale(Settings.quality == QualityProfiles.HIGH)
        env.volumetric_fog_enabled = bool(profile["volumetric_fog"])
        RenderingServer.environment_set_volumetric_fog_volume_size(int(profile["volumetric_fog_size"]), 64)
    
    func _apply_reflection_probe(probe: ReflectionProbe) -> void:
        if probe == null:
            return
        probe.visible = bool(profile["reflection_probe"])
        probe.enable_shadows = bool(profile["reflection_probe_shadows"])
    
    func _apply_post_fx(node: Node) -> void:
        if node.has_method("apply_quality_profile"):
            node.call("apply_quality_profile", profile)
    
    func _apply_light(light: Light3D) -> void:
        if light == null:
            return
        # Keep authored base values so repeated preset changes never compound.
        if not light.has_meta("_graphics_base_light_size"):
            light.set_meta("_graphics_base_light_size", light.light_size)
            light.set_meta("_graphics_base_shadow_blur", light.shadow_blur)
            light.set_meta("_graphics_base_shadow_enabled", light.shadow_enabled)
        var softness := float(profile["shadow_softness"])
        light.light_size = float(light.get_meta("_graphics_base_light_size")) * softness
        light.shadow_blur = float(light.get_meta("_graphics_base_shadow_blur")) * softness
        light.shadow_enabled = bool(profile["shadows"]) and bool(light.get_meta("_graphics_base_shadow_enabled", light.shadow_enabled))
        if light is OmniLight3D:
            (light as OmniLight3D).omni_shadow_mode = int(profile["omni_shadow_mode"]) as OmniLight3D.ShadowMode
        if light.has_method("apply_quality_profile"):
            light.call("apply_quality_profile", profile)
    extends SceneTree
    ## Graphics acceptance check (headless, no window needed):
    ##
    ##   godot --headless --path . --fixed-fps 60 -s res://tests/graphics_check.gd
    ##
    ## Verifies the Forward+ desktop configuration, the native-resolution default,
    ## the quality-preset data and its application to viewport/environment/
    ## reflection probe/post-FX, the independent 3D render scale, the lighting rig
    ## (moon/window/lamp/flashlight shadows), textured surfaces and their import
    ## settings, the exterior backdrop, and the UI layer ordering.
    ## Exits with code 0 when every check passes, 1 otherwise.
    
    const MAIN_SCENE := "res://scenes/main/main.tscn"
    const AudioTeardown = preload("res://scripts/audio_teardown.gd")
    const QUALITY_PROFILES := preload("res://scripts/graphics/quality_profiles.gd")
    const TEXTURE_BASES: Array[String] = [
        "plaster_wall", "plaster_ceiling", "ceiling_boards", "floor_wood",
        "furniture_wood", "painted_metal", "fabric", "brass",
        "ground", "stone", "roof_shingle", "bark", "foliage", "outdoor_timber", "paper",
    ]
    const MATERIAL_BASES: Array[String] = [
        "plaster_wall", "plaster_ceiling", "ceiling_boards", "floor_wood",
        "furniture_wood", "painted_metal", "fabric", "brass",
        "ground", "stone", "roof_shingle", "bark", "foliage", "outdoor_timber", "paper",
    ]
    
    var failures: Array[String] = []
    var main: Node3D
    var settings: Node
    var graphics: Node
    var env: Environment
    var post_material: ShaderMaterial
    var probe: ReflectionProbe
    var frames := 0
    var checks_done := false
    
    func _initialize() -> void:
        _check_project_settings()
        _check_asset_files()
        settings = root.get_node_or_null("Settings")
        graphics = root.get_node_or_null("Graphics")
        if settings == null:
            failures.append("Settings autoload missing")
        if graphics == null:
            failures.append("Graphics autoload missing")
        if settings == null or graphics == null:
            _finish()
            return
        var packed: Resource = load(MAIN_SCENE)
        if packed == null or not (packed is PackedScene):
            failures.append("main.tscn failed to load")
            _finish()
            return
        main = packed.instantiate()
        root.add_child(main)
    
    func _process(_delta: float) -> bool:
        if checks_done:
            return false
        frames += 1
        # Room and lamp build their visual nodes in _ready, which runs after the
        # first tree iteration when the scene is added from _initialize.
        if frames < 3:
            return false
        checks_done = true
        _run_checks()
        return false
    
    func _run_checks() -> void:
        # Let the Settings autoload finish loading first. Resetting during
        # SceneTree._initialize would be overwritten by its later _ready() load.
        settings.call("reset_to_defaults")
        _check_settings_defaults()
        _check_settings_video_toggles()
        _check_scene_structure()
        _check_materials()
        _check_material_assignments()
        _check_quality_profiles()
        _check_quality_application()
        _check_render_scale_independence()
        _check_brightness_isolation()
        await _check_native_window_follow()
        settings.call("reset_to_defaults")
        if not await AudioTeardown.drain(self, main):
            failures.append("Audio did not finish")
        _finish()
    
    ## canvas_items keeps the UI reference canvas fixed while the 3D target follows
    ## the drawable window size at 100% render scale.
    func _check_native_window_follow() -> void:
        var original_size := DisplayServer.window_get_size()
        var resized := Vector2i(960, 540)
        DisplayServer.window_set_size(resized)
        for i in 3:
            await process_frame
        var actual_size := DisplayServer.window_get_size()
        _expect(actual_size == resized, "window resize did not reach 960x540")
        # Godot's headless display driver exposes a 64x64 root and a 4x4 dummy
        # texture, so only a real display can validate the physical render target.
        if DisplayServer.get_name() != "headless":
            _expect(root.size == actual_size,
                    "root viewport size %s does not follow the window %s" % [str(root.size), str(actual_size)])
            var texture_size := Vector2i(root.get_texture().get_size())
            _expect(texture_size == actual_size,
                    "native 3D target %s does not match the window %s" % [str(texture_size), str(actual_size)])
        _expect(is_equal_approx(root.scaling_3d_scale, 1.0),
                "quality settings changed native render scale during resize")
        _expect(root.content_scale_size == Vector2i(1280, 720),
                "window resize changed the 1280x720 UI reference canvas")
        DisplayServer.window_set_size(original_size)
        for i in 3:
            await process_frame
    
    func _check_project_settings() -> void:
        _expect(
                str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "")) == "forward_plus",
                "renderer is not forward_plus")
        _expect(
                int(ProjectSettings.get_setting("display/window/size/viewport_width", 0)) == 1280
                and int(ProjectSettings.get_setting("display/window/size/viewport_height", 0)) == 720,
                "UI reference viewport is not 1280x720")
        _expect(
    extends Node
    ## Global game settings autoload: brightness, window resolution, 3D render
    ## scale, graphics quality and fullscreen. Persisted to user://settings.cfg
    ## so choices survive between runs. Display-mode settings are applied here;
    ## the Graphics autoload listens for `changed` and applies rendering quality,
    ## brightness and viewport settings. Also owns the F11 fullscreen and F3 FPS hotkeys.
    
    signal changed
    
    const CONFIG_PATH := "user://settings.cfg"
    const SECTION := "video"
    const CONFIG_VERSION := 2
    const BRIGHTNESS_MIN := 0.5
    const BRIGHTNESS_MAX := 1.5
    
    const DEFAULT_BRIGHTNESS := 1.0
    const DEFAULT_WINDOW_SIZE := Vector2i(1280, 720)
    const DEFAULT_RENDER_SCALE := 1.0
    const DEFAULT_QUALITY := "medium"
    const DEFAULT_FULLSCREEN := false
    const DEFAULT_VSYNC := true
    const DEFAULT_SHOW_FPS := false
    
    ## Preset OS window resolutions offered in the configuration screen.
    const WINDOW_SIZES: Array[Vector2i] = [
        Vector2i(960, 540),
        Vector2i(1280, 720),
        Vector2i(1600, 900),
        Vector2i(1920, 1080),
    ]
    ## Explicit 3D render scales. 1.0 renders 3D at the real window resolution.
    const RENDER_SCALES: Array[float] = [1.0, 0.75, 0.5]
    const RENDER_SCALE_LABELS: Array[String] = ["Nativa (100%)", "75%", "50%"]
    const QUALITY_IDS: Array[String] = ["low", "medium", "high"]
    const QUALITY_LABELS := {
        "low": "Baja",
        "medium": "Media",
        "high": "Alta",
    }
    
    var brightness: float = DEFAULT_BRIGHTNESS
    var window_size: Vector2i = DEFAULT_WINDOW_SIZE
    var render_scale: float = DEFAULT_RENDER_SCALE
    var quality: String = DEFAULT_QUALITY
    var fullscreen: bool = DEFAULT_FULLSCREEN
    var vsync: bool = DEFAULT_VSYNC
    var camera_motion := true
    var show_fps: bool = DEFAULT_SHOW_FPS
    
    func _ready() -> void:
        # F11 must toggle fullscreen even while the pause menu has the tree
        # frozen, so this autoload keeps processing input.
        process_mode = Node.PROCESS_MODE_ALWAYS
        _load()
        _apply_display()
    
    func _unhandled_input(event: InputEvent) -> void:
        # is_action_pressed() ignores key echo events: holding F11 toggles once.
        if event.is_action_pressed("fullscreen"):
            set_fullscreen(not fullscreen)
        elif event.is_action_pressed("toggle_fps"):
            set_show_fps(not show_fps)
    
    func set_brightness(value: float) -> void:
        brightness = clampf(value, BRIGHTNESS_MIN, BRIGHTNESS_MAX)
        _save()
        changed.emit()
    
    func set_window_size(value: Vector2i) -> void:
        if value.x <= 0 or value.y <= 0:
            return
        window_size = value
        _apply_window_size()
        _save()
        changed.emit()
    
    func set_render_scale(value: float) -> void:
        var scale := _sanitize_render_scale(value)
        render_scale = scale
        _save()
        changed.emit()
    
    func set_quality(value: String) -> void:
        quality = _sanitize_quality(value)
        _save()
        changed.emit()
    
    func set_fullscreen(value: bool) -> void:
        fullscreen = value
        _apply_fullscreen()
        _save()
        changed.emit()
    
    func set_vsync(value: bool) -> void:
        vsync = value
        _apply_vsync()
        _save()
        changed.emit()
    
    func set_camera_motion(value: bool) -> void:
        camera_motion = value
        _save()
        changed.emit()
    
    func set_show_fps(value: bool) -> void:
        show_fps = value
        _save()
        changed.emit()
    
    ## Restores every setting to its default and persists the result.
    func reset_to_defaults() -> void:
        brightness = DEFAULT_BRIGHTNESS
        window_size = DEFAULT_WINDOW_SIZE
        render_scale = DEFAULT_RENDER_SCALE
        quality = DEFAULT_QUALITY
        fullscreen = DEFAULT_FULLSCREEN
        vsync = DEFAULT_VSYNC
        camera_motion = true
        show_fps = DEFAULT_SHOW_FPS
        _apply_display()
        _save()
        changed.emit()
    
    ## Reloads persisted settings and reapplies them. Useful after external
    ## configuration changes and for exercising migration paths.
    func reload() -> void:
        _load()
        _apply_display()
        changed.emit()
    49:package/unique_name="com.luchorocha.thelastfrequenct"
    50:package/name="La Última Frecuencia"
    extends SceneTree
    ## Use real time so the Theora decoder and the audio clock stay together.
    const AudioTeardown = preload("res://scripts/audio_teardown.gd")
    
    func _initialize() -> void:
        _run.call_deferred()
    
    func _run() -> void:
        create_timer(42.0).timeout.connect(func(): quit(1))
        for skip in [true, false]:
            change_scene_to_file("res://scenes/cinematics/intro.tscn")
            await scene_changed
            var intro := current_scene
            var voice := intro.get_node("PhoneVoice") as AudioStreamPlayer
            var video := intro.get_node("VideoPlayer") as VideoStreamPlayer
            var caption := intro.get_node("Subtitle") as Label
            await create_timer(8.0).timeout
            assert(not voice.playing and not caption.visible)
            await create_timer(2.5).timeout
            assert(voice.playing and caption.visible and video.volume_db < 0)
            if skip:
                var key := InputEventKey.new()
                key.keycode = KEY_SPACE
                key.pressed = true
                root.push_input(key)
                assert(not voice.playing and intro.recap_pending)
            else:
                await create_timer(8.6).timeout
                assert(not voice.playing and not caption.visible and intro.next_cue == 4)
            await scene_changed
            assert(current_scene.scene_file_path == "res://scenes/main/arrival.tscn")
            await create_timer(.7).timeout
        if not await AudioTeardown.drain(self, current_scene):
            quit(1)
            return
        print("[intro-voice] PASS")
        quit()
    ✓ • 0ms

## Activity

    $ cat scripts/graphics/graphics.gd; head -100 scripts/graphics/quality_profiles.gd; cat tools/graphics_poses.gd; cat scripts/audio_teardown.gd; rg -n 'hours|Clock|03:17|sintonía' docs/CHAPTER1_NARRATIVE_PLAN.md; cat .github/workflows/pages.yml
    extends Node
    ## Applies rendering preferences from Settings. Owns the root viewport's 3D
    ## scaling, antialiasing and shadow atlas; the brightness and quality switches
    ## of WorldEnvironment nodes; registered reflection probes; and registered
    ## post-process layers. Scenes register optional features via groups, so this
    ## controller never needs fixed scene paths.
    
    const QualityProfiles = preload("res://scripts/graphics/quality_profiles.gd")
    const PROBE_GROUP := &"graphics_reflection_probe"
    const POST_FX_GROUP := &"graphics_post_fx"
    const QUALITY_LIGHT_GROUP := &"graphics_quality_light"
    
    var profile: Dictionary = {}
    
    func _ready() -> void:
        process_mode = Node.PROCESS_MODE_ALWAYS
        Settings.changed.connect(_on_settings_changed)
        get_tree().node_added.connect(_on_node_added)
        apply()
    
    func _on_settings_changed() -> void:
        apply()
    
    func _on_node_added(node: Node) -> void:
        apply_to_node(node)
    
    ## Reapplies everything after a scene changed or a registered feature became
    ## ready. Cheap enough to call from scene _ready() methods.
    func apply() -> void:
        profile = QualityProfiles.get_profile(Settings.quality)
        _apply_viewport()
        for node in get_tree().root.find_children("*", "WorldEnvironment", true, false):
            _apply_environment((node as WorldEnvironment).environment)
        for node in get_tree().get_nodes_in_group(PROBE_GROUP):
            _apply_reflection_probe(node as ReflectionProbe)
        for node in get_tree().get_nodes_in_group(POST_FX_GROUP):
            _apply_post_fx(node)
        for node in get_tree().get_nodes_in_group(QUALITY_LIGHT_GROUP):
            _apply_light(node as Light3D)
    
    ## Applies this controller's ownership to one node. Also called by feature
    ## scripts when they finish _ready() and join their group.
    func apply_to_node(node: Node) -> void:
        if node == null or not is_instance_valid(node) or not node.is_inside_tree():
            return
        if not (node is WorldEnvironment or node is Light3D or node is ReflectionProbe or node is CanvasLayer):
            return
        if node is WorldEnvironment:
            _apply_environment((node as WorldEnvironment).environment)
        if node.is_in_group(PROBE_GROUP) and node is ReflectionProbe:
            _apply_reflection_probe(node as ReflectionProbe)
        if node.is_in_group(POST_FX_GROUP):
            _apply_post_fx(node)
        if node.is_in_group(QUALITY_LIGHT_GROUP) and node is Light3D:
            _apply_light(node as Light3D)
    
    func _apply_viewport() -> void:
        var win := get_window()
        win.scaling_3d_scale = Settings.render_scale
        win.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if Settings.render_scale < 0.999 else Viewport.SCALING_3D_MODE_BILINEAR
        win.msaa_3d = int(profile["msaa_3d"]) as Viewport.MSAA
        win.screen_space_aa = int(profile["screen_space_aa"]) as Viewport.ScreenSpaceAA
        win.use_taa = false
        win.use_debanding = true
        win.anisotropic_filtering_level = int(profile["anisotropic_filtering_level"]) as Viewport.AnisotropicFiltering
        win.positional_shadow_atlas_size = int(profile["positional_shadow_atlas_size"])
        RenderingServer.directional_shadow_atlas_set_size(int(profile["directional_shadow_size"]), false)
        RenderingServer.directional_soft_shadow_filter_set_quality(int(profile["shadow_filter_quality"]))
        RenderingServer.positional_soft_shadow_filter_set_quality(int(profile["shadow_filter_quality"]))
    
    func _apply_environment(env: Environment) -> void:
        if env == null:
            return
        # Brightness is the user's final world-display control. Quality toggles
        # capabilities without rewriting the authored look (colours, densities,
        # exposure, radii and intensities).
        env.adjustment_enabled = true
        env.adjustment_brightness = Settings.brightness
        env.ssao_enabled = bool(profile["ssao"])
        RenderingServer.environment_set_ssao_quality(int(profile["ssao_quality"]), true, 0.5, 2, 50.0, 300.0)
        env.glow_enabled = bool(profile["glow"])
        RenderingServer.environment_glow_set_use_bicubic_upscale(Settings.quality == QualityProfiles.HIGH)
        env.volumetric_fog_enabled = bool(profile["volumetric_fog"])
        RenderingServer.environment_set_volumetric_fog_volume_size(int(profile["volumetric_fog_size"]), 64)
    
    func _apply_reflection_probe(probe: ReflectionProbe) -> void:
        if probe == null:
            return
        probe.visible = bool(profile["reflection_probe"])
        probe.enable_shadows = bool(profile["reflection_probe_shadows"])
    
    func _apply_post_fx(node: Node) -> void:
        if node.has_method("apply_quality_profile"):
            node.call("apply_quality_profile", profile)
    
    func _apply_light(light: Light3D) -> void:
        if light == null:
            return
        # Keep authored base values so repeated preset changes never compound.
        if not light.has_meta("_graphics_base_light_size"):
            light.set_meta("_graphics_base_light_size", light.light_size)
            light.set_meta("_graphics_base_shadow_blur", light.shadow_blur)
            light.set_meta("_graphics_base_shadow_enabled", light.shadow_enabled)
        var softness := float(profile["shadow_softness"])
        light.light_size = float(light.get_meta("_graphics_base_light_size")) * softness
        light.shadow_blur = float(light.get_meta("_graphics_base_shadow_blur")) * softness
        light.shadow_enabled = bool(profile["shadows"]) and bool(light.get_meta("_graphics_base_shadow_enabled", light.shadow_enabled))
        if light is OmniLight3D:
            (light as OmniLight3D).omni_shadow_mode = int(profile["omni_shadow_mode"]) as OmniLight3D.ShadowMode
        if light.has_method("apply_quality_profile"):
            light.call("apply_quality_profile", profile)
    extends RefCounted
    ## Central quality-preset data. Profiles own capability switches and
    ## resolution-dependent values only; light colours/energies, material tints,
    ## fog density and exposure stay authored in scenes and material resources.
    
    const LOW := "low"
    const MEDIUM := "medium"
    const HIGH := "high"
    
    const PROFILES := {
        LOW: {
            "label": "Baja",
            "rain_streaks": 3000,
            # Screen-space AA: 0 off, 1 FXAA, 2 SMAA. MSAA: 0 off, 1 2x.
            "msaa_3d": 0,
            "screen_space_aa": 0,
            # Viewport anisotropy: 1 = 2x, 2 = 4x, 3 = 8x.
            "anisotropic_filtering_level": 0,
            "positional_shadow_atlas_size": 1024,
            "directional_shadow_size": 1024,
            "shadow_softness": 0.5,
            "shadow_filter_quality": 0,
            "omni_shadow_mode": 0,
            "shadows": false,
            "ssao": false,
            "ssao_quality": 0,
            "glow": false,
            "reflection_probe": false,
            "reflection_probe_shadows": false,
            "volumetric_fog": false,
            "volumetric_fog_size": 32,
            "grain_strength": 0.0,
            "vignette_strength": 0.1,
        },
        MEDIUM: {
            "label": "Media",
            "rain_streaks": 5200,
            "msaa_3d": 0,
            "screen_space_aa": 2,
            "shadows": true,
            "anisotropic_filtering_level": 2,
            "positional_shadow_atlas_size": 2048,
            "directional_shadow_size": 2048,
            "shadow_softness": 1.0,
            "shadow_filter_quality": 1,
            "omni_shadow_mode": 0,
            "ssao": true,
            "ssao_quality": 1,
            "glow": true,
            "reflection_probe": true,
            "reflection_probe_shadows": false,
            "volumetric_fog": false,
            "volumetric_fog_size": 48,
            "grain_strength": 0.009,
            "vignette_strength": 0.14,
        },
        HIGH: {
            "label": "Alta",
            "rain_streaks": 7600,
            "msaa_3d": 1,
            "screen_space_aa": 0,
            "shadows": true,
            "anisotropic_filtering_level": 3,
            "positional_shadow_atlas_size": 4096,
            "directional_shadow_size": 4096,
            "shadow_softness": 1.35,
            "shadow_filter_quality": 2,
            "omni_shadow_mode": 1,
            "ssao": true,
            "ssao_quality": 2,
            "glow": true,
            "reflection_probe": true,
            "reflection_probe_shadows": true,
            "volumetric_fog": true,
            "volumetric_fog_size": 64,
            "grain_strength": 0.006,
            "vignette_strength": 0.12,
        },
    }
    
    static func get_profile(id: String) -> Dictionary:
        var key := id if PROFILES.has(id) else MEDIUM
        return (PROFILES[key] as Dictionary).duplicate()
    extends RefCounted
    ## Shared fixed camera poses used by visual captures and the performance runner.
    
    const POSES := {
        "lamp_desk": {"position": Vector3(0.8, 0.1, -0.2), "target": Vector3(-3.5, 0.9, -1.0), "flashlight": false},
        "window": {"position": Vector3(0.8, 0.1, 0.8), "target": Vector3(4.1, 1.55, 0.0), "flashlight": false},
        "corridor": {"position": Vector3(2.15, 0.1, .4), "target": Vector3(2.15, 1.2, -5.6), "flashlight": false},
        "moon": {"position": Vector3(-2.0, 0.1, 1.4), "target": Vector3(3.4, 0.3, -0.4), "flashlight": false},
        "lamp": {"position": Vector3(1.1, 0.1, -1.6), "target": Vector3(0.0, 2.65, 0.0), "flashlight": false},
        "flashlight": {"position": Vector3(0.8, 0.1, 1.8), "target": Vector3(-2.5, 1.0, -2.5), "flashlight": true},
        "chapter_hall": {"position": Vector3(2.15, 0.1, -3.1), "target": Vector3(2.15, 1.2, -7.8), "flashlight": false},
        "chapter_kitchen": {"position": Vector3(.7, 0.1, -6.9), "target": Vector3(-.9, 1.1, -4.2), "flashlight": false},
        "chapter_study": {"position": Vector3(1.5, 0.1, -8.3), "target": Vector3(0, 1.0, -10.7), "flashlight": false},
        "chapter_service": {"position": Vector3(3.7, 0.1, -6.5), "target": Vector3(6.4, -.3, -6.5), "flashlight": false},
    }
    
    const ARRIVAL_POSES := {
        "yard": {"position": Vector3(2.15, .1, 14.5), "target": Vector3(1, 1.95, 2.5), "flashlight": false},
        "house": {"position": Vector3(.35, .1, 5.85), "target": Vector3(1.7, 1.5, 2.5), "flashlight": false},
        "path": {"position": Vector3(-4.9, .1, 9), "target": Vector3(0, 1.85, 3.6), "flashlight": true},
        "forest": {"position": Vector3(2.15, .1, 3.3), "target": Vector3(1, 1.1, 14), "flashlight": false},
    }
    extends RefCounted
    ## Release the last scene before quitting. Stopped voices (including
    ## ones replaced earlier in the frame) are released on the mixer thread.
    ## With --fixed-fps, SceneTree timers can expire before a single real mix.
    static func drain(tree: SceneTree, last_scene: Node = null) -> bool:
        if last_scene != null:
            last_scene.queue_free()
            await tree.process_frame
        var start := Time.get_ticks_usec()
        while Time.get_ticks_usec() - start < 1_000_000:
            var elapsed := (Time.get_ticks_usec() - start) / 1_000_000.0
            if AudioServer.get_time_since_last_mix() < elapsed:
                # Let the main thread collect the mixer's retired playbacks.
                await tree.process_frame
                return true
            OS.delay_msec(1)
            await tree.process_frame
        push_error("Audio mixer did not advance after scene teardown")
        return false
    13:| Sintonía | La transmisión requiere haber leído el cuaderno. | Conservar el requisito durante esta entrega. Preparar una reacción que funcione sin haber leído nada para la sintonía libre de la mejora 2. |
    name: Deploy landing page to GitHub Pages
    
    on:
      push:
        branches:
          - main
        paths:
          - "site/**"
          - ".github/workflows/pages.yml"
          - "tests/landing_page_check.mjs"
      workflow_dispatch:
        inputs:
          ref:
            description: "Branch, tag, or commit SHA to build (defaults to selected workflow branch)"
            required: false
            type: string
            default: ""
          validate_only:
            description: "Validate site/ and tests only without deploying to GitHub Pages"
            required: false
            type: boolean
            default: false
    
    permissions:
      contents: read
      pages: write
      id-token: write
    
    concurrency:
      group: pages
      cancel-in-progress: false
    
    jobs:
      build:
        runs-on: ubuntu-latest
        steps:
          - name: Checkout
            uses: actions/checkout@v4
            with:
              ref: ${{ inputs.ref || '' }}
    
          - name: Set up Node.js
            uses: actions/setup-node@v4
            with:
              node-version: 22
    
          - name: Validate landing page
            run: node --test tests/landing_page_check.mjs
    
          - name: Configure Pages
            if: ${{ github.event_name != 'workflow_dispatch' || !inputs.validate_only }}
            uses: actions/configure-pages@v5
    
          - name: Upload Pages artifact
            if: ${{ github.event_name != 'workflow_dispatch' || !inputs.validate_only }}
            uses: actions/upload-pages-artifact@v3
            with:
              path: site
    
      deploy:
        needs: build
        if: ${{ github.event_name != 'workflow_dispatch' || !inputs.validate_only }}
        runs-on: ubuntu-latest
        environment:
          name: github-pages
          url: ${{ steps.deployment.outputs.page_url }}
        steps:
          - name: Deploy to GitHub Pages
            id: deployment
            uses: actions/deploy-pages@v4
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-review.EoDVVGEU
        cat > "$work/probe.gd" <<'GD'
        extends "res://tools/benchmark_perf.gd"
        
        func _initialize() -> void:
        	_parse_args()
        	print("Parsed benchmark settings for ",OS.get_cmdline_user_args(),": ", _set)
        	_probe.call_deferred()
        
        func _probe() -> void:
        	root.get_node("Settings").set_quality("medium")
        	_set["positional_shadow_atlas_size"]="1024"
        	_apply_profile_overrides()
        	print("Manual override: profile = ",root.get_node("Graphics").profile.positional_shadow_atlas_size," viewport = ",root.positional_shadow_atlas_size)
        	var scene = load(ARRIVAL_SCENE).instantiate()
        	root.add_child(scene)
        	var chapter = scene.get_node("ChapterOne")
        	var player = scene.get_node("Player")
        	var hud = player.get_node("UI")
        	var hints = []
        	for i in 600:
        		await physics_frame
        		if not hints.has(hud.active_message_text):
        			hints.append(hud.active_message_text)
        	print("First 10 seconds waiting in yard: ", hints)
        	player.position = Vector3(2.15,0,1.5)
        	await create_timer(1.2).timeout
        	print("First entry: ",hud.active_message_text)
        	chapter.get_node("Spare fuse").interact(null)
        	chapter.get_node("Fuse box").interact(null)
        	await create_timer(4).timeout
        	player.position = Vector3(.65,0,-9.25)
        	await physics_frame
        	chapter.hidden_radio.interact(player)
        	print("Radio before notebook: ",hud.active_message_text)
        	chapter.get_node("Research notebook").interact(null)
        	chapter.hidden_radio.interact(player)
        	for i in 12:
        		var ev = InputEventKey.new()
        		ev.keycode = KEY_D
        		ev.physical_keycode = KEY_D
        		ev.pressed = true
        		root.push_input(ev)
        		ev.pressed = false
        		root.push_input(ev)
        		await physics_frame
        		if i in [0,8,10,11]:
        			print("Step ", i+1, " ",chapter.radio_readout.text, " static playing: ", chapter.hidden_radio.static_player.playing," transmission found: ",chapter.flags.correct_frequency_found)
        	await AudioTeardown.drain(self, scene)
        	quit()
        GD
        XDG_DATA_HOME="$work/probe" timeout 15 godot --headless --path . --fixed-fps 60 -s "$work/probe.gd" -- --set=positional_shadow_atlas_size=1024
        git status --short
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    Parsed benchmark settings for ["--set=positional_shadow_atlas_size=1024"]: {  }
    Manual override: profile = 1024 viewport = 2048
    First 10 seconds waiting in yard: ["", "Nunca pensé que fuera a volver a esta casa."]
    First entry: WASD: moverte · mouse: mirar · F: linterna · E: interactuar.
    Radio before notebook: Hay marcas a lápiz en el dial. ¿Dónde anotaron las frecuencias?
    Step 1 87.6 MHz   •   ESTÁTICA static playing: true transmission found: false
    Step 9 88.4 MHz   •   INTERFERENCIA static playing: true transmission found: false
    Step 11 88.6 MHz   •   INTERFERENCIA static playing: true transmission found: false
    Step 12 88.7 MHz   •   SEÑAL static playing: true transmission found: true
     M README.md
    ✓ • 728ms

## Activity

    $ work=/tmp/tlf-review.EoDVVGEU
        sed -e 's/range(12)/range(12)/' -e 's/for i in 600:/for i in 60:/' -e 's/First 10 seconds/First second/' -e '/for i in 12:/a\		await create_timer(0.11).timeout' "$work/probe.gd" > "$work/realtime.gd"
        XDG_DATA_HOME="$work/probe" timeout 15 godot --headless --path . -s "$work/realtime.gd" -- --set=positional_shadow_atlas_size=1024
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    Parsed benchmark settings for ["--set=positional_shadow_atlas_size=1024"]: {  }
    Manual override: profile = 1024 viewport = 2048
    First second waiting in yard: ["", "Nunca pensé que fuera a volver a esta casa."]
    First entry: Nunca pensé que fuera a volver a esta casa.
    Radio before notebook: Hay marcas a lápiz en el dial. ¿Dónde anotaron las frecuencias?
    Step 1 87.6 MHz   •   ESTÁTICA static playing: false transmission found: false
    Step 9 88.4 MHz   •   INTERFERENCIA static playing: false transmission found: false
    Step 11 88.6 MHz   •   INTERFERENCIA static playing: false transmission found: false
    Step 12 88.7 MHz   •   SEÑAL static playing: true transmission found: true
    ✓ • 7.89s

## Assistant

I'd focus the next iteration of **The Last Frequency** on making the house feel alive and the radio genuinely unsettling.

The foundations are already solid. All eight documented Godot tests passed during my review.

## 1. Gameplay and horror

| Improvement | What I'd implement | Impact | Effort |
|---|---|---|---|
| **Interactive radio** | Continuous static, distorted voices, interference and signal strength that respond to tuning | Very high | Medium |
| **Predictive transmissions** | Hear three knocks and breaking glass through the radio, then experience them in the house | Very high | Medium |
| **Dynamic environment** | Clocks changing time, displaced furniture, photographs changing after revisiting rooms | High | Medium |
| **Object inspection** | Rotate, zoom and examine objects, revealing handwritten clues on their backs | High | Medium |
| **Electrical puzzle** | Three circuits with power capacity for only two, forcing players to choose which rooms receive electricity | High | Medium |
| **Playable basement** | Transmission equipment, a tape recorder, the father's recording and a cinematic ending | Very high | Large |
| **Environmental storytelling** | Family belongings, calendars, abandoned meals, handwritten notes and evidence of interrupted routines | High | Medium |

### The radio deserves special attention

I tested the current tuning system. Reading the notebook gives you the answer, and pressing D twelve times reaches 88.7 MHz. The interference indicator changes, but the static remains silent until the transmission starts.

I'd turn that into an investigation mechanic.

| Frequency | Reception |
|---|---|
| 87.5 MHz | Heavy static |
| 87.9 MHz | Distant, unintelligible conversation |
| 88.2 MHz | Three knocks |
| 88.5 MHz | A woman whispering Brian's name |
| 88.7 MHz | Clear transmission |
| 89.1 MHz | A fragment of his father's recording |
| 89.8 MHz | Brian's own voice saying something he hasn't said yet |

Players could discover the correct frequency independently or through the notebook.

## 2. Graphics and atmosphere

- **Wet exterior surfaces** with puddles and subtle reflections.
- **Volumetric flashlight dust** visible in dark interiors.
- **Animated vegetation** reacting to wind and storm intensity.
- **Material variation** with peeling paint, moisture stains, scratches and chipped furniture.
- **More detailed lighting transitions** when electricity returns.
- **Lightning silhouettes** that occasionally reveal something outside the window.
- **Physical radio controls** with rotating knobs, illuminated markings and an animated needle.

## 3. Audio and immersion

The recently added storm and footsteps provide a good foundation.

- Room-dependent reverberation.
- Muffled sounds through walls and closed doors.
- Electrical buzzing after restoring power.
- Floorboards creaking somewhere Brian has just left.
- Breathing that changes during disturbing encounters.
- Moments of complete environmental silence before important events.
- Separate dialogue, ambience and effects volume controls.

## 4. Controls and accessibility

- Mouse sensitivity and adjustable FOV.
- Configurable key bindings.
- Gamepad support.
- Subtitle size and background opacity.
- Independent camera shake and lightning intensity settings.
- Checkpoint saving and a **Continuar partida** option.
- Earlier movement instructions in the yard. Currently, the tutorial appears after entering the house.

## 5. Android support

Since the project now exports APKs, I'd prioritize actual mobile playability.

- Virtual movement joystick.
- Touch-drag camera controls.
- Contextual interaction button.
- Flashlight and sprint buttons.
- Touch-controlled radio dial.
- Mobile-specific graphics presets.

The current gameplay controls still depend on a keyboard and mouse.

## 6. Technical improvements

I also found several concrete issues worth addressing.

| Finding | Recommendation |
|---|---|
| [chapter_one.gd](scripts/world/chapter_one.gd) has reached 1,000 lines | Separate environment construction, progression, puzzles and cinematics |
| [Benchmark overrides](tools/benchmark_perf.gd#L40) silently fail | Fix argument parsing and apply overridden settings to the viewport. I reproduced both issues |
| Graphics tests overwrite saved preferences | Isolate test settings from player settings |
| GitHub Actions only validates the landing page | Add automated Godot regression tests |
| [Android package identifier](tools/export_presets.cfg.example#L49) ends in `thelastfrequenct` | Correct the apparent typo before publishing |

## My recommended roadmap

| Phase | Focus |
|---|---|
| **0.2** | Interactive radio, interference, optional transmissions and predictive sounds |
| **0.3** | Paranormal events, environmental changes and object inspection |
| **0.4** | Electrical puzzle, research documents and expanded exploration |
| **0.5** | Playable basement and completed Episode 1 ending |
| **0.6** | Accessibility, mobile controls, optimization and release preparation |

**I'd start with the interactive radio and predictive transmissions.** They're closely aligned with your [story bible](STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md) and [existing episode roadmap](docs/CHAPTER1_PROGRESS.md), and could give the game a distinctive identity without introducing an enemy or combat system.

The strongest horror moment could be hearing something through the radio, realizing it's about to happen, and having enough time to dread it.

No project files were changed during this review.

## User

prepare a detailed plan for implementing all your listed improvements

## Assistant

I’ll turn the recommendations into a plan in `docs/`, with dependencies, implementation steps, and acceptance tests. I’ll check it against the existing episode and performance plans so the documents agree on what’s built and what’s proposed.

## Activity

    • Started `/root/plan_review_tech`

## Activity

    • Started `/root/plan_review_story`

## Activity

    $ git status --short --branch; ls -la docs; cat docs/CHAPTER1_NARRATIVE_PLAN.md; cat PERFORMANCE_OPTIMIZATION_PLAN.md | head -185; sed -n '395,545p' STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md; cat scripts/interactables/radio_transmission.gd; cat scripts/scene_transition.gd
    ## main...origin/main [ahead 1]
     M README.md
    total 28
    drwxrwxr-x  2 lucho lucho 4096 Dec 17 09:38 .
    drwxrwxr-x 21 lucho lucho 4096 Dec 18 23:49 ..
    -rw-rw-r--  1 lucho lucho 3552 Dec 18 19:04 CHAPTER1_IMPLEMENTATION.md
    -rw-rw-r--  1 lucho lucho 7154 Dec 17 18:24 CHAPTER1_NARRATIVE_PLAN.md
    -rw-rw-r--  1 lucho lucho 6275 Dec 18 19:33 CHAPTER1_PROGRESS.md
    # Mejora 1 — Progresión narrativa de La casa todavía escucha
    
    **Estado** · En validación. Las propuestas iniciales de continuidad se conservan en la sección 1. El [guion de voces](../VOICES.md) reúne las frases vigentes. Consultá la [implementación actual](CHAPTER1_IMPLEMENTATION.md) para ver qué se integró. La [biblia narrativa](../STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md) sigue siendo la referencia de continuidad.
    
    **Objetivo de la primera partida** · Que el jugador pueda contar por qué volvió Brian, qué investigaban sus padres y qué oyó para pensar que la señal lo conoce. Debería poder sostener esa interpretación incluso si pasó de largo todas las pistas opcionales.
    
    ## 1. Resolver la continuidad antes de grabar
    
    | Punto | Situación inicial | Decisión propuesta |
    |---|---|---|
    | Llegada | La mujer pide que Brian vuelva. Se puede saltar la cinemática. | Interrumpir una advertencia y recuperar el motivo del viaje con un pensamiento si se omitió la escena. |
    | Cuaderno | La biblia limita la pista a 88,7 MHz. Brian menciona un dibujo que el jugador no vio. | Eliminar esa referencia de todos los pensamientos. Usar la voz para guiar hacia la foto. Reservar el dibujo físico para la mejora 3. |
    | Sintonía | La transmisión requiere haber leído el cuaderno. | Conservar el requisito durante esta entrega. Preparar una reacción que funcione sin haber leído nada para la sintonía libre de la mejora 2. |
    | Escaleras | La biblia incluye «Ya no podemos apagarla». El cierre en pantalla pasa directamente a la voz. | Incorporar la nota al acceso y conservar la secuencia actual con sus controles de salida. Escribir ahora la continuación para el sótano y activarla en la mejora 5. |
    
    Antes de implementar, registrar en la sección del capítulo de la biblia los cambios de guion acordados. Mantener abiertas la identidad de la mujer, la suerte de los padres y la procedencia de la primera advertencia.
    
    ## 2. Escribir el recorrido y distribuir las pistas
    
    | Momento | Qué hace el jugador | Qué aprende por el recorrido principal | Detalle opcional |
    |---|---|---|---|
    | Llegada | Escucha el mensaje y entra. | Una desconocida sabe su nombre y le pidió buscar algo en la casa de sus padres. | En la entrada siguen colgadas las dos llaves de uso diario. |
    | Casa a oscuras | Busca el repuesto y restablece la corriente en la cocina. | Nadie lo recibe. Alguien le dice «No deberías haber vuelto» desde el fondo. | Dos platos servidos y una silla apartada sugieren una interrupción. |
    | Estudio | Examina el cuaderno y prueba 88,7 MHz. | Brian reconoce la letra de ambos padres junto a varias mediciones de la misma señal. | Dos anotaciones con distintas fechas registran la misma hora. |
    | Pasillo | Relaciona la segunda transmisión con la foto, desplaza el marco y pulsa el botón. | La voz sabe dónde está la foto familiar. Sus padres ocultaron un acceso en la casa. | Si ya miró la foto, Brian recuerda dónde está. |
    | Escalera | Lee la nota al abrirse el panel y se acerca a los escalones. | Alguien intentó apagar algo sin éxito. Desde abajo lo llaman por su nombre. | Dejar un silencio antes de que se repita la advertencia del estudio. |
    
    Las llaves, los platos y las anotaciones adicionales se pueden examinar en cualquier orden. Ninguno debe habilitar el siguiente paso. Si el jugador llega temprano al estudio, permitir reconocer la letra y consultar otra vez la frecuencia al volver la luz.
    
    ### Líneas centrales integradas
    
    El [mensaje del celular](../VOICES.md#mensaje-del-celular) se interrumpe antes de completar la advertencia. Si se omite la cinemática, Brian recuerda el pedido al entrar en la casa (`recap.wav`). Al leer el cuaderno reconoce la letra de ambos padres (`parents.wav`).
    
    La [segunda transmisión](../VOICES.md#voz-de-la-radio) menciona la foto de los tres y pide mirar detrás del marco. Comparar los dibujos de las dos fotos es opcional.
    
    **Continuación reservada para el sótano**
    Reutilizar el audio de llegada hasta el corte. Esta vez la frase termina con «…no me contestes». No identificar a quien habla ni explicar el mecanismo de la señal.
    
    ## 3. Dar ayudas según el progreso
    
    Cada objetivo admite dos ayudas. La primera se activa tras 45 segundos de exploración sin avances y la segunda tras otros 45 segundos activos. Las claves corresponden a los [pensamientos de Brian](../VOICES.md#pensamientos-de-brian).
    
    | Objetivo | Primera ayuda | Segunda ayuda |
    |---|---|---|
    | Encontrar el repuesto | `spare` | `spare_room` |
    | Instalar el fusible | `power_hint` | `kitchen` |
    | Encontrar el estudio | `sound` | `study` |
    | Investigar la señal | `notes` | `notebook` |
    | Sintonizar | `number` | `frequency_hint` |
    | Encontrar la foto familiar | `photo` o `seen` si ya la examinó | `frame` |
    | Pulsar el botón | `switch` | `button_hint` |
    | Bajar la escalera | `stairs` | `descend` |
    
    Cambiar de objetivo descarta las ayudas pendientes. La pausa, la inspección de fotos, el primer plano de la radio, los mensajes y las voces suspenden la cuenta.
    
    ## 4. Orden de implementación
    
    1. **Guion y continuidad.** Cerrar líneas y condiciones de reproducción. Registrar las decisiones en la biblia y preparar una tabla de voces en [VOICES.md](../VOICES.md).
    2. **Llegada.** En `scripts/menu/intro_cinematic.gd` y `scripts/world/arrival.gd`, distinguir reproducción completa de salto y evitar que se superpongan el mensaje y el pensamiento.
    3. **Recorrido.** En `scripts/world/chapter_one.gd`, reutilizar las interacciones y estados existentes para las pistas ambientales, la lectura del cuaderno y la nota. Actualizar `resources/transmissions/chapter_one_call.tres` junto con su audio.
    4. **Ayudas.** Centralizar la selección de pensamientos por objetivo. Revisar los mensajes al interactuar antes de tiempo para que no adelanten las soluciones.
    5. **Voces y pruebas.** Probar primero con texto, verificar referencias visuales, generar las voces definitivas y cotejar cada WAV con sus subtítulos. Probar de nuevo con sonido y en silencio.
    
    ## 5. Validación y cierre
    
    - [x] Completar el recorrido directo sin pistas opcionales en la prueba automática del capítulo.
    - [x] Introducción salteada. Se recupera el motivo del viaje una sola vez.
    - [ ] Foto y estudio visitados antes de restaurar la luz. Ninguna frase presupone información que Brian todavía no recibió.
    - [ ] Espera, pausa y avance justo antes de cada ayuda. No se repiten pistas, no se pisan voces y no se escucha una solución obsoleta.
    - [ ] Partida sin audio. Los subtítulos conservan las pistas necesarias para terminar.
    - [x] Repetir las pruebas de pausa, revelación de la radio y salida al menú principal.
    - [ ] Observar una primera partida sin intervenir. Al terminar, preguntar «¿Por qué volvió Brian?», «¿Qué hacían sus padres?» y «¿Qué escuchaste que te hizo pensar eso?». Anotar respuestas y bloqueos sin sugerir interpretaciones.
    
    Registrar resultados en el [checklist del episodio](CHAPTER1_PROGRESS.md). Cerrar la mejora cuando el recorrido sea comprensible sin guía, las respuestas se apoyen en pistas del juego y la identidad de la mujer siga abierta.
    # Performance & FPS Optimization Plan — *The Last Frequency*
    
    ## Goal Description
    
    Deliver higher FPS, tighter frame-time pacing (99th percentile stability), lower VRAM/memory bandwidth, and elimination of scene-load hitches across `arrival.tscn` and `main.tscn` (`ChapterOne`), tuned for integrated and mid-range GPUs (such as AMD Ryzen 7 7730U / Radeon Barcelo iGPU) while preserving the horror look, AgX tone mapping, and flashlight cookie shaping.
    
    ### Locked-In Design Decisions (From User Alignment)
    
    1. **Rendering Architecture (Option A)**:
       - Keep **Forward+** (`renderer/rendering_method.mobile="forward_plus"`, desktop Forward+).
       - **Low (`Baja`)**: No shadows, no SSAO, no glow, no volumetric fog, no reflection probe, `1024` shadow atlas, `0` MSAA / `0` screen-space AA, `0` anisotropy, zero-copy vignette-only PostFX.
       - **Medium (`Media`, Default)**: Tuned half-res **SSAO**, **Glow**, **SMAA**, **ReflectionProbe** (`enable_shadows = false` on probe rebakes), **Volumetric Fog disabled on Medium** (moved to `High` only), **`2048` shadow atlas**, **dual-paraboloid omni shadows** on `CeilingLamp/Light` (2 faces instead of 6).
       - **High (`Alta`)**: Full **Volumetric Fog** (tuned froxel volume), **SSAO**, **Glow**, **ReflectionProbe**, **2x MSAA**, **`4096` shadow atlas** (down from `8192`), cubic omni shadows.
       - **Upscaling**: Automatically switch `viewport.scaling_3d_mode` to **FSR 1.0 (`SCALING_3D_MODE_FSR`)** whenever `Settings.render_scale < 1.0` (`75%` / `50%`), keeping `SCALING_3D_MODE_BILINEAR` at native `100%`.
    2. **VSync Setting**:
       - Add persisted `vsync` setting (`CheckButton` *"Sincronización vertical"* in both Main Menu and Pause Menu settings, defaulting to `true` / `DisplayServer.VSYNC_ENABLED`; disabling sets `DisplayServer.VSYNC_DISABLED` for unlocked frame rates).
    3. **Toggleable FPS Counter**:
       - Add persisted `show_fps` setting (`false` by default), toggleable via `F3` (`toggle_fps` input action) and via *"Mostrar FPS"* `CheckButton` in the configuration screens. Renders a lightweight corner readout (`FPS` + frame time `ms`) in `PlayerHud` updated at 4 Hz only when enabled (zero overhead when off).
    4. **Missing Imports & Test Alignment**:
       - Generate missing `.import` files for `assets/audio/*.wav` and `assets/audio/thoughts/*.wav` via headless Godot import.
       - Update `tests/graphics_check.gd` to match the finalized Option A profiles, FSR upscaling, VRAM texture compression, occlusion culling, and zero-copy vignette PostFX.
    
    ```mermaid
    flowchart LR
        subgraph Before["Current Pipeline Bottlenecks"]
            B1["~134x SurfaceTool.generate_tangents() on load"] --> B2["~330+ Draw Calls (main) / ~203 (arrival)"]
            B2 --> B3["8 Shadow Views x Tiny Props + 4096/8192 Atlas"]
            B3 --> B4["12 Visible Lights (Energy=0) + Overlapping 7m Radii"]
            B4 --> B5["Volumetric Fog + SSAO + Fullscreen hint_screen_texture Copy"]
        end
    
        subgraph After["Optimized Pipeline (Option A)"]
            A1["Cached Indexed 24-Vert Boxes + Cached Static Audio"] --> A2["Batched Multi-Surface Meshes + MultiMesh Pines/Fences"]
            A2 --> A3["Box Occlusion Culling + No Shadows on <5cm Detail"]
            A3 --> A4["visible=false When Off + Tighter Radii + 1024/2048/4096 Atlas"]
            A4 --> A5["Dual-Paraboloid Lamp Shadows + High-Only VolFog + FSR 1.0"]
            A5 --> A6["Zero-Copy Vignette (Low) + VRAM Textures + VSync/F3 HUD"]
        end
    ```
    
    ---
    
    ## User Review Required
    
    > [!NOTE]
    > **Pre-Existing Test Drift in Legacy Gameplay Suites**
    > - `tests/graphics_check.gd` and `tests/ux_regressions_check.gd` will be brought to full passing status (with `graphics_check.gd` updated for Option A, FSR 1.0, VRAM compression, and VSync/FPS settings).
    > - `tests/phase1_check.gd` and `tests/chapter_one_check.gd` have pre-existing mismatches from earlier narrative/menu commits (`GAME_SCENE == MAIN_SCENE`, old bedroom `Radio` text/node, `original_message_heard` flag) outside this performance scope and will be left untouched unless you ask to update them too.
    
    > [!IMPORTANT]
    > **First-Launch / Import Action**
    > Executing the plan will run `godot --headless --editor --quit` (or `--import`) once to generate `.import` metadata for the recently committed `.wav` files in `assets/audio/` and re-import `assets/textures/*.png` / `assets/*.jpeg` with VRAM compression (`compress/mode=2`).
    
    ---
    
    ## Proposed Changes
    
    Ordered logically by dependency: **Telemetry**, **Mesh Batching & Instancing**, **Lighting/Shadows/Occlusion**, **Quality Profiles & Upscaling**, **PostFX & Materials/Textures**, **Settings/VSync/FPS HUD & CPU Polish**, and **Imports/Tests**.
    
    ---
    
    ### 1. Performance Telemetry & Benchmark Harness
    
    #### [NEW] benchmark_perf.gd
    Path: `tools/benchmark_perf.gd`
    - Windowed `SceneTree` benchmark runner (`godot --path . --resolution 1280x720 -s res://tools/benchmark_perf.gd`) that forces `DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)` during measurement and enables `RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)`.
    - Benchmarks `scenes/main/arrival.tscn` and `scenes/main/main.tscn` (both dark start and powered state via `ChapterOne._set_scene_lighting(true)`) across `low`, `medium`, and `high` over all camera poses in `tools/capture_graphics.gd` (10 warmup frames + 60 sampled frames per pose).
    - Reports per-pose and aggregate:
      - Mean FPS, mean frame time (`ms`), p95/p99 frame time (`ms`)
      - GPU render time (`ms`) and CPU render time (`ms`)
      - `Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME`, `RENDER_TOTAL_OBJECTS_IN_FRAME`, `RENDER_TOTAL_PRIMITIVES_IN_FRAME`, `RENDER_VIDEO_MEM_USED`
    - Writes structured JSON summary to `user://perf_report.json` (configurable via `--out=...`) so before/after numbers are directly comparable.
    
    ---
    
    ### 2. Geometry Batching, Mesh Caching & Draw-Call Reduction
    
    #### [NEW] mesh_batcher.gd
    Path: `scripts/world/mesh_batcher.gd`
    - Static helper (`class_name StaticMeshBatcher extends RefCounted`) that merges static `MeshInstance3D` nodes under a root into 1–2 multi-surface `ArrayMesh` nodes (`BatchedShadowCasters` with `SHADOW_CASTING_SETTING_ON`, and `BatchedNoShadow` with `SHADOW_CASTING_SETTING_OFF`).
    - Groups surfaces by resolved `Material` (`material_override` or `mesh.surface_get_material(s)`), transforms vertices, normals, and tangents into the target parent's local coordinate space (preserving exact `UV`, `NORMAL`, `TANGENT`, and winding order even under non-uniform or mirrored bases), and frees the merged source visual `MeshInstance3D`s while leaving all `CollisionShape3D`s and `StaticBody3D`s untouched.
    
    ```gdscript
    class_name StaticMeshBatcher
    extends RefCounted
    
    static func batch_meshes(parent: Node3D, meshes: Array[MeshInstance3D],
            batch_name: String = "BatchedGeometry") -> Array[MeshInstance3D]:
        # Buckets: cast_shadow (bool) -> { Material: SurfaceTool }
        # Transforms each mesh surface into `parent` local space, builds one
        # multi-surface ArrayMesh per shadow bucket, attaches to `parent`,
        # and queue_free()s original MeshInstance3D nodes.
    ```
    
    #### [MODIFY] uv_mesh_factory.gd
    Path: `scripts/world/uv_mesh_factory.gd`
    - Replace `SurfaceTool.generate_tangents()` with direct indexed `ArrayMesh` assembly (`24` vertices + `36` indices per box instead of `36` unindexed vertices) using exact analytical tangents `(u_axis.x, u_axis.y, u_axis.z, 1.0)`.
    - Cache generated meshes in `static var _box_cache: Dictionary = {}` keyed by quantized `Vector3` (`snappedf(..., 0.0005)`), eliminating ~134 synchronous `SurfaceTool` + tangent calculations on scene load.
    
    #### [MODIFY] uv_box_auto.gd & Prop Scenes (`door.tscn`, `window.tscn`, `desk.tscn`, `chair.tscn`, `radio.tscn`)
    - `scripts/world/uv_box_auto.gd`:
      - Add `@export var batch_static_children: bool = true` (default `true`; set to `false` on `Radio/UVCorrection` or skip dynamic children via group/meta `"no_batch"`).
      - After swapping `BoxMesh`es via `UVMeshFactory.make_box()`, merge remaining static `MeshInstance3D` children per `(Material, cast_shadow)` using `StaticMeshBatcher` (`Desk`: 10 → 2 surfaces; `Chair`: 8 → 2 surfaces; `Window`: 12 → 2 draw calls keeping `Glass` separate; `Door`: **77 → 2 draw calls**; `Radio`: **22 → 3 draw calls** keeping `PowerIndicator` and `TuningWindow` dynamic).
    - Scene shadow flags (`cast_shadow = 0` on sub-5cm details):
      - `scenes/environment/door.tscn`: disable shadows on the 24 `HingeScrew*`, 3 `Hinge*Leaf`, 2 `LatchPlate*`, 2 `LockPlate*Detail`, and 32 molding trims (`FrontPanelMolding/*`, `BackPanelMolding/*`).
      - `scenes/interactables/radio.tscn`: disable shadows on `ScaleTick0..5`, `ScaleNeedle`, `PowerIndicator`, `SpeakerTrim*`, `TuningRose`, `VolumeRose`.
    
    #### [MODIFY] room.gd
    Path: `scripts/world/room.gd`
    - Disable `cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF` on all 23 trim meshes in `_add_visual_box()` (skirtings, door casing, chair rails, cornices).
    - Batch all trim boxes except `SkirtingSouth` (keeping `SkirtingSouth` as a `MeshInstance3D` child and keeping `Room/Floor` untouched so `tests/graphics_check.gd` lines 277–299 continue to inspect `Room/SkirtingSouth` and `Room/Floor` directly), and batch static room walls/ceilings (or keep `StaticBody3D` collision nodes intact while batching their visual meshes into `BatchedRoomShell`).
    - Cuts `Room` from 38 draw calls (all shadow-casting) to ~4 draw calls and removes 23 unnecessary shadow casters.
    
    #### [MODIFY] chapter_one.gd
    Path: `scripts/world/chapter_one.gd`
    - Replace `StandardMaterial3D.new()` inside `_box()` with `_mat(color, 0.95)` (eliminates 22 duplicate materials).
    - Add mesh caches (`_cylinder_cache`, `_sphere_cache`, `_box_mesh_cache`) in `_add_cylinder()`, `_add_sphere()`, and `_add_box_visual()`.
    - Share **1 `SphereMesh`** (`radial_segments = 8, rings = 6`) and **1 shared emissive `StandardMaterial3D`** (`power_bulb_material`) across all 8 `power_bulbs` with `cast_shadow = SHADOW_CASTING_SETTING_OFF`.
    - Set `cast_shadow = SHADOW_CASTING_SETTING_OFF` on micro-props (`Clock` hour marks/hands/pin, `Family photographs` figures/heads/caption/crack, `Hidden panel` 10 nails, `Kitchen` 6 knobs + 4 burner caps + 5 breadcrumbs + polaroid figures + mug coffee, `StudyDesk` drawer pulls, `Research notebook` ink bars).
    - Batch all static wings, stairs, `OldTable`, `KitchenCounter`, and `StudyDesk` visual `MeshInstance3D`s via `StaticMeshBatcher` (keeping all `StaticBody3D` collision shapes and leaving dynamic/interactive bodies `family_photographs_body`, `hidden_panel_body`, `hidden_button_body`, `spare_fuse_body`, `hidden_radio` unbatched).
      - Reduces `ChapterOne` from ~210+ draw calls to ~12–16 draw calls.
    
    #### [MODIFY] arrival.gd
    Path: `scripts/world/arrival.gd`
    - Cache materials in `_material(color, emissive)` via a `Dictionary` (reduces ~205 `StandardMaterial3D` instances to ~10).
    - Convert the 30 pine trees (`120` individual `CylinderMesh` nodes) into **4 `MultiMeshInstance3D` nodes** (1 trunk `MultiMesh` + 3 crown-tier `MultiMesh`es, with far background pines `z < -18` or `|x| > 18` using a separate `cast_shadow = OFF` `MultiMesh` or `cast_shadow = OFF` on upper tiers).
    - Batch the 47 fence posts + 9 rails via `MultiMeshInstance3D` / `StaticMeshBatcher` and disable `cast_shadow` on flat ground strips (`Front walk`, `Walk stone 00..05`), `Dark entry`, and `Window*` planes.
      - Reduces `arrival.gd` from ~203 draw calls down to ~15 draw calls.
    
    ---
    
    ### 3. Lighting, Shadow Budget, Occlusion Culling & Quality Profiles
    
    #### [MODIFY] project.godot
    Path: `project.godot`
    - Enable occlusion culling:
      ```ini
      [rendering]
      occlusion_culling/use_occlusion_culling=true
      ```
    - Add `toggle_fps` input action mapped to `F3` (`physical_keycode: 4194334`).
    
    #### [MODIFY] room.gd & chapter_one.gd (Occlusion + Light Culling)
    - Attach `OccluderInstance3D` (`BoxOccluder3D`) to opaque perimeter/divider walls in `Room` (`WallNorthLeft`, `WallNorthRight`, `WallSouth`, `WallWest`) and `ChapterOne` (`Hall west north/middle`, `Hall east north/south`, `Hall end`, `Kitchen north wall`, `Kitchen study divider`, `Study west/far wall`, `Service far/north/south walls`), plus an occluder on `hidden_panel_body` that is freed/disabled when revealed.
    - In `ChapterOne._set_scene_lighting(powered: bool)`:
      - Set `light.visible = powered` on `power_lights`, `CeilingLamp/Light`, `LightingRig/Moonlight`, `LightingRig/WindowFill`, and `LightingRig/CorridorFill` (prevents dark/unpowered lights from incurring clustering or shadow passes at game start).
      - Toggle `power_bulb_material` emission once instead of looping through 8 materials, and avoid calling `.duplicate()` repeatedly in `_set_emission()`.
    - Tighten `power_lights` `omni_range` from `7.0` to `4.6` and enable `distance_fade_enabled = true` (`distance_fade_begin = 9.0`, `distance_fade_length = 3.0`) to eliminate 5–7x light overdraw in the kitchen and study.
    
    #### [MODIFY] ceiling_lamp.tscn, main.tscn, arrival.tscn
    - `scenes/environment/ceiling_lamp.tscn`: enable `distance_fade_enabled = true` (`distance_fade_begin = 11.0`, `distance_fade_length = 3.0`).
    - `scenes/main/main.tscn`:
      - Tighten `Moonlight.directional_shadow_max_distance` from `25.0` to `16.0` (focused on bedroom window illumination).
      - Enable `distance_fade_enabled = true` (`distance_fade_begin = 9.0`, `distance_fade_length = 3.0`) on `WindowFill` and `CorridorFill`.
      - Keep `ReflectionProbe` `update_mode = 0` (`UPDATE_ONCE`).
    - `scenes/main/arrival.tscn`:
      - Enable `volumetric_fog_temporal_reprojection_enabled = true` (`0.9`), tighten `volumetric_fog_length` from `48.0` to `26.0`, and configure `Moonlight.directional_shadow_mode = 0` with `directional_shadow_max_distance = 28.0`.
    
    #### [MODIFY] quality_profiles.gd & graphics.gd
    Paths: `scripts/graphics/quality_profiles.gd`, `scripts/graphics/graphics.gd`
    - Update `PROFILES` under **Option A**:
      - **LOW (`Baja`)**: `msaa_3d: 0`, `screen_space_aa: 0`, `anisotropic_filtering_level: 0`, `positional_shadow_atlas_size: 1024`, `directional_shadow_size: 1024`, `shadow_filter_quality: 0`, `omni_shadow_mode: 0` (Dual Paraboloid), `shadows: false`, `ssao: false`, `ssao_quality: 0`, `glow: false`, `reflection_probe: false`, `reflection_probe_shadows: false`, `volumetric_fog: false`, `volumetric_fog_size: 32`, `grain_strength: 0.0`, `vignette_strength: 0.1`.
      - **MEDIUM (`Media`, Default)**: `msaa_3d: 0`, `screen_space_aa: 2` (SMAA), `anisotropic_filtering_level: 2` (4x), `positional_shadow_atlas_size: 2048`, `directional_shadow_size: 2048`, `shadow_filter_quality: 1` (Soft Very Low/Low), `omni_shadow_mode: 0` (Dual Paraboloid), `shadows: true`, `ssao: true`, `ssao_quality: 1` (Low + `half_size = true`), `glow: true` (`bicubic = false`), `reflection_probe: true`, `reflection_probe_shadows: false`, `volumetric_fog: false`, `volumetric_fog_size: 48`, `grain_strength: 0.009`, `vignette_strength: 0.14`.
      - **HIGH (`Alta`)**: `msaa_3d: 1` (2x), `screen_space_aa: 0`, `anisotropic_filtering_level: 3` (8x), `positional_shadow_atlas_size: 4096`, `directional_shadow_size: 4096`, `shadow_filter_quality: 2` (Soft Medium), `omni_shadow_mode: 1` (Cube), `shadows: true`, `ssao: true`, `ssao_quality: 2` (Medium + `half_size = true`), `glow: true` (`bicubic = true`), `reflection_probe: true`, `reflection_probe_shadows: true`, `volumetric_fog: true`, `volumetric_fog_size: 64`, `grain_strength: 0.006`, `vignette_strength: 0.12`.
    - In `graphics.gd`:
      - Apply `win.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if Settings.render_scale < 0.999 else Viewport.SCALING_3D_MODE_BILINEAR`.
      - Apply `RenderingServer.directional_shadow_atlas_set_size()`, `directional_soft_shadow_filter_set_quality()`, `positional_soft_shadow_filter_set_quality()`, `environment_set_ssao_quality()`, `environment_glow_set_use_bicubic_upscale()`, and `environment_set_volumetric_fog_volume_size()`.
      - Apply `omni_shadow_mode` on `OmniLight3D`s in `_apply_light()`, and `probe.enable_shadows` in `_apply_reflection_probe()`.
      - Fast-path `apply_to_node()` to return immediately for unrelated geometry/collision nodes (`if not (node is WorldEnvironment or node is Light3D or node is ReflectionProbe or node is CanvasLayer): return`).
    
    ---
    
    ### 4. Post-Processing & Material/Texture Bandwidth Optimization
    
    #### [NEW] vignette_only.gdshader
    #### [MODIFY] post_process.gdshader, post_fx.gd, post_fx.tscn
    Paths: `shaders/vignette_only.gdshader`, `shaders/post_process.gdshader`, `scripts/graphics/post_fx.gd`, `scenes/fx/post_fx.tscn`
    - `vignette_only.gdshader` uses `render_mode unshaded, blend_mix;` and outputs `COLOR = vec4(0.0, 0.0, 0.0, vignette_alpha)` without sampling `hint_screen_texture` (zero full-screen copy overhead on `Low`).
    - `post_fx.gd` stores preloaded `ShaderMaterial`s for grain+vignette (`post_process.gdshader`) and vignette-only (`vignette_only.gdshader`), switching based on `grain_strength > 0.0001` and setting `overlay.visible = false` if both `grain_strength` and `vignette_strength` are zero.
    
    #### [NEW] lamp_shade.tres
    #### [MODIFY] lamp_metal.tres, ceiling_lamp.tscn
    - Remove `cull_mode = 2` from `materials/lamp_metal.tres` (restores back-face culling on `Canopy`, `Rod`, `ShadeRim`).
    - Add `materials/lamp_shade.tres` with `cull_mode = 2` exclusively for `CeilingLamp/Shade`.
    
    **Importante:** la interpretación retrospectiva no debe ser necesariamente conocida por el jugador durante el capítulo 1. Tampoco debe exponerse toda en una sola explicación final: cada frase debe encontrar su sentido cuando la historia esté preparada para revelarlo.
    
    ---
    
    # 9. El primer capítulo: función narrativa y continuidad
    
    ## Título de trabajo
    
    **Capítulo 1 — La casa todavía escucha**
    
    ## Objetivo dramático
    
    Presentar a Brian, la casa y la frecuencia. Instalar la hipótesis de que algo ocurrió con los padres y que ellos investigaban una señal extraña. Cerrar el capítulo con una prueba de que la transmisión conoce a Brian y con el descubrimiento de un acceso oculto.
    
    El capítulo no debe revelar la identidad de Mara ni el vínculo entre ella y Brian.
    
    ## Secuencia general
    
    ### 0. El mensaje original
    
    > «Brian... necesito que vuelvas a la casa de tus padres. Algo pasó ahí. Hay algo que tenés que encontrar. Y si escuchás mi voz ahí adentro...»
    
    La comunicación se corta. Si se omite el mensaje, Brian recuerda el motivo de su regreso al entrar en la casa. La continuación propuesta para la mejora 5, «no me contestes», queda reservada para la revisión del sótano.
    
    ### 1. La casa a oscuras
    
    Brian llega a la casa deshabitada sin electricidad. Puede reconocer las llaves de ambos padres junto a la entrada y encontrar la mesa puesta para dos en la cocina. Son indicios de una interrupción. No confirman qué ocurrió ni cuándo.
    
    El fusible de repuesto está en el escritorio de la primera habitación. Al instalarlo en el tablero de la cocina vuelve la corriente.
    
    ### 2. La primera transmisión
    
    La radio del estudio se enciende sola.
    
    > «No deberías haber vuelto.»
    
    Brian puede haber visitado el estudio a oscuras. En ese caso ya reconoce la letra de sus padres y la ubicación del receptor.
    
    ### 3. El cuaderno y la segunda transmisión
    
    Al leer el cuaderno, Brian distingue dos caligrafías. Sus padres registraron la misma señal en fechas distintas a las 03:17. Ambas entradas señalan 88,7 MHz. En esta versión la lectura habilita el dial. La sintonía libre se evaluará en la mejora 2.
    
    > «Brian... en el pasillo todavía está la foto de ustedes tres. Mirá detrás del marco.»
    
    ### 4. Las fotografías
    
    En el pasillo hay una foto familiar y otra de Brian sentado en un banco junto al río. En las dos, alguien dibujó una figura a su lado con tinta azul. Brian recuerda haber estado solo en el banco. Compararlas es opcional. Después de escuchar la transmisión, puede desplazar el marco familiar para descubrir un botón. Al pulsarlo, se abre el panel. La voz conoce a Brian y su casa. El jugador todavía desconoce cómo.
    
    ### 5. El acceso oculto
    
    La escalera conduce a un espacio oculto relacionado con el equipamiento de radio de sus padres.
    
    Una nota dice:
    
    > «Ya no podemos apagarla».
    
    Desde abajo se escucha:
    
    > «Brian...»
    >
    > «¿Estás ahí?»
    
    Brian se acerca a la escalera descendente. La radio del estudio vuelve a emitir:
    
    > **«No deberías haber vuelto»**.
    
    La voz parece estar detrás de Brian. Corte a negro.
    
    **FIN DEL CAPÍTULO 1**
    
    ## Resultado esperado
    
    El jugador termina con preguntas concretas:
    
    - ¿Dónde están los padres de Brian?
    - ¿Qué investigaban?
    - ¿Quién le habla por la radio?
    - ¿Por qué la señal conoce su nombre?
    - ¿Qué hay debajo de la casa?
    - ¿Por qué alguien le advierte que no abra la puerta?
    
    No debe terminar preguntándose si Brian tiene una hija. Esa posibilidad no debe estar disponible todavía.
    
    ---
    
    # 10. Dirección de tono y puesta en escena
    
    ## 10.1. Terror
    
    El terror debe surgir de la incertidumbre, la exploración, la escucha y los cambios sutiles en espacios familiares.
    
    Priorizar:
    
    - silencio y pausas;
    - sonidos con una ubicación difícil de determinar;
    - pequeñas anomalías ambientales;
    - interferencias que aparecen de forma significativa;
    - objetos cotidianos que adquieren un sentido extraño;
    - espacios que parecen haber cambiado cuando Brian no miraba.
    
    Evitar:
    
    - sustos constantes;
    - monstruos o enemigos introducidos solo para mantener acción;
    - explicaciones sobrenaturales genéricas;
    - diálogos que describen lo que el jugador acaba de ver;
    - documentos extensos que sustituyan la exploración.
    
    ## 10.2. Voz y diálogo
    
    Los diálogos deben ser breves y naturales. Las voces pueden comunicar emociones contradictorias, pero no deben explicar la mitología de manera directa.
    
    La voz de Mara debe conservar continuidad interpretativa. La distorsión pertenece al canal, no a su identidad.
    
    ## 10.3. Audio como narrativa
    
    El sonido es una fuente de información y una mecánica del juego. Cada patrón sonoro recurrente debe tener un propósito o una posible relectura.
    
    No usar ruido de radio aleatorio como decoración cuando pueda confundirse con una pista narrativa.
    
    ## 10.4. Estética
    
    El juego tiene perspectiva en primera persona y una dirección retro. La casa debe sentirse como una vivienda real, con una historia familiar, no como un decorado de terror genérico.
    
    La linterna es una herramienta importante de exploración. La oscuridad debe generar tensión sin impedir la navegación.
    
    ---
    
    # 11. Pistas justas y protección del giro
    
    La revelación final debe sentirse inesperada, pero legítima. Al volver a jugar, el jugador debe poder reconocer que la historia nunca mintió: simplemente ocultó información que todavía no podía interpretar.
    
    ## 11.1. Sí hacer
    
    - Repetir patrones de audio con pequeñas variaciones significativas.
    - Mantener consistente la voz de Mara.
    - Presentar fechas o registros fuera de orden, sin explicar su significado.
    - Hacer que las transmisiones respondan a eventos que Brian todavía no vivió.
    - Usar objetos y documentos de los padres para construir la explicación del canal.
    - Permitir que una frase cambie de significado a medida que se descubre información.
    - Reproducir o evocar el mensaje original cerca del final para que el jugador reconozca la voz.
    
    ## 11.2. No hacer
    
    - Mencionar explícitamente que Brian tuvo una hija antes del desenlace.
    - Introducir diálogos sobre una hija perdida, un embarazo oculto o un vínculo paterno desconocido.
    - Dar a Mara una voz deliberadamente infantil para que el jugador deduzca su edad o relación.
    - Hacer que Brian reconozca la voz como alguien de su familia.
    - Nombrar a Mara en documentos o interfaces visibles antes de la revelación.
    - Resolver toda la anomalía mediante una nota explicativa.
    - Convertir a la frecuencia en una entidad malvada con poderes ilimitados.
    extends Resource
    class_name RadioTransmission
    ## Data-only definition for a tunable radio signal. Chapter code decides when
    ## to unlock it; the receiver owns only tuning and presentation.
    @export var identifier: StringName
    @export_range(50.0, 200.0, 0.1) var frequency_mhz := 88.7
    @export_range(0.01, 2.0, 0.01) var tolerance_mhz := 0.08
    @export_multiline var subtitles := ""
    @export var required_flags: PackedStringArray = []
    @export var priority := 0
    @export var one_shot := true
    extends CanvasLayer
    
    const FADE_SECONDS := 0.35
    const AudioTeardown = preload("res://scripts/audio_teardown.gd")
    var transitioning := false
    var quitting := false
    var rect: ColorRect
    
    func _ready() -> void:
        process_mode = Node.PROCESS_MODE_ALWAYS
        get_tree().auto_accept_quit = false
        get_tree().root.close_requested.connect(quit_game)
        layer = 100
        var overlay := Control.new()
        overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(overlay)
        rect = ColorRect.new()
        rect.color = Color.BLACK
        rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
        rect.modulate.a = 0.0
        overlay.add_child(rect)
    
    func quit_game() -> void:
        if quitting:
            return
        quitting = true
        rect.modulate.a = 1.0
        await AudioTeardown.drain(get_tree(), get_tree().current_scene)
        get_tree().quit()
    
    func change_scene(path: String) -> void:
        if transitioning or quitting:
            return
        transitioning = true
        var tween := create_tween()
        tween.tween_property(rect, "modulate:a", 1.0, FADE_SECONDS)
        await tween.finished
        if quitting:
            return
        var error := get_tree().change_scene_to_file(path)
        if error != OK:
            transitioning = false
            _fade_in()
            return
        await get_tree().scene_changed
        _fade_in()
    
    func _fade_in() -> void:
        var tween := create_tween()
        tween.tween_property(rect, "modulate:a", 0.0, FADE_SECONDS)
        await tween.finished
        transitioning = false
    ✓ • 0ms

## Activity

    $ cat scripts/world/footsteps.gd; rg -n '^(func|static |class|var |const )' scripts/world/arrival.gd; cat scripts/menu/main_menu.gd; cat scripts/world/front_door.gd; cat scripts/world/mesh_batcher.gd; ls scenes/{main,environment,menu,player,interactables} shaders materials assets/audio; cat scripts/graphics/post_fx.gd; cat scripts/settings.gd | tail -75; sed -n '220,380p' tools/benchmark_perf.gd; sed -n '1,82p' VOICES.md
    extends AudioStreamPlayer
    ## Advance by the distance the body actually covered on the floor.
    const Layout = preload("res://scripts/world/house_layout.gd")
    const WOOD := [
        preload("res://assets/audio/storm/step_wood_0.wav"),
        preload("res://assets/audio/storm/step_wood_1.wav"),
        preload("res://assets/audio/storm/step_wood_2.wav"),
        preload("res://assets/audio/storm/step_wood_3.wav"),
    ]
    const STONE := [
        preload("res://assets/audio/storm/step_stone_0.wav"),
        preload("res://assets/audio/storm/step_stone_1.wav"),
        preload("res://assets/audio/storm/step_stone_2.wav"),
    ]
    const EARTH := [
        preload("res://assets/audio/storm/step_earth_0.wav"),
        preload("res://assets/audio/storm/step_earth_1.wav"),
        preload("res://assets/audio/storm/step_earth_2.wav"),
    ]
    const FIRST_STEP := 0.43
    var remaining := FIRST_STEP
    
    func _samples_at(position: Vector3) -> Array:
        var point := Vector2(position.x, position.z)
        if Layout.PATH.has_point(point):
            return STONE
        if Layout.YARD.has_point(point) and not Layout.PORCH.has_point(point):
            return EARTH
        if Layout.SERVICE.has_point(point) and (point.x < 4.4 or point.x > 6.4):
            return STONE
        return WOOD
    
    func advance(player: PlayerController, quiet_db: float) -> void:
        var distance := player.get_position_delta().slide(Vector3.UP).length()
        if not player.is_on_floor() or not player.is_physics_processing() or not player.can_process() \
                or get_tree().has_group("modal_interaction") or distance < 0.001:
            remaining = FIRST_STEP
            return
        remaining -= distance
        if remaining > 0.0:
            return
        var speed := player.get_real_velocity().slide(Vector3.UP).length()
        var sprint := smoothstep(player.walk_speed, player.sprint_speed, speed)
        remaining += lerpf(1.6, 1.78, sprint)
        var samples := _samples_at(player.position)
        var index := randi_range(0, samples.size() - 1)
        if samples[index] == stream:
            index = (index + 1) % samples.size()
        stream = samples[index]
        volume_db = lerpf(-10.0, -7.0, sprint) + quiet_db * 0.65
        pitch_scale = randf_range(0.94, 1.06)
        play()
    4:const Layout = preload("res://scripts/world/house_layout.gd")
    5:const MAT_GROUND := preload("res://materials/ground.tres")
    6:const MAT_STONE := preload("res://materials/stone.tres")
    7:const MAT_TIMBER := preload("res://materials/outdoor_timber.tres")
    8:const MAT_ROOF := preload("res://materials/roof_shingle.tres")
    9:const MAT_METAL := preload("res://materials/painted_metal.tres")
    10:const MAT_BARK := preload("res://materials/bark.tres")
    11:const MAT_FOLIAGE := preload("res://materials/foliage.tres")
    13:var _static: Array[MeshInstance3D] = []
    15:func _ready() -> void:
    25:func _box(pos: Vector3, size: Vector3, material: Material, angle := Vector3.ZERO,
    37:func _solid(label: String, pos: Vector3, size: Vector3) -> void:
    48:func _build_ground_and_path() -> void:
    73:func _build_roof() -> void:
    99:func _build_porch() -> void:
    132:func _build_lantern_frame() -> void:
    145:func _build_fences() -> void:
    153:func _fence(start: Vector3, end: Vector3) -> void:
    167:func _build_forest() -> void:
    202:func _pine_mesh(rng: RandomNumberGenerator) -> ArrayMesh:
    224:func _add_multimesh(mesh_name: String, mesh: Mesh, material: Material,
    240:func _build_understory() -> void:
    277:func _grass_mesh() -> ArrayMesh:
    extends Control
    ## Main menu: the entry point of the game. Offers "Jugar" (start the
    ## prototype) and "Configuración" (brightness, graphics quality, render scale,
    ## window size, fullscreen, VSync and FPS counter settings).
    
    const INTRO_SCENE := "res://scenes/cinematics/intro.tscn"
    
    @onready var menu_panel: Control = $MenuPanel
    @onready var config_panel: Control = $ConfigPanel
    @onready var play_button: Button = $MenuPanel/MenuCenter/MenuBox/PlayButton
    @onready var settings_button: Button = $MenuPanel/MenuCenter/MenuBox/SettingsButton
    @onready var brightness_slider: HSlider = $ConfigPanel/ConfigBox/BrightnessRow/BrightnessSlider
    @onready var brightness_value: Label = $ConfigPanel/ConfigBox/BrightnessRow/BrightnessValue
    @onready var quality_option: OptionButton = $ConfigPanel/ConfigBox/QualityRow/QualityOption
    @onready var render_scale_option: OptionButton = $ConfigPanel/ConfigBox/RenderRow/RenderScaleOption
    @onready var window_size_option: OptionButton = $ConfigPanel/ConfigBox/WindowRow/WindowSizeOption
    @onready var fullscreen_toggle: CheckButton = $ConfigPanel/ConfigBox/FullscreenRow/FullscreenToggle
    @onready var vsync_toggle: CheckButton = $ConfigPanel/ConfigBox/VsyncRow/VsyncToggle
    @onready var motion_toggle: CheckButton = $ConfigPanel/ConfigBox/MotionRow/MotionToggle
    @onready var fps_toggle: CheckButton = $ConfigPanel/ConfigBox/FpsRow/FpsToggle
    @onready var back_button: Button = $ConfigPanel/ConfigBox/BackButton
    
    func _ready() -> void:
        _populate_options()
        _sync_controls_from_settings()
        Settings.changed.connect(_sync_controls_from_settings)
        play_button.grab_focus()
    
    func _on_play_pressed() -> void:
        SceneTransition.change_scene(INTRO_SCENE)
    
    func _on_settings_pressed() -> void:
        menu_panel.visible = false
        config_panel.visible = true
        quality_option.grab_focus()
    
    func _on_back_pressed() -> void:
        config_panel.visible = false
        menu_panel.visible = true
        settings_button.grab_focus()
    
    func _on_brightness_changed(value: float) -> void:
        Settings.set_brightness(value)
        brightness_value.text = "%.2f" % value
    
    func _on_quality_selected(index: int) -> void:
        if index < 0 or index >= Settings.QUALITY_IDS.size():
            return
        Settings.set_quality(Settings.QUALITY_IDS[index])
    
    func _on_render_scale_selected(index: int) -> void:
        if index < 0 or index >= Settings.RENDER_SCALES.size():
            return
        Settings.set_render_scale(Settings.RENDER_SCALES[index])
    
    func _on_window_size_selected(index: int) -> void:
        if index < 0 or index >= Settings.WINDOW_SIZES.size():
            return
        Settings.set_window_size(Settings.WINDOW_SIZES[index])
    
    func _on_fullscreen_toggled(toggled_on: bool) -> void:
        Settings.set_fullscreen(toggled_on)
    
    func _on_vsync_toggled(toggled_on: bool) -> void:
        Settings.set_vsync(toggled_on)
    
    func _on_fps_toggled(toggled_on: bool) -> void:
        Settings.set_show_fps(toggled_on)
    
    func _populate_options() -> void:
        quality_option.clear()
        for id: String in Settings.QUALITY_IDS:
            quality_option.add_item(str(Settings.QUALITY_LABELS[id]))
        render_scale_option.clear()
        for label: String in Settings.RENDER_SCALE_LABELS:
            render_scale_option.add_item(label)
        window_size_option.clear()
        for size: Vector2i in Settings.WINDOW_SIZES:
            window_size_option.add_item("%dx%d" % [size.x, size.y])
    
    func _sync_controls_from_settings() -> void:
        brightness_slider.value = Settings.brightness
        brightness_value.text = "%.2f" % Settings.brightness
        quality_option.selected = maxi(Settings.QUALITY_IDS.find(Settings.quality), 0)
        render_scale_option.selected = _render_scale_index(Settings.render_scale)
        window_size_option.selected = maxi(Settings.WINDOW_SIZES.find(Settings.window_size), 0)
        fullscreen_toggle.set_pressed_no_signal(Settings.fullscreen)
        vsync_toggle.set_pressed_no_signal(Settings.vsync)
        motion_toggle.set_pressed_no_signal(Settings.camera_motion)
        fps_toggle.set_pressed_no_signal(Settings.show_fps)
    
    func _render_scale_index(value: float) -> int:
        for i in Settings.RENDER_SCALES.size():
            if absf(Settings.RENDER_SCALES[i] - value) < 0.001:
                return i
        return 0
    
    func _on_motion_toggled(toggled_on: bool) -> void:
        Settings.set_camera_motion(toggled_on)
    extends "res://scripts/world/uv_box_auto.gd"
    ## The door mesh and its solid leaf rotate together about the left hinge.
    const SPEED := PI * 1.15
    var interaction_text := "Abrir la puerta principal"
    var open_angle := 0.0
    var target := 0.0
    
    @onready var player: CharacterBody3D = $"../Player"
    @onready var capsule := player.get_node("CollisionShape3D").shape as CapsuleShape3D
    @onready var leaf := $CollisionShape3D.shape as BoxShape3D
    
    func _ready() -> void:
        super()
        set_physics_process(false)
    
    func interact(actor: Node3D) -> void:
        if is_physics_processing():
            return
        if is_zero_approx(rotation.y):
            # Push away from the person approaching, on either side of the porch.
            open_angle = PI/2 if actor.global_position.z > global_position.z else -PI/2
            target = open_angle
        else:
            target = 0.0
        set_physics_process(true)
    
    func _physics_process(delta: float) -> void:
        var next := move_toward(rotation.y, target, SPEED * delta)
        # Reopen if the player stepped into the sweep after pressing E.
        # When the leaf is already touching them, allow movement away.
        var distance := _clearance(next)
        if distance < capsule.radius + player.safe_margin and distance < _clearance(rotation.y):
            if is_zero_approx(target):
                target = open_angle
            return
        rotation.y = next
        if is_equal_approx(next, target):
            interaction_text = "Abrir la puerta principal" if is_zero_approx(target) else "Cerrar la puerta principal"
            set_physics_process(false)
    
    func _clearance(angle: float) -> float:
        var local := (player.global_position - global_position).rotated(Vector3.UP, -angle)
        var nearest := Vector2(clampf(local.x, 0, leaf.size.x), clampf(local.z, -leaf.size.z/2, leaf.size.z/2))
        return Vector2(local.x, local.z).distance_to(nearest)
    class_name StaticMeshBatcher
    extends RefCounted
    ## Combines static mesh surfaces by material and shadow mode while keeping
    ## collision bodies and their shapes in their original scene locations.
    
    static func batch_meshes(parent: Node3D, meshes: Array[MeshInstance3D],
            batch_name: String = "BatchedGeometry") -> Array[MeshInstance3D]:
        var buckets: Dictionary = {}
        var eligible: Array[MeshInstance3D] = []
        for instance in meshes:
            if not is_instance_valid(instance) or instance.mesh == null or not instance.is_inside_tree():
                continue
            var transform := parent.global_transform.affine_inverse() * instance.global_transform
            # SurfaceTool transforms positions, normals and tangents. Keep mirrored
            # geometry untouched because its triangle winding needs explicit reversal.
            if transform.basis.determinant() <= 0.0:
                continue
            eligible.append(instance)
            for surface in instance.mesh.get_surface_count():
                var material := instance.material_override
                if material == null:
                    material = instance.get_surface_override_material(surface)
                if material == null:
                    material = instance.mesh.surface_get_material(surface)
                var cast_shadow := int(instance.cast_shadow)
                var bucket_key := str(cast_shadow)
                var bucket: Dictionary = buckets.get(bucket_key, {})
                if bucket.is_empty():
                    bucket = {"cast_shadow": cast_shadow, "surfaces": {}}
                    buckets[bucket_key] = bucket
                var surface_key := str(material.get_instance_id() if material != null else 0)
                var surfaces: Dictionary = bucket["surfaces"]
                var surface_bucket: Dictionary = surfaces.get(surface_key, {})
                var tool: SurfaceTool
                if surface_bucket.is_empty():
                    tool = SurfaceTool.new()
                    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
                    tool.set_material(material)
                    surface_bucket = {"tool": tool, "material": material}
                    surfaces[surface_key] = surface_bucket
                else:
                    tool = surface_bucket["tool"] as SurfaceTool
                tool.append_from(instance.mesh, surface, transform)
        var result: Array[MeshInstance3D] = []
        var index := 0
        for bucket_key in buckets:
            var bucket: Dictionary = buckets[bucket_key]
            var combined_mesh := ArrayMesh.new()
            for surface_key in bucket["surfaces"]:
                var surface_bucket: Dictionary = bucket["surfaces"][surface_key]
                var tool := surface_bucket["tool"] as SurfaceTool
                var surface_mesh := tool.commit()
                var arrays := surface_mesh.surface_get_arrays(0)
                combined_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
                combined_mesh.surface_set_material(combined_mesh.get_surface_count() - 1,
                        surface_bucket["material"] as Material)
            var combined := MeshInstance3D.new()
            combined.name = "%s_%02d" % [batch_name, index]
            combined.mesh = combined_mesh
            combined.cast_shadow = int(bucket["cast_shadow"]) as GeometryInstance3D.ShadowCastingSetting
            parent.add_child(combined)
            result.append(combined)
            index += 1
        for instance in eligible:
            instance.visible = false
            instance.queue_free()
        return result
    assets/audio:
    intro.wav
    intro.wav.import
    radio_call.wav
    radio_call.wav.import
    radio_under_voice.wav
    radio_under_voice.wav.import
    radio_warning.wav
    radio_warning.wav.import
    storm
    thoughts
    
    materials:
    bark.tres
    brass.tres
    ceiling_boards.tres
    exterior_silhouette.tres
    fabric.tres
    floor_wood.tres
    foliage.tres
    furniture_wood.tres
    glass.tres
    ground.tres
    lamp_metal.tres
    lamp_shade.tres
    night_backdrop.tres
    outdoor_timber.tres
    painted_metal.tres
    paper.tres
    plaster_ceiling.tres
    plaster_wall.tres
    roof_shingle.tres
    stone.tres
    
    scenes/environment:
    ceiling_lamp.tscn
    chair.tscn
    desk.tscn
    door.tscn
    exterior.tscn
    room.tscn
    storm.tscn
    window.tscn
    
    scenes/interactables:
    photo_view.tscn
    radio.tscn
    
    scenes/main:
    arrival.tscn
    main.tscn
    
    scenes/menu:
    main_menu.tscn
    pause_menu.tscn
    
    scenes/player:
    player.tscn
    
    shaders:
    flashlight_beam.gdshader
    flashlight_beam.gdshader.uid
    post_process.gdshader
    post_process.gdshader.uid
    rain.gdshader
    rain.gdshader.uid
    rain_glass.gdshader
    rain_glass.gdshader.uid
    vignette_only.gdshader
    vignette_only.gdshader.uid
    extends CanvasLayer
    ## World-only finishing overlay (vignette + stable film grain). It sits on a
    ## CanvasLayer between the 3D world and the HUD/pause UI and receives its
    ## quality parameters from the Graphics controller.
    
    const POST_FX_GROUP := &"graphics_post_fx"
    const GRAIN_VIGNETTE_SHADER := preload("res://shaders/post_process.gdshader")
    const VIGNETTE_SHADER := preload("res://shaders/vignette_only.gdshader")
    
    @onready var overlay: ColorRect = $Overlay
    var _grain_material: ShaderMaterial
    var _vignette_material: ShaderMaterial
    
    func _ready() -> void:
        add_to_group(POST_FX_GROUP)
        _grain_material = ShaderMaterial.new()
        _grain_material.shader = GRAIN_VIGNETTE_SHADER
        _vignette_material = ShaderMaterial.new()
        _vignette_material.shader = VIGNETTE_SHADER
        overlay.material = _grain_material
        var graphics := get_node_or_null("/root/Graphics")
        if graphics != null:
            graphics.call("apply_to_node", self)
    
    func apply_quality_profile(profile: Dictionary) -> void:
        if overlay == null:
            return
        var grain_strength := float(profile.get("grain_strength", 0.0))
        var vignette_strength := float(profile.get("vignette_strength", 0.0))
        overlay.visible = grain_strength > 0.0001 or vignette_strength > 0.0001
        if not overlay.visible:
            return
        if grain_strength > 0.0001:
            _grain_material.set_shader_parameter("grain_strength", grain_strength)
            _grain_material.set_shader_parameter("vignette_strength", vignette_strength)
            overlay.material = _grain_material
        else:
            _vignette_material.set_shader_parameter("vignette_strength", vignette_strength)
            overlay.material = _vignette_material
    ## configuration changes and for exercising migration paths.
    func reload() -> void:
        _load()
        _apply_display()
        changed.emit()
    
    func _apply_display() -> void:
        _apply_window_size()
        # Mode last: leaving fullscreen must restore the chosen window size.
        _apply_fullscreen()
        _apply_vsync()
    
    func _apply_window_size() -> void:
        DisplayServer.window_set_size(window_size)
    
    func _apply_fullscreen() -> void:
        DisplayServer.window_set_mode(
                DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen
                else DisplayServer.WINDOW_MODE_WINDOWED)
    
    func _apply_vsync() -> void:
        DisplayServer.window_set_vsync_mode(
                DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
    
    func _save() -> void:
        var cfg := ConfigFile.new()
        cfg.set_value(SECTION, "version", CONFIG_VERSION)
        cfg.set_value(SECTION, "brightness", brightness)
        cfg.set_value(SECTION, "window_size", window_size)
        cfg.set_value(SECTION, "render_scale", render_scale)
        cfg.set_value(SECTION, "quality", quality)
        cfg.set_value(SECTION, "fullscreen", fullscreen)
        cfg.set_value(SECTION, "vsync", vsync)
        cfg.set_value(SECTION, "camera_motion", camera_motion)
        cfg.set_value(SECTION, "show_fps", show_fps)
        cfg.save(CONFIG_PATH)
    
    func _load() -> void:
        var cfg := ConfigFile.new()
        if cfg.load(CONFIG_PATH) != OK:
            return
        var version := int(cfg.get_value(SECTION, "version", 0))
        brightness = clampf(
                float(cfg.get_value(SECTION, "brightness", DEFAULT_BRIGHTNESS)),
                BRIGHTNESS_MIN, BRIGHTNESS_MAX)
        var loaded_window: Variant = cfg.get_value(SECTION, "window_size", DEFAULT_WINDOW_SIZE)
        if loaded_window is Vector2i and loaded_window.x > 0 and loaded_window.y > 0:
            window_size = loaded_window
        else:
            window_size = DEFAULT_WINDOW_SIZE
        fullscreen = bool(cfg.get_value(SECTION, "fullscreen", DEFAULT_FULLSCREEN))
        vsync = bool(cfg.get_value(SECTION, "vsync", DEFAULT_VSYNC))
        camera_motion = bool(cfg.get_value(SECTION, "camera_motion", true))
        show_fps = bool(cfg.get_value(SECTION, "show_fps", DEFAULT_SHOW_FPS))
        if version < CONFIG_VERSION or cfg.has_section_key(SECTION, "internal_size"):
            # Version 1 stored a fixed low internal resolution (for example
            # 426x240). Migrate to native rendering; never reuse the old key.
            render_scale = DEFAULT_RENDER_SCALE
            quality = DEFAULT_QUALITY
            _save()
        else:
            render_scale = _sanitize_render_scale(
                    cfg.get_value(SECTION, "render_scale", DEFAULT_RENDER_SCALE))
            quality = _sanitize_quality(
                    str(cfg.get_value(SECTION, "quality", DEFAULT_QUALITY)))
    
    func _sanitize_render_scale(value: Variant) -> float:
        var candidate := float(value)
        for supported: float in RENDER_SCALES:
            if absf(candidate - supported) < 0.001:
                return supported
        return DEFAULT_RENDER_SCALE
    
    func _sanitize_quality(value: String) -> String:
        return value if QUALITY_IDS.has(value) else DEFAULT_QUALITY
        return result
    
    func _place_camera(player: CharacterBody3D, camera: Camera3D, flashlight: SpotLight3D, pose: Dictionary) -> void:
        var position: Vector3 = pose["position"]
        var target: Vector3 = pose["target"]
        player.global_position = position
        player.velocity = Vector3.ZERO
        var flat_target := Vector3(target.x, position.y, target.z)
        if flat_target.distance_to(position) > 0.01:
            player.look_at(flat_target, Vector3.UP)
        camera.look_at(target, Vector3.UP)
        if flashlight != null:
            flashlight.call("set_enabled", bool(pose["flashlight"]))
    
    func _new_samples() -> Dictionary:
        var samples := {}
        for key: String in SAMPLE_KEYS:
            samples[key] = []
        return samples
    
    func _record_sample(samples: Dictionary, viewport_rid: RID) -> void:
        if _latest_delta > 0.0:
            samples["frame_times_ms"].append(_latest_delta * 1000.0)
        samples["cpu_render_ms"].append(RenderingServer.viewport_get_measured_render_time_cpu(viewport_rid))
        samples["gpu_render_ms"].append(RenderingServer.viewport_get_measured_render_time_gpu(viewport_rid))
        samples["draw_calls"].append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
        samples["objects"].append(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
        samples["primitives"].append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
        samples["video_mem_bytes"].append(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED))
    
    func _summarize(samples: Dictionary) -> Dictionary:
        var frame_times: Array = samples["frame_times_ms"].duplicate()
        frame_times.sort()
        var mean_frame_time := _mean(frame_times)
        return {
            "sample_count": frame_times.size(),
            "mean_fps": 1000.0 / mean_frame_time if mean_frame_time > 0.0 else 0.0,
            "mean_frame_time_ms": mean_frame_time,
            "p95_frame_time_ms": _percentile(frame_times, 0.95),
            "p99_frame_time_ms": _percentile(frame_times, 0.99),
            "mean_cpu_render_ms": _mean(samples["cpu_render_ms"]),
            "mean_gpu_render_ms": _mean(samples["gpu_render_ms"]),
            "mean_draw_calls": _mean(samples["draw_calls"]),
            "mean_objects": _mean(samples["objects"]),
            "mean_primitives": _mean(samples["primitives"]),
            "mean_video_mem_bytes": _mean(samples["video_mem_bytes"]),
        }
    
    func _mean(values: Array) -> float:
        if values.is_empty():
            return 0.0
        var total := 0.0
        for value in values:
            total += float(value)
        return total / float(values.size())
    
    func _percentile(sorted_values: Array, fraction: float) -> float:
        if sorted_values.is_empty():
            return 0.0
        var index := clampi(int(ceil(float(sorted_values.size()) * fraction)) - 1, 0, sorted_values.size() - 1)
        return float(sorted_values[index])
    
    func _add_variant_report(report: Dictionary, scene_name: String, preset: String, state: String, result: Dictionary) -> void:
        var scenes: Dictionary = report["scenes"]
        if not scenes.has(scene_name):
            scenes[scene_name] = {}
        var scene_report: Dictionary = scenes[scene_name]
        if not scene_report.has(preset):
            scene_report[preset] = {}
        var preset_report: Dictionary = scene_report[preset]
        preset_report[state] = result
    
    func _write_report(report: Dictionary) -> void:
        var absolute_out := ProjectSettings.globalize_path(_out_path)
        DirAccess.make_dir_recursive_absolute(absolute_out.get_base_dir())
        var file := FileAccess.open(_out_path, FileAccess.WRITE)
        if file == null:
            push_error("Cannot write performance report: " + _out_path)
            return
        file.store_string(JSON.stringify(report, "\t"))
        file.close()
    # Voces y generación de audio
    
    El episodio usa el motor local de Qwen3-TTS Studio con `Qwen3-TTS-12Hz-1.7B-Base`, idioma español y clonación con audio y transcripción de referencia. Los perfiles quedan en Studio. El juego solo necesita los WAV y sus archivos de importación.
    
    | Personaje | Perfil local | Pistas |
    | --- | --- | --- |
    | Brian | Lucho | 20 pensamientos en `assets/audio/thoughts/` |
    | Mujer desconocida | Valentina | `intro.wav`, `radio_warning.wav`, `radio_call.wav` y la toma de archivo `radio_under_voice.wav` en `assets/audio/` |
    
    El lote contiene 24 WAV. El episodio usa 23 y conserva una toma de archivo. La lluvia y el motor forman parte del video. La estática se genera durante el juego.
    
    Para repetir una toma, elegí el perfil en Studio, seleccioná el modelo Base de 1,7B y usá el texto de abajo. Se usó la referencia completa y temperatura 0,75, salvo en `kitchen.wav` y `notes.wav`, con 0,68. El modelo Base usa la interpretación de la grabación. Para cambiar la intención de manera explícita, elegí otra referencia del mismo personaje con esa interpretación.
    
    Exportá en WAV PCM mono de 16 bits a 24 kHz. En este lote se aplicó un filtro de graves a 65 Hz y se ajustó la ganancia hacia −18 LUFS con techo de −2 dBTP. El mensaje del celular tiene además un filtro de agudos a 6,4 kHz. Comprobá los tiempos si cambia la duración de una toma.
    
    Godot también necesita importar cada WAV. Después de agregar archivos nuevos,
    ejecutá una importación inicial y conservá los archivos `.wav.import` que
    genera junto a sus fuentes. La caché bajo `.godot/` es local y no se versiona:
    
    ```sh
    godot --headless --editor --path . --import --quit
    ```
    
    ### Pensamientos de Brian
    
    | Archivo | Texto sintetizado |
    | --- | --- |
    | `return_home.wav` | «Nunca pensé que fuera a volver a esta casa.» |
    | `power_hint.wav` | «Esto debería servir. Solo falta encontrar la caja de fusibles.» |
    | `frequency_hint.wav` | «Habría que probar en el dial ese ochenta y ocho coma siete que marcaron.» |
    | `button_hint.wav` | «Ese botón no está puesto por nada... tendría que probar qué acciona.» |
    | `recap.wav` | «Esa mujer no dijo quién era, pero sabía mi nombre. Me pidió que viniera a la casa... que hay algo que tengo que encontrar.» |
    | `spare.wav` | «Ni una luz en toda la casa. Si saltó un fusible, papá siempre dejaba alguno de repuesto.» |
    | `spare_room.wav` | «En el cuarto de la entrada había un escritorio... tal vez quedó alguno ahí.» |
    | `kitchen.wav` | «Creo que la caja de fusibles estaba en la cocina.» |
    | `sound.wav` | «Esa voz salió de una radio... venía del fondo.» |
    | `study.wav` | «Al final del pasillo está el estudio de papá. Debe haber salido de ahí.» |
    | `notes.wav` | «Si estaban buscando algo en esa radio, papá seguro lo dejó anotado.» |
    | `notebook.wav` | «Sobre el escritorio había un cuaderno abierto... tal vez anotaron algo ahí.» |
    | `parents.wav` | «Esta es la letra de papá. Y estas notas al margen son de mamá... los dos estaban siguiendo la misma señal.» |
    | `number.wav` | «¿Por qué anotaron los dos exactamente la misma frecuencia?» |
    | `photo.wav` | «¿Cómo puede saber que esa foto sigue colgada en el pasillo?» |
    | `seen.wav` | «Esa foto... la acabo de ver colgada en el pasillo.» |
    | `frame.wav` | «¿Qué podría haber escondido detrás de un marco en el pasillo?» |
    | `switch.wav` | «Había un botón escondido detrás del marco...» |
    | `stairs.wav` | «Nunca supe que hubiera algo detrás de esa pared...» |
    | `descend.wav` | «Si escondieron esta bajada así, lo que buscaban tiene que estar abajo.» |
    
    ### Voz de la radio
    
    - `radio_warning.wav` · «No deberías haber vuelto.»
    - `radio_call.wav` · «Brian... en el pasillo todavía está la foto de ustedes tres. Mirá detrás del marco.»
    
    El subtítulo de la segunda transmisión está en `resources/transmissions/chapter_one_call.tres`.
    La toma de archivo `radio_under_voice.wav` dice «Debajo de ti... debajo de ti...». No se reproduce en la secuencia actual.
    
    ### Mensaje del celular
    
    `intro.wav` · «Brian... necesito que vuelvas a la casa de tus padres. Algo pasó ahí. Hay algo que tenés que encontrar. Y si escuchás mi voz ahí adentro...»
    
    El nodo `PhoneVoice` reproduce la voz por separado desde el segundo 9. Los tiempos de los subtítulos están en `scripts/menu/intro_cinematic.gd`. Para probar la reproducción y el salto, usá el reloj en tiempo real.
    
    ```sh
    godot --headless --path . -s res://tests/intro_voice_check.gd
    ```
    
    ## Referencia histórica de Piper
    
    Los comandos siguientes corresponden a la versión anterior.
    
    ### Consultar y descargar voces
    
    Definí la dirección del servidor para los siguientes comandos:
    
    ```sh
    export PIPER_API_URL=http://localhost:5000
    ```
    
    El catálogo remoto se obtiene con `GET /all-voices`; las voces ya disponibles
    localmente, con `GET /voices`:
    
    ```sh
    ✓ • 0ms

## Activity

    $ ls -1 scenes/{main,environment,menu,player,interactables} shaders materials assets/audio; cat tools/capture_graphics.gd | head -158; cat scenes/main/main.tscn | head -130; sed -n '215,310p' PERFORMANCE_OPTIMIZATION_PLAN.md; rg -n 'res://|video|clock|experimental' tests/phase1_check.gd | head -20; cat .gitignore
    assets/audio:
    intro.wav
    intro.wav.import
    radio_call.wav
    radio_call.wav.import
    radio_under_voice.wav
    radio_under_voice.wav.import
    radio_warning.wav
    radio_warning.wav.import
    storm
    thoughts
    
    materials:
    bark.tres
    brass.tres
    ceiling_boards.tres
    exterior_silhouette.tres
    fabric.tres
    floor_wood.tres
    foliage.tres
    furniture_wood.tres
    glass.tres
    ground.tres
    lamp_metal.tres
    lamp_shade.tres
    night_backdrop.tres
    outdoor_timber.tres
    painted_metal.tres
    paper.tres
    plaster_ceiling.tres
    plaster_wall.tres
    roof_shingle.tres
    stone.tres
    
    scenes/environment:
    ceiling_lamp.tscn
    chair.tscn
    desk.tscn
    door.tscn
    exterior.tscn
    room.tscn
    storm.tscn
    window.tscn
    
    scenes/interactables:
    photo_view.tscn
    radio.tscn
    
    scenes/main:
    arrival.tscn
    main.tscn
    
    scenes/menu:
    main_menu.tscn
    pause_menu.tscn
    
    scenes/player:
    player.tscn
    
    shaders:
    flashlight_beam.gdshader
    flashlight_beam.gdshader.uid
    post_process.gdshader
    post_process.gdshader.uid
    rain.gdshader
    rain.gdshader.uid
    rain_glass.gdshader
    rain_glass.gdshader.uid
    vignette_only.gdshader
    vignette_only.gdshader.uid
    extends SceneTree
    ## Windowed visual-capture harness. It renders fixed camera poses for each
    ## quality preset and writes PNGs plus a basic luminance report, so lighting,
    ## texture and post-process changes can be reviewed without playing.
    ##
    ## Requires a real display/GPU; the headless dummy renderer cannot draw:
    ##
    ##   godot --path . --resolution 1280x720 -s res://tools/capture_graphics.gd
    ##
    ## Optional user args (after --):
    ##   --out=user://captures      output folder
    ##   --presets=low,medium,high  subset of quality presets
    ##   --width=1280 --height=720  capture window size
    
    const MAIN_SCENE := "res://scenes/main/main.tscn"
    const AudioTeardown = preload("res://scripts/audio_teardown.gd")
    const GRAPHICS_POSES := preload("res://tools/graphics_poses.gd")
    const POSES: Dictionary = GRAPHICS_POSES.POSES
    const ARRIVAL_POSES: Dictionary = GRAPHICS_POSES.ARRIVAL_POSES
    
    var arrival := false
    var powered := false
    var main: Node3D
    var player: CharacterBody3D
    var camera: Camera3D
    var flashlight: SpotLight3D
    var settings: Node
    var out_dir := "user://captures"
    var presets: Array[String] = ["low", "medium", "high"]
    var width := 1280
    var height := 720
    var capture_failed := false
    
    func _initialize() -> void:
        if DisplayServer.get_name() == "headless":
            print("[capture] A real display/GPU is required; run without --headless.")
            quit(2)
            return
        _parse_args()
        settings = root.get_node_or_null("Settings")
        if settings == null:
            print("[capture] Settings autoload missing")
            quit(2)
            return
        settings.call("reset_to_defaults")
        DisplayServer.window_set_size(Vector2i(width, height))
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
        DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
    
        var packed: Resource = load("res://scenes/main/arrival.tscn" if arrival else MAIN_SCENE)
        if packed == null or not (packed is PackedScene):
            print("[capture] main.tscn failed to load")
            quit(2)
            return
        main = packed.instantiate()
        root.add_child(main)
        _run_captures()
    
    func _parse_args() -> void:
        for arg: String in OS.get_cmdline_user_args():
            var value := arg.get_slice("=", 1)
            if arg == "--arrival": arrival = true
            elif arg == "--powered": powered = true
            elif arg.begins_with("--out="):
                out_dir = value
            elif arg.begins_with("--presets="):
                presets.clear()
                for preset: String in value.split(",", false):
                    if preset in ["low", "medium", "high"]:
                        presets.append(preset)
                if presets.is_empty():
                    presets = ["low", "medium", "high"]
            elif arg.begins_with("--width="):
                width = maxi(640, int(value))
            elif arg.begins_with("--height="):
                height = maxi(360, int(value))
    
    func _run_captures() -> void:
        # Let room generation, deferred material import and light setup settle.
        for i in 6:
            await process_frame
        player = main.get_node_or_null("Player") as CharacterBody3D
        var hud := main.get_node_or_null("Player/UI") as CanvasLayer
        if hud != null:
            hud.visible = false
        if player == null:
            print("[capture] Player missing; cannot place capture cameras")
            quit(2)
            return
        player.set_physics_process(false)
        camera = player.get_node_or_null("CameraPivot/Camera3D") as Camera3D
        flashlight = player.get_node_or_null("CameraPivot/Camera3D/Flashlight") as SpotLight3D
        if camera == null:
            print("[capture] Player camera missing")
            quit(2)
            return
    
        print("[capture] adapter: ", RenderingServer.get_video_adapter_name(),
                " | renderer: ", ProjectSettings.get_setting("rendering/renderer/rendering_method"))
        main.get_node("ChapterOne").call("_set_scene_lighting", powered)
        var shots := POSES.duplicate()
        if arrival:
            shots = ARRIVAL_POSES.duplicate()
        for preset: String in presets:
            settings.call("set_quality", preset)
            for i in 3:
                await process_frame
            for pose_name: String in shots:
                var pose: Dictionary = shots[pose_name]
                for lit in [false,true]:
                    _place_camera(pose["position"], pose["target"], lit)
                    for i in 3:
                        await process_frame
                    await RenderingServer.frame_post_draw
                    var image := root.get_texture().get_image()
                    if image == null or image.is_empty():
                        print("[capture] ", preset, "/", pose_name, ": no image (renderer unavailable)")
                        capture_failed = true
                        continue
                    var path := "%s/%s_%s.png" % [out_dir, preset, pose_name + ("_on" if lit else "_off")]
                    var err := image.save_png(path)
                    var stats := _luminance_stats(image)
                    print("[capture] %s/%s -> %s  mean=%.3f p05=%.3f p95=%.3f  (%.0fx%.0f)" % [
                            preset, pose_name, path, stats[0], stats[1], stats[2],
                            image.get_width(), image.get_height()])
                    if err != OK:
                        capture_failed = true
                        print("[capture]   save failed: ", error_string(err))
        settings.call("reset_to_defaults")
        if not await AudioTeardown.drain(self, main):
            capture_failed = true
        print("[capture] done -> ", ProjectSettings.globalize_path(out_dir))
        quit(1 if capture_failed else 0)
    
    func _place_camera(position: Vector3, target: Vector3, flashlight_on: bool) -> void:
        if player == null or camera == null:
            return
        player.global_position = position
        player.velocity = Vector3.ZERO
        var flat_target := Vector3(target.x, position.y, target.z)
        if flat_target.distance_to(position) > 0.01:
            player.look_at(flat_target, Vector3.UP)
        camera.look_at(target, Vector3.UP)
        if flashlight != null:
            flashlight.call("set_enabled", flashlight_on)
    
    ## Mean and percentile luminance from a fixed 96x54 sample grid. Used as a
    ## quick "is the frame black/blown out" signal, not as a colour assertion.
    func _luminance_stats(image: Image) -> Array[float]:
        var values: Array[float] = []
        var columns := 96
        var rows := 54
        for row in rows:
            for column in columns:
                var x := int((column + 0.5) * image.get_width() / columns)
                var y := int((row + 0.5) * image.get_height() / rows)
                var colour := image.get_pixel(clampi(x, 0, image.get_width() - 1),
                        clampi(y, 0, image.get_height() - 1))
    [gd_scene load_steps=19 format=3]
    
    [ext_resource type="PackedScene" path="res://scenes/environment/room.tscn" id="1_room"]
    [ext_resource type="PackedScene" path="res://scenes/environment/desk.tscn" id="2_desk"]
    [ext_resource type="PackedScene" path="res://scenes/environment/chair.tscn" id="3_chair"]
    [ext_resource type="PackedScene" path="res://scenes/environment/door.tscn" id="4_door"]
    [ext_resource type="PackedScene" path="res://scenes/environment/window.tscn" id="5_window"]
    [ext_resource type="PackedScene" path="res://scenes/environment/ceiling_lamp.tscn" id="6_lamp"]
    [ext_resource type="PackedScene" path="res://scenes/environment/exterior.tscn" id="7_exterior"]
    [ext_resource type="PackedScene" path="res://scenes/player/player.tscn" id="9_player"]
    [ext_resource type="PackedScene" path="res://scenes/menu/pause_menu.tscn" id="10_pause"]
    [ext_resource type="PackedScene" path="res://scenes/fx/post_fx.tscn" id="11_post"]
    [ext_resource type="Script" path="res://scripts/world/chapter_one.gd" id="12_chapter"]
    [ext_resource type="Script" path="res://scripts/world/front_door.gd" id="13_front"]
    [ext_resource type="PackedScene" path="res://scenes/environment/storm.tscn" id="14_storm"]
    
    [sub_resource type="ProceduralSkyMaterial" id="SkyMat_night"]
    sky_top_color = Color(0.035, 0.052, 0.10, 1)
    sky_horizon_color = Color(0.19, 0.25, 0.34, 1)
    sky_curve = 0.5
    sky_energy_multiplier = 0.65
    ground_bottom_color = Color(0.004, 0.005, 0.009, 1)
    ground_horizon_color = Color(0.024, 0.032, 0.05, 1)
    ground_curve = 0.12
    ground_energy_multiplier = 0.5
    sun_angle_max = 0.0
    sun_curve = 0.15
    
    [sub_resource type="Sky" id="Sky_night"]
    sky_material = SubResource("SkyMat_night")
    radiance_size = 3
    
    [sub_resource type="Environment" id="Environment_main"]
    resource_local_to_scene = true
    background_mode = 2
    sky = SubResource("Sky_night")
    background_energy_multiplier = 0.75
    ambient_light_source = 2
    ambient_light_color = Color(0.72, 0.83, 1, 1)
    ambient_light_energy = 0.18
    reflected_light_source = 2
    tonemap_mode = 4
    tonemap_exposure = 2.6
    tonemap_agx_white = 6.0
    tonemap_agx_contrast = 1.05
    ssao_enabled = true
    ssao_radius = 0.85
    ssao_intensity = 1.4
    ssao_power = 1.5
    ssao_detail = 0.65
    ssao_horizon = 0.06
    ssao_sharpness = 0.98
    ssao_light_affect = 0.12
    glow_enabled = true
    glow_levels/2 = 0.35
    glow_levels/3 = 0.55
    glow_levels/4 = 0.35
    glow_levels/5 = 0.15
    glow_intensity = 0.3
    glow_strength = 0.85
    glow_bloom = 0.02
    glow_blend_mode = 1
    glow_hdr_threshold = 1.1
    glow_hdr_scale = 2.0
    fog_enabled = true
    fog_mode = 1
    fog_light_color = Color(0.075, 0.095, 0.14, 1)
    fog_light_energy = 0.35
    fog_sun_scatter = 0.05
    fog_density = 0.36
    fog_aerial_perspective = 0.0
    fog_sky_affect = 0.7
    fog_depth_curve = 1.05
    fog_depth_begin = 4.0
    fog_depth_end = 32.0
    fog_height = 0.0
    fog_height_density = 0.0
    volumetric_fog_enabled = true
    volumetric_fog_density = 0.02
    volumetric_fog_albedo = Color(0.62, 0.68, 0.8, 1)
    volumetric_fog_emission = Color(0, 0, 0, 1)
    volumetric_fog_emission_energy = 0.0
    volumetric_fog_anisotropy = 0.42
    volumetric_fog_length = 22.0
    volumetric_fog_detail_spread = 1.5
    volumetric_fog_ambient_inject = 0.08
    volumetric_fog_gi_inject = 0.0
    volumetric_fog_sky_affect = 0.7
    volumetric_fog_temporal_reprojection_enabled = true
    volumetric_fog_temporal_reprojection_amount = 0.9
    adjustment_enabled = true
    adjustment_brightness = 1.0
    adjustment_contrast = 1.0
    adjustment_saturation = 0.9
    
    [sub_resource type="StandardMaterial3D" id="mat_corridor_bulb"]
    albedo_color = Color(1, 0.78, 0.56, 1)
    emission_enabled = true
    emission = Color(1, 0.68, 0.44, 1)
    emission_energy_multiplier = 4.0
    
    [sub_resource type="SphereMesh" id="SphereMesh_corridor_bulb"]
    radius = 0.035
    height = 0.07
    
    [node name="Main" type="Node3D"]
    
    [node name="ChapterOne" type="Node3D" parent="."]
    script = ExtResource("12_chapter")
    
    [node name="WorldEnvironment" type="WorldEnvironment" parent="."]
    environment = SubResource("Environment_main")
    
    [node name="Room" parent="." instance=ExtResource("1_room")]
    
    [node name="Desk" parent="." instance=ExtResource("2_desk")]
    position = Vector3(-2.68, 0, -1)
    
    [node name="Chair" parent="." instance=ExtResource("3_chair")]
    position = Vector3(-1.9, 0, -1)
    rotation = Vector3(0, 1.5708, 0)
    
    [node name="Door" parent="." instance=ExtResource("4_door")]
    position = Vector3(1.65, 0, -2.3)
    rotation = Vector3(0, -1.5708, 0)
    
    [node name="FrontDoor" parent="." instance=ExtResource("4_door")]
    position = Vector3(1.65, 0, 2.375)
    script = ExtResource("13_front")
    
      - Cache `_build_static()` output in `static var _cached_static_stream: AudioStreamWAV` so the 11,025-sample generation runs at most once per session.
    
    ---
    
    ### 6. Resource Imports & Test Alignment
    
    #### [MODIFY] assets/audio/*.import (generated via Godot) & tests/graphics_check.gd
    - Run headless import (`godot --headless --editor --quit`) so all `.wav` audio files get valid `.import` metadata and compressed `.png`/`.jpeg` `.ctex` caches are regenerated.
    - Update `tests/graphics_check.gd`:
      - Assert Option A quality profile specs (`1024 / 2048 / 4096` shadow atlas, `volumetric_fog == false` on Low/Medium and `true` on High, `SCALING_3D_MODE_FSR` when `render_scale < 1.0`).
      - Assert `compress/mode == 2` on 3D PBR textures, `use_occlusion_culling == true`, and both `post_process.gdshader` (`hint_screen_texture`) and `vignette_only.gdshader` (no `hint_screen_texture`).
      - Assert `Settings` `vsync` & `show_fps` defaults, setters, and persistence.
    
    ---
    
    ## Verification Plan
    
    ### Automated Tests & Benchmarks
    Run from `/home/lucho/projects/luuchorocha/the-last-frequency`:
    
    1. **Before vs. After Performance Benchmark (Windowed on Real GPU)**:
       - Run baseline capture before applying optimization edits, then run post-optimization comparison after all edits:
       ```sh
       godot --path . --resolution 1280x720 -s res://tools/benchmark_perf.gd -- --presets=low,medium,high
       ```
       Verify improvements across `arrival.tscn` and `main.tscn` (dark & powered):
       - Higher mean FPS & lower p99 frame time (`ms`) across `low`, `medium`, `high`
       - Draw calls reduced (`main.tscn` ~330+ → <40; `arrival.tscn` ~203 → <25)
       - Lower VRAM usage from smaller shadow atlases + VRAM texture compression
    
    2. **Graphics Acceptance Check**:
       ```sh
       godot --headless --path . --fixed-fps 60 -s res://tests/graphics_check.gd
       ```
    
    3. **UX & Physics Regression Check**:
       ```sh
       godot --headless --path . --fixed-fps 60 -s res://tests/ux_regressions_check.gd
       ```
    
    4. **Visual Capture Diff Check (Real GPU)**:
       ```sh
       godot --path . --resolution 1280x720 -s res://tools/capture_graphics.gd
       ```
       Inspect PNG captures across `low`, `medium`, and `high` to confirm intact lighting, shadows, UVs, and atmosphere.
    
    ### Manual Verification
    - Launch `godot --path .` and verify Main Menu → Settings (`Calidad gráfica`, `Resolución 3D`, `Sincronización vertical`, `Mostrar FPS`, `Brillo`) → Intro → `arrival.tscn` → `main.tscn`.
    - Press `F3` in-game and in Pause Menu (`Esc`) to confirm the FPS counter toggles cleanly and persists across restarts.
    - Toggle VSync off/on and verify unlocked FPS response + pause menu sync.
    - Play through Fuse → Radio → Notebook → Tuner (`88.7 MHz`) → Photos → Hidden Button → Panel → Stairs to confirm zero visual seams, zero missing colliders, and smooth camera/frame pacing.
    4:##   godot --headless --path . --fixed-fps 60 -s res://tests/phase1_check.gd
    18:const MAIN_SCENE := "res://scenes/main/main.tscn"
    19:const MENU_SCENE := "res://scenes/menu/main_menu.tscn"
    20:const PLAYER_SCENE := "res://scenes/player/player.tscn"
    21:const RADIO_SCENE := "res://scenes/interactables/radio.tscn"
    23:const SETTINGS_SCRIPT := "res://scripts/settings.gd"
    384:    if fs_cfg.load("user://settings.cfg") != OK or bool(fs_cfg.get_value("video", "fullscreen", false)) != true:
    417:        failures.append("Graphics autoload missing (expected Graphics=\"*res://scripts/graphics/graphics.gd\")")
    438:    elif absf(float(cfg.get_value("video", "brightness", -1.0)) - 1.3) > 0.001:
    439:        failures.append("Brightness not persisted (got %s)" % str(cfg.get_value("video", "brightness", -1.0)))
    465:    if absf(float(cfg.get_value("video", "render_scale", -1.0)) - 0.75) > 0.001:
    466:        failures.append("render_scale not persisted (got %s)" % str(cfg.get_value("video", "render_scale", -1.0)))
    489:    if str(cfg.get_value("video", "quality", "")) != "low":
    490:        failures.append("quality not persisted (got '%s')" % str(cfg.get_value("video", "quality", "")))
    530:    if cfg.load("user://settings.cfg") != OK or bool(cfg.get_value("video", "fullscreen", false)) != true:
    537:    old_cfg.set_value("video", "version", 1)
    538:    old_cfg.set_value("video", "brightness", 1.25)
    539:    old_cfg.set_value("video", "window_size", Vector2i(1600, 900))
    540:    old_cfg.set_value("video", "internal_size", Vector2i(426, 240))
    541:    old_cfg.set_value("video", "fullscreen", false)
    # Godot 4 editor cache (regenerated locally, must not be committed)
    .godot/
    
    # Godot export artifacts
    *.pck
    *.zip
    export_presets.cfg
    
    # Godot Android export-template output (regenerated locally)
    /android/build/
    /android/.build_version
    
    # Android release signing keys
    /android/*.keystore
    /android/*.jks
    dist/**/*
    ✓ • 0ms

## Activity

    • Completed `/root/plan_review_tech`

## Activity

    $ rg -n -i 'regla|grabaci|energía|objetos|solo sonido|imágenes|fenómeno|radio|transmisi|predicc|frecuencia|cambios' STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md | head -87; sed -n '213,328p' STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md; sed -n '560,636p' STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md; ls .github
    1:# LA ÚLTIMA FRECUENCIA
    4:> **Documento de referencia principal para la historia, los personajes y las reglas del misterio.**
    6:> Cualquier persona o agente que escriba diálogos, documentos, grabaciones, escenas, eventos o contenido narrativo para el juego debe consultar este archivo antes de hacerlo.
    10:**Proyecto:** La Última Frecuencia
    19:Este archivo concentra la continuidad narrativa de *La Última Frecuencia*. Su objetivo es evitar contradicciones entre capítulos y servir como contexto permanente para desarrolladores, escritores y agentes de IA que trabajen en el repositorio.
    40:## 1.2. Regla de confidencialidad narrativa
    54:Brian vuelve. La casa está deshabitada. Sus padres no están y no hay una explicación clara de lo sucedido. Los objetos permanecen en su sitio, como si la vida se hubiera interrumpido sin aviso.
    56:La casa está a oscuras. Después de recuperar la corriente con un fusible, una radio escondida en el estudio se enciende y transmite una advertencia:
    60:El receptor está sintonizado en una frecuencia que no corresponde a ninguna emisora conocida. A medida que Brian explora la casa, encuentra indicios de que sus padres investigaban esa señal y de que las transmisiones parecen responder, recordar y hablar desde momentos que no coinciden con el presente.
    66:La mujer que envió el mensaje es, en realidad, la hija de Brian. Brian nunca supo que tenía una hija y nunca llegó a conocerla. Ella murió antes de que pudieran encontrarse. El mensaje que lo llevó de regreso fue emitido por ella mientras todavía vivía y llegó a Brian a través de la anomalía temporal de la frecuencia.
    72:Al regresar a la casa deshabitada de sus padres tras recibir un mensaje de una desconocida, Brian descubre una frecuencia de radio capaz de conectar distintos momentos en el tiempo. Mientras reconstruye una investigación familiar inconclusa, escucha voces que parecen conocerlo y descubre que el verdadero motivo de su regreso es mucho más íntimo de lo que podía imaginar: la persona que lo llamó era su hija fallecida, a quien nunca tuvo la oportunidad de conocer.
    76:*La Última Frecuencia* no es solamente una historia sobre una radio anómala o una casa embrujada. Es una historia sobre el vínculo entre dos personas que debieron conocerse y no pudieron hacerlo.
    78:La frecuencia es el mecanismo del misterio; la relación entre Brian y su hija es su núcleo emocional.
    98:6. En la casa hay una radio sintonizada en una frecuencia que no corresponde a ninguna emisora convencional.
    100:8. Los padres de Brian investigaron la frecuencia y dejaron rastros de esa investigación en la casa.
    101:9. La frecuencia es el eje del misterio y permite comunicaciones de audio entre distintos momentos temporales.
    132:- no hacer que comprenda el fenómeno antes que el jugador;
    153:Mara llegó a conocer la existencia de Brian y, en algún momento de su vida, consiguió información que le permitió investigar la casa de sus abuelos y la frecuencia anómala.
    161:El mensaje inicial utiliza la casa de los padres de Brian como motivo concreto para atraerlo hacia el lugar donde puede encontrar rastros de la frecuencia.
    174:### Regla de revelación
    180:**Rol:** investigadores originales de la frecuencia y responsables de los rastros que Brian encuentra en la casa.
    185:Los padres de Brian descubrieron o investigaron el fenómeno de la frecuencia. Su casa y el equipamiento que instalaron allí constituyen el principal punto de acceso que Brian encontrará.
    190:- las transmisiones pueden responder;
    193:- el fenómeno no está completamente controlado.
    200:- qué sabía cada uno sobre el fenómeno;
    210:# 5. El canal de comunicación: la última frecuencia
    214:La frecuencia no conecta lugares distantes: **conecta momentos distintos**.
    216:Es un fenómeno de comunicación temporal. Permite transmitir y recibir fragmentos de audio entre distintos puntos de una misma continuidad temporal, sin que el emisor y el receptor tengan que estar viviendo el mismo momento.
    218:La radio no está sintonizando una emisora clandestina ni recibiendo necesariamente una transmisión del más allá. Está captando una señal emitida desde otro momento.
    220:## 5.2. Reglas de funcionamiento
    222:Estas reglas constituyen el modelo narrativo de trabajo. Todas las escenas futuras deben respetarlas salvo revisión explícita de la biblia.
    224:### Regla 1 — La casa funciona como punto de anclaje
    226:La casa de los padres de Brian está asociada al fenómeno. Los padres investigaron la señal y montaron equipamiento para detectarla, amplificarla o estabilizarla.
    230:La casa no tiene por qué ser el único punto donde existe el fenómeno, pero es el punto de acceso relevante para esta historia.
    232:### Regla 2 — La transmisión cruza el tiempo
    234:Una señal puede ser emitida en un momento y recibida en otro. El orden en que el jugador escucha las transmisiones no tiene por qué coincidir con el orden en que fueron emitidas.
    238:### Regla 3 — El canal transporta audio
    240:La frecuencia transmite sonido: voces, conversaciones, ruidos y grabaciones.
    242:No permite transportar objetos ni establecer contacto visual. No utilizarla como un portal físico ni como una explicación universal para cualquier fenómeno sobrenatural.
    244:### Regla 4 — La conexión es inestable y parcialmente impredecible
    248:Las transmisiones pueden llegar fragmentadas, mezcladas, con interferencias o fuera de secuencia.
    250:La imprevisibilidad debe tener límites narrativos. No usarla para justificar cualquier contradicción: cada anomalía debe responder a una regla o tener una explicación que pueda descubrirse.
    252:### Regla 5 — Las voces son de personas reales
    254:La frecuencia no inventa voces ni imita personas para asustar al protagonista. Las voces corresponden a personas reales en otros momentos temporales.
    256:Una grabación puede sonar extraña por la degradación de la señal, pero eso no significa que el emisor sea una entidad que suplanta a alguien.
    258:### Regla 6 — Puede existir una transmisión de retorno
    264:### Regla 7 — La anomalía no equivale a viajar en el tiempo
    266:Los personajes no viajan físicamente al pasado ni al futuro. La conexión afecta a la información sonora, no al desplazamiento físico de personas u objetos.
    268:## 5.3. Qué significa que la frecuencia «responda»
    274:no significa necesariamente que la frecuencia tenga conciencia propia.
    278:Evitar convertir la frecuencia en un personaje omnisciente. El misterio surge de la comunicación temporal y de la información incompleta, no de una entidad que sabe todo.
    282:No establecer todavía una cifra exacta de frecuencia, una ecuación física definitiva ni una explicación científica exhaustiva. La historia necesita consistencia interna, no una simulación de física teórica.
    295:2. La investigación se desarrolla en la casa y se instala equipamiento asociado a la frecuencia.
    298:5. Mara investiga o encuentra información sobre la frecuencia y la conexión con la casa.
    304:11. En algún momento de la historia, Brian puede transmitir un mensaje hacia otro punto temporal. La relación exacta entre esa transmisión y los mensajes iniciales debe cerrarse al diseñar el desenlace.
    314:3. Los padres investigaban una frecuencia anómala.
    315:4. La radio recibe voces y mensajes que parecen conocer a Brian.
    316:5. Las transmisiones no siguen el orden temporal normal.
    344:- una transmisión grabada en otro momento;
    349:## 7.3. Tercer misterio: ¿qué es la frecuencia?
    372:- reconocer la misma voz en una transmisión más clara;
    389:| «No es una emisora. Está respondiendo». | Los padres encontraron un fenómeno de radio inexplicable. | Las respuestas pueden provenir de personas que transmiten desde otros momentos, no de una conciencia dentro de la radio. |
    390:| «Si escuchás una voz conocida, no respondas». | Advertencia ante una presencia que puede engañar al jugador. | Responder puede generar una transmisión de retorno y alterar o completar una cadena causal. El motivo exacto debe resolverse en la trama. |
    391:| «La transmisión todavía no ocurrió». | Una anotación absurda o una prueba de que el experimento falló. | El orden de recepción y emisión no coincide. Una transmisión puede recibirse antes de ser emitida desde el punto de vista del receptor. |
    407:Presentar a Brian, la casa y la frecuencia. Instalar la hipótesis de que algo ocurrió con los padres y que ellos investigaban una señal extraña. Cerrar el capítulo con una prueba de que la transmisión conoce a Brian y con el descubrimiento de un acceso oculto.
    425:### 2. La primera transmisión
    427:La radio del estudio se enciende sola.
    433:### 3. El cuaderno y la segunda transmisión
    441:En el pasillo hay una foto familiar y otra de Brian sentado en un banco junto al río. En las dos, alguien dibujó una figura a su lado con tinta azul. Brian recuerda haber estado solo en el banco. Compararlas es opcional. Después de escuchar la transmisión, puede desplazar el marco familiar para descubrir un botón. Al pulsarlo, se abre el panel. La voz conoce a Brian y su casa. El jugador todavía desconoce cómo.
    445:La escalera conduce a un espacio oculto relacionado con el equipamiento de radio de sus padres.
    457:Brian se acerca a la escalera descendente. La radio del estudio vuelve a emitir:
    471:- ¿Quién le habla por la radio?
    484:El terror debe surgir de la incertidumbre, la exploración, la escucha y los cambios sutiles en espacios familiares.
    492:- objetos cotidianos que adquieren un sentido extraño;
    513:No usar ruido de radio aleatorio como decoración cuando pueda confundirse con una pista narrativa.
    532:- Hacer que las transmisiones respondan a eventos que Brian todavía no vivió.
    533:- Usar objetos y documentos de los padres para construir la explicación del canal.
    545:- Convertir a la frecuencia en una entidad malvada con poderes ilimitados.
    546:- Contradecir las reglas temporales para producir un susto o un giro fácil.
    560:- ¿Cómo murió Mara y qué relación, si alguna, tiene su muerte con la frecuencia?
    573:## Reglas temporales
    575:- ¿Qué determina el momento exacto en que se recibe una transmisión?
    607:6. Comprobar que las transmisiones respeten las reglas del canal.
    614:- Registrar la procedencia temporal de cada transmisión en metadatos internos cuando sea útil, pero no mostrarla al jugador.
    618:## Al proponer cambios de historia
    641:**La frecuencia / La Última Frecuencia:** fenómeno de comunicación sonora entre distintos momentos temporales. No es una emisora convencional.
    647:**Transmisión:** fragmento de audio emitido desde un momento y recibido en otro.
    
    La frecuencia no conecta lugares distantes: **conecta momentos distintos**.
    
    Es un fenómeno de comunicación temporal. Permite transmitir y recibir fragmentos de audio entre distintos puntos de una misma continuidad temporal, sin que el emisor y el receptor tengan que estar viviendo el mismo momento.
    
    La radio no está sintonizando una emisora clandestina ni recibiendo necesariamente una transmisión del más allá. Está captando una señal emitida desde otro momento.
    
    ## 5.2. Reglas de funcionamiento
    
    Estas reglas constituyen el modelo narrativo de trabajo. Todas las escenas futuras deben respetarlas salvo revisión explícita de la biblia.
    
    ### Regla 1 — La casa funciona como punto de anclaje
    
    La casa de los padres de Brian está asociada al fenómeno. Los padres investigaron la señal y montaron equipamiento para detectarla, amplificarla o estabilizarla.
    
    El equipo del estudio y el espacio oculto bajo la casa están relacionados con esa investigación.
    
    La casa no tiene por qué ser el único punto donde existe el fenómeno, pero es el punto de acceso relevante para esta historia.
    
    ### Regla 2 — La transmisión cruza el tiempo
    
    Una señal puede ser emitida en un momento y recibida en otro. El orden en que el jugador escucha las transmisiones no tiene por qué coincidir con el orden en que fueron emitidas.
    
    Un mensaje recibido al principio del juego puede haber sido emitido mucho después de los acontecimientos que el jugador está presenciando.
    
    ### Regla 3 — El canal transporta audio
    
    La frecuencia transmite sonido: voces, conversaciones, ruidos y grabaciones.
    
    No permite transportar objetos ni establecer contacto visual. No utilizarla como un portal físico ni como una explicación universal para cualquier fenómeno sobrenatural.
    
    ### Regla 4 — La conexión es inestable y parcialmente impredecible
    
    Los investigadores pueden detectar, sintonizar o influir en la señal, pero no controlan por completo el momento de destino ni la recepción.
    
    Las transmisiones pueden llegar fragmentadas, mezcladas, con interferencias o fuera de secuencia.
    
    La imprevisibilidad debe tener límites narrativos. No usarla para justificar cualquier contradicción: cada anomalía debe responder a una regla o tener una explicación que pueda descubrirse.
    
    ### Regla 5 — Las voces son de personas reales
    
    La frecuencia no inventa voces ni imita personas para asustar al protagonista. Las voces corresponden a personas reales en otros momentos temporales.
    
    Una grabación puede sonar extraña por la degradación de la señal, pero eso no significa que el emisor sea una entidad que suplanta a alguien.
    
    ### Regla 6 — Puede existir una transmisión de retorno
    
    El canal permite que Brian intente transmitir. Una comunicación de retorno puede llegar a otro momento y formar parte de la cadena de acontecimientos que el jugador ya escuchó.
    
    La posibilidad de una comunicación bidireccional no implica que Brian pueda elegir libremente el destino temporal de su mensaje.
    
    ### Regla 7 — La anomalía no equivale a viajar en el tiempo
    
    Los personajes no viajan físicamente al pasado ni al futuro. La conexión afecta a la información sonora, no al desplazamiento físico de personas u objetos.
    
    ## 5.3. Qué significa que la frecuencia «responda»
    
    La frase de los documentos de los padres:
    
    > **«No es una emisora. Está respondiendo.»**
    
    no significa necesariamente que la frecuencia tenga conciencia propia.
    
    Puede significar que los mensajes recibidos son respuestas emitidas por personas en otros momentos, aunque la relación entre pregunta y respuesta no sea evidente para quien escucha.
    
    Evitar convertir la frecuencia en un personaje omnisciente. El misterio surge de la comunicación temporal y de la información incompleta, no de una entidad que sabe todo.
    
    ## 5.4. Límites que protegen el misterio
    
    No establecer todavía una cifra exacta de frecuencia, una ecuación física definitiva ni una explicación científica exhaustiva. La historia necesita consistencia interna, no una simulación de física teórica.
    
    No resolver las limitaciones del canal con excepciones improvisadas. Si una escena necesita una nueva capacidad, primero debe actualizarse esta sección y comprobar cómo afecta a lo ya narrado.
    
    ---
    
    # 6. Cronología narrativa
    
    La cronología debe distinguir el orden real de los acontecimientos del orden en que Brian y el jugador los descubren.
    
    ## 6.1. Orden real: esquema provisional
    
    1. Los padres de Brian descubren o comienzan a investigar una señal anómala.
    2. La investigación se desarrolla en la casa y se instala equipamiento asociado a la frecuencia.
    3. Ocurren acontecimientos relacionados con la anomalía. El destino de los padres todavía no está definido.
    4. Mara nace y, en algún momento posterior, descubre la existencia de Brian. La cronología exacta y las circunstancias están pendientes.
    5. Mara investiga o encuentra información sobre la frecuencia y la conexión con la casa.
    6. Antes de morir, Mara emite un mensaje destinado a Brian.
    7. Mara muere antes de que Brian llegue a conocerla.
    8. Por el comportamiento temporal del canal, el mensaje de Mara llega a Brian en el momento en que comienza el juego.
    9. Brian recibe el mensaje y regresa a la casa de sus padres.
    10. Durante el juego, Brian descubre la investigación y la verdadera naturaleza del contacto.
    11. En algún momento de la historia, Brian puede transmitir un mensaje hacia otro punto temporal. La relación exacta entre esa transmisión y los mensajes iniciales debe cerrarse al diseñar el desenlace.
    
    Esta cronología es intencionalmente incompleta. No inventar fechas ni edades hasta que se definan.
    
    ## 6.2. Orden de descubrimiento del jugador
    
    El jugador debería descubrir la información en este orden general:
    
    1. Una desconocida contactó a Brian y lo hizo volver.
    2. La casa está vacía y algo no encaja.
    3. Los padres investigaban una frecuencia anómala.
    4. La radio recibe voces y mensajes que parecen conocer a Brian.
    5. Las transmisiones no siguen el orden temporal normal.
    6. La señal permite comunicación entre distintos momentos.
    7. Algunas advertencias y mensajes pueden proceder del propio Brian desde otro momento.
    8. La mujer del mensaje original era la hija de Brian.
    9. Mara murió antes de que Brian pudiera conocerla y el contacto fue su intento de llegar hasta él.
    
    No adelantar información de etapas posteriores para acelerar la exposición.
    
    ---
    
    # 7. Misterios, pistas y revelaciones
    
    ## 7.1. Misterio inicial: ¿qué ocurrió en la casa?
    - ¿Cómo murió Mara y qué relación, si alguna, tiene su muerte con la frecuencia?
    - ¿Cómo se llaman los padres de Brian?
    - ¿Qué sabían los padres sobre Mara o sobre la futura comunicación?
    
    ## La casa y la investigación
    
    - ¿Qué acontecimiento concreto hizo que la casa quedara deshabitada?
    - ¿Qué ocurrió con los padres de Brian?
    - ¿La casa es el único punto de anclaje o solo el más estable?
    - ¿Qué hay exactamente debajo de la casa?
    - ¿Cuál fue el último experimento de los padres?
    - ¿Intentaron cerrar el canal, estabilizarlo o comunicarse con alguien?
    
    ## Reglas temporales
    
    - ¿Qué determina el momento exacto en que se recibe una transmisión?
    - ¿Puede alguien elegir el destino temporal o solo influir en él?
    - ¿Qué costo o riesgo tiene transmitir?
    - ¿Por qué algunas señales son claras y otras fragmentarias?
    - ¿La comunicación de retorno permite formar bucles causales?
    - ¿Qué consecuencias concretas tiene responder a una voz?
    
    ## Desenlace
    
    - ¿Cómo confirma Brian la identidad de Mara?
    - ¿Brian llega a responderle a Mara?
    - ¿Mara llega a escuchar una respuesta de Brian?
    - ¿El mensaje «No deberías haber vuelto» es efectivamente enviado por Brian desde el futuro?
    - ¿Qué significa exactamente «No abras la puerta»?
    - ¿Cómo se resuelve el destino de los padres?
    - ¿El ciclo temporal queda cerrado, se rompe o permanece abierto?
    
    Estas preguntas deben resolverse mediante diseño narrativo deliberado. Hasta entonces, preservar la ambigüedad.
    
    ---
    
    # 13. Orientación para agentes de desarrollo y contenido
    
    Todo agente que trabaje en el repositorio debe seguir estas instrucciones.
    
    ## Antes de crear contenido narrativo
    
    1. Leer este documento completo o, como mínimo, las secciones relacionadas con la tarea.
    2. Identificar si la escena ocurre antes o después de cada revelación.
    3. Determinar qué sabe Brian en ese momento.
    4. Determinar qué sabe el jugador en ese momento.
    5. Comprobar que el diálogo, documento o evento no revele información fuera de tiempo.
    6. Comprobar que las transmisiones respeten las reglas del canal.
    
    ## Al implementar diálogos, documentos y audios
    
    - Separar el texto visible del jugador de los metadatos internos.
    - Usar nombres neutros para voces no identificadas.
    - No incluir el nombre interno de Mara en texto visible antes del final.
    - Registrar la procedencia temporal de cada transmisión en metadatos internos cuando sea útil, pero no mostrarla al jugador.
    - Mantener un registro de qué pistas ya fueron presentadas y qué revelaciones habilitan.
    - Evitar duplicar explicaciones que el entorno ya comunica.
    
    ## Al proponer cambios de historia
    
    Si una tarea requiere cambiar un hecho de esta biblia:
    
    1. Explicar qué contradicción o necesidad motivó el cambio.
    2. Indicar qué escenas, frases, documentos y personajes quedan afectados.
    3. Proponer la actualización de este archivo.
    4. No implementar el cambio como canon de manera silenciosa.
    
    ## Al finalizar una tarea
    
    Informar:
    
    - qué contenido narrativo nuevo se agregó;
    - qué información conoce ahora el jugador;
    - qué información conoce Brian;
    - qué misterios siguen sin resolver;
    - qué secciones de esta biblia deberían actualizarse, si corresponde.
    
    workflows
    ✓ • 0ms

## Activity

    • Completed `/root/plan_review_story`

## Assistant

Two recommendations affect the current story outline. Free tuning would let players skip the notebook, and the basement would move the ending past the stairs. I’ll flag both as proposed changes and spell out how each route preserves the clues players need.

## Activity

    file changes: Completed · 1 changes
    Add: /home/lucho/projects/luuchorocha/the-last-frequency/docs/EPISODE_1_ROADMAP.md
    # The Last Frequency · Episode 1 implementation plan
    
    **Proposed work for versions 0.2–0.6** · Based on the 0.1 prototype at `8a0d033`, reviewed 18 December 2026. Contains story spoilers. Checkboxes track future work.
    
    **First playable goal** — Restore power, find 88.7 MHz by ear or by reading, hear three knocks and breaking glass over the radio, then hear the same sequence in the house. A player with sound muted should recognize the prediction too.
    
    **Episode goal** — In an unassisted first playthrough of roughly 20–30 minutes, players can explain why Brian returned, what his parents investigated and how they know the signal anticipated an event. Keep the woman's identity, the parents' fate and the origin of the warning open. Measure the time before adding more puzzles.
    
    Use the [implementation notes](CHAPTER1_IMPLEMENTATION.md) for current behavior, the [episode checklist](CHAPTER1_PROGRESS.md) for narrative sign-off and playtest evidence, and this document for engineering order. The [story bible](../STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md), [voice guide](../VOICES.md) and [graphics plan](../PERFORMANCE_OPTIMIZATION_PLAN.md) constrain the work.
    
    ## Delivery order
    
    Each ID is a reviewable change or a small sequence of pull requests. Estimates are planning ranges in **person-days** for one developer familiar with Godot, including tests and a first polish pass. They assume existing art tools and available recording talent. Allow separate time for scheduling actors and testers, obtaining devices and revising the game after playtests. Re-estimate after 0.2.
    
    | Milestone | Work and dependencies | Playable result | Estimate |
    |---|---|---|---:|
    | Foundation | F1–F3. F2 and F3 can proceed independently after F1. | Repeatable checks, credible benchmarks, unchanged chapter | 4–7 |
    | 0.2 · Radio | R1–R4 after F3. Record temporary cues while building R1. | Two discovery routes, physical receiver and one complete prediction | 7–12 |
    | 0.3 · House | H1–H4 after R4. Visual work can start after F2. | Inspectable clues, changes on revisits, weather and sound pass | 10–16 |
    | 0.4 · Power and evidence | P1–P3 after H1 and R4. Prototype the circuit puzzle earlier on paper. | Reversible power puzzle, research log, resumable chapter | 7–12 |
    | 0.5 · Basement | B1–B3 after P1. Block out the space once F3 lands. | Walkable finale, father's tape, credits and exit | 8–14 |
    | 0.6 · Controls and release | U1–U4 build on R1. Start device checks at F1 and verify the full route after B3. | Keyboard, gamepad and touch completion, tuned builds | 9–16 |
    
    Total working estimate **45–77 person-days**. The first decision point is the 0.2 playtest. If players miss the connection between the two sounds, adjust the staging before producing the other anomalies. Keep each milestone playable with the existing ending until B3 replaces it.
    
    ## Foundation · Keep a working baseline
    
    ### F1 · Isolate tests and run them on pull requests
    
    - [ ] Add `tools/test.sh` with a configurable Godot executable, explicit suite list, timeouts, nonzero failure status and a separate log for each test. Import the project once in a fresh checkout. Use disposable user data per run, including for captures and benchmarks. On Linux set `XDG_DATA_HOME` before launching Godot. Keep reports outside the disposable directory.
    - [ ] Protect direct tool invocations too. Route settings writes for test and capture modes to a temporary config path before the Settings autoload reads or writes. Cover the resets in [graphics_check.gd](../tests/graphics_check.gd) and [capture_graphics.gd](../tools/capture_graphics.gd). Apply the same isolation to checkpoints in P3. Seed a non-default profile, run tools successfully and interrupt a run, then compare the original files byte for byte.
    - [ ] Add `.github/workflows/game-checks.yml` for pull requests and pushes to main. Pin the tested Godot 4.8 release, use a clean import, run the eight [documented suites](../README.md#validation) and publish failure logs. Run `intro_voice_check` in real time and the other seven at fixed 60 FPS. Fail on script errors even if the process exits successfully. Keep the existing Pages deployment separate.
    - [ ] Audit legacy `phase1_check.gd` separately. Port still-useful controls and persistence cases into current suites. Document obsolete assumptions about the old room and radio. Keep real GPU checks out of headless CI.
    
    **Pass when** a clean checkout passes, a deliberately broken assertion fails the job, and local saves and preferences survive. Record the current unassisted route and a muted run as the gameplay baseline.
    
    ### F2 · Fix measurements before adding effects
    
    - [ ] In [benchmark_perf.gd](../tools/benchmark_perf.gd), split each option at the first equals sign, then parse the key/value pair for `--set`. Validate keys, types and ranges. Report invalid input and stop. Record requested and effective values.
    - [ ] In [graphics.gd](../scripts/graphics/graphics.gd), merge temporary overrides into a fresh preset before applying it to the viewport, environment, lights, probes and post-processing. Keep overrides active for newly added nodes and preset changes during the run. Clear them at teardown. Avoid persisting overrides.
    - [ ] Add a regression test for `--presets=medium --set=positional_shadow_atlas_size=1024 --no=glow`. The parser currently drops the override, and changing the dictionary alone leaves the viewport at 2048. Assert both dictionary and viewport read 1024, glow is off in the scene, and an ordinary Medium run restores 2048 and glow.
    - [ ] Extend the report with actual window and render sizes, adapter, preset, VSync, seed and commit. Add configurable warm-up and sample lengths. Use a deterministic storm and fixed poses for comparisons, plus a separate live-storm run. Repeat three times per preset with at least 600 measured frames per pose for release comparisons. The current 60-frame p99 is just the slowest frame.
    
    **Pass when** a real GPU run produces comparable reports for the connected yard and house before and after power, with overrides verified. Keep CPU/GPU times, p95/p99 frame time, draw calls, VRAM and load time. Rebaseline after the single-level rebuild before adopting historical performance targets.
    
    ### F3 · Split chapter responsibilities incrementally
    
    - [ ] Keep [chapter_one.gd](../scripts/world/chapter_one.gd) as the scene coordinator. Preserve the `ChapterOne` node, `chapter_progression` group, `interact(actor)` contract and public methods used by tools while moving one responsibility at a time. Run the chapter, house and reveal suites after each extraction.
    - [ ] Move assembly and furnishing into a house builder using [house_layout.gd](../scripts/world/house_layout.gd). Return explicit handles to lights, props and moving parts. Batch only immutable surfaces. [StaticMeshBatcher](../scripts/world/mesh_batcher.gd) removes the original meshes.
    - [ ] Introduce per-run chapter state with a single place to apply transitions. Separate permanent discoveries, current circuit power and pending events. Derive the current objective from that state. Retain the existing flags as a compatibility view during migration. Test starting a second game in the same process.
    - [ ] Extract hints and timed sequences from geometry. Let the receiver, inspector and circuit board own their UI. Give one interaction controller responsibility for entering and leaving a close-up, disabling movement, hiding prompts, restoring the camera, cursor and focus, and consuming the closing input once.
    
    **Pass when** the original power-to-stairs route still works, before and after exploring rooms early. Check return to the yard, pause, skipping the radio reveal, cancelling a photo and restarting from the menu. Compare fixed views to catch missing meshes or altered lighting.
    
    ## 0.2 · Investigate the signal
    
    ### R1 · Establish controls, sound and caption ownership
    
    - [ ] Define actions in [project.godot](../project.godot) for tuning left/right, confirming, cancelling, inspecting, rotating, zooming, skipping and pausing. Preserve WASD, arrows, E, F, Shift, Enter, Space and Esc in their current contexts. Replace direct key checks in the tuner and reveal. Make prompts resolve the active binding. U1 and U2 add device mappings.
    - [ ] Add Dialogue, Ambience and Effects audio buses. Route Brian, the phone and clear transmissions to Dialogue, weather and sustained room tones to Ambience, and footsteps, impacts and static to Effects. Keep spatial sources in the world. Give one mixer responsibility for smoothly lowering ambience and effects under speech. Migrate the existing storm attenuation without doubling it.
    - [ ] Give critical lines and story sounds priority over thoughts, incidental sounds and hints. Put timed captions on a separate channel from interaction prompts and short inspection messages. Pause the two 45-second hint timers outside, during pause, speech, reading, the tuner, other close-ups and cinematics. Recheck eligibility before playing queued cues. Stop old sounds and callbacks on scene exit.
    - [ ] Move the movement/look hint to the yard if the player hesitates. Teach flashlight use along the path and show the bound interaction action within reach of the front door. Dismiss learned prompts immediately. Preserve the skipped-intro recap on first entry without overlapping controls.
    
    **Pass when** the first door is discoverable from a stationary start, a close-up never moves the player, Esc closes only the active layer and a radio line cannot lose its caption to a prop or hint.
    
    ### R2 · Build the receiver and station catalog
    
    - [ ] Extend [RadioTransmission](../scripts/interactables/radio_transmission.gd) with an audio clip, caption cues, reception width, dwell time and internal source/payoff notes. Reuse identifier, priority, prerequisites and one-shot behavior. Keep clips and metadata in `resources/transmissions/`. Never expose internal speaker identities or source times in the UI.
    - [ ] Represent the dial as integer tenths from 875 to 900 and convert for display. Use the closest eligible station, then priority and a stable ID to break ties. Smooth the strength curve. A brief dwell on a station starts its clip. Start with 0.4 seconds and tune by playtest. Sweeping through 88.7 must allow reaching the higher stations.
    - [ ] Replace the static panel with a close view of [radio.tscn](../scenes/interactables/radio.tscn). Drive the knob, needle, backlit scale, signal meter, readout and captions from the same dial value. Keep the close-up readable with motion disabled. Support a single step, held input with bounded repeat and pointer dragging. Reopening preserves the last frequency.
    - [ ] In [radio.gd](../scripts/interactables/radio.gd), generate or import a seamless noise loop once. Crossfade static, hum, filtered fragments and clean speech with reception. Keep the existing one-second burst for powering on. Fade on retune, exit and power loss. Stop old clips before starting new ones. Caption audible fragments progressively and provide a visual strength cue throughout.
    
    | Dial reading | Proposed content | Source and purpose |
    |---|---|---|
    | 87.5 MHz | Static and low hum | Teach the weak end of the scale |
    | 87.9 MHz | Distant conversation | Fragment of the parents' experiment, indistinct words |
    | 88.2 MHz | Three knocks followed by breaking glass | Early opportunity to hear the complete prediction |
    | 88.5 MHz | A woman whispers Brian's name | Fragment of the incoming call, same performance |
    | 88.7 MHz | Clear instruction about the family photo | Existing `radio_call.wav`, advances the chapter |
    | 89.1 MHz | Father's recording | Short excerpt of the later tape, with the same room tone |
    | 89.8 MHz | Brian speaks before he says the line | Degraded excerpt from a real later line, recognizable in B3 |
    
    These values describe this receiver's scale. Each voice belongs to a real speaker. Prepare temporary takes of the father and Brian now, then reuse the final B2 recordings for the excerpts.
    
    ### R3 · Make both discovery routes work
    
    - [ ] Propose the free-tuning change in story bible §9 and the [narrative plan](CHAPTER1_NARRATIVE_PLAN.md). The current notebook gives the answer and unlocks the control. Allow tuning after the first warning with study power. Update the interaction handler, `radio_tuning_unlocked`, [transmission requirements](../resources/transmissions/chapter_one_call.tres) and objective selection together.
    - [ ] If Brian reads first, keep the two handwriting samples and matching 03:17 readings. If he tunes first, let him recognize both parents' marks on the receiver's calibration strip. Use a short alternate thought and caption. Never reference a notebook he has not read. After a successful lock, route hints to the photograph regardless of reading order.
    - [ ] Record a successful call once. Allow the player to review its text or tune for optional fragments later. Do not repeat the revelation or revoke access when the notebook is read late. If the power cuts before a required line finishes, make that line available again.
    
    ### R4 · Deliver the prediction in the house
    
    - [ ] Author one recognizable rhythm and one glass break. Reuse the same timing and recordings through a filtered radio mix and later as dry spatial sounds. Track the sequence as `unheard → preview_complete → waiting_for_hall → knocks_played → glass_broken`. Mark each beat only when delivered.
    - [ ] If the player skipped 88.2 or left halfway through it, play the full preview at 88.7 before the photo instruction. Once the required call finishes, arm the real event. On returning through the hall, briefly quiet the storm, play the three knocks at the entrance, then break a visible glass in the kitchen. Leave shards at the source. Give both versions timed, source-specific captions.
    - [ ] Queue the event if speech or inspection is active. If Brian already crossed the trigger, deliver it at the next safe moment on the direct route. Do not require entering the kitchen. Avoid competing thunder, random creaks or a second trigger on backtracking. Give required beats time to finish before the ending.
    
    **0.2 exit test** — Add `radio_check.gd` and `prediction_check.gd`. Send actual input events through the 12 steps from 87.5 to 88.7, sweep past it, reverse, close and reopen. Complete both routes with the prediction heard, missed and interrupted. Verify one photo unlock, one matching sequence, persistent shards, no stale hints, and equivalent information with sound muted. Ask a fresh player what they heard twice before explaining the mechanic.

## Assistant

The first part of the plan now covers the test setup, benchmark fixes, and playable radio sequence. I’ve included a fallback for players who skip 88.2 MHz, so they can still recognize the prediction when it happens in the house.

## Activity

    file changes: Completed · 1 changes
    Update { move_path: None }: /home/lucho/projects/luuchorocha/the-last-frequency/docs/EPISODE_1_ROADMAP.md
    @@ -97 +97,79 @@
     **0.2 exit test** — Add `radio_check.gd` and `prediction_check.gd`. Send actual input events through the 12 steps from 87.5 to 88.7, sweep past it, reverse, close and reopen. Complete both routes with the prediction heard, missed and interrupted. Verify one photo unlock, one matching sequence, persistent shards, no stale hints, and equivalent information with sound muted. Ask a fresh player what they heard twice before explaining the mechanic.
    +
    +## 0.3 · Let players investigate a changing house
    +
    +### H1 · Inspect and return objects
    +
    +- [ ] Evolve [photo_view.tscn](../scenes/interactables/photo_view.tscn) into a reusable inspector with an isolated preview, bounded zoom, rotation, flip, reset, readable transcript and return. Give each item front/back artwork or a preview mesh, captions and optional discovery callbacks. Manipulate the preview so the world object and collider stay put.
    +- [ ] Migrate the family and river photos first. Preserve the blue-ink comparison in either order. After the call, separate flipping the print from confirming *Mover el marco*. Cancel leaves the frame and collision intact. Confirm moves the frame and exposes the button only once.
    +- [ ] Add the photograph backs, a childhood drawing and one familiar mark Brian remembers from the house. Use the mark to suggest where to press. Make this association optional. Add an accessible text equivalent for handwriting and marks. Reuse the inspector for the experiment log, fuse label and tape sleeve.
    +
    +**Pass when** a player can inspect both faces in either order, return, revisit after restoring power and still finish without inspecting the optional objects. Test zoom at both limits, menu interruption, rapid input and leaving the scene mid-inspection.
    +
    +### H2 · Stage environmental clues and revisits
    +
    +Use a small event list keyed by discovery, room entry and visibility. Store event IDs in chapter state. Apply the resulting room state on reload without replaying its sound or animation. Keep one major cue active at a time.
    +
    +| Place and trigger | World change | Implementation and fallback |
    +|---|---|---|
    +| Entry before power | Both sets of keys, calendar with interrupted routine, worn family belongings | Keep existing keys. Add a marked appointment without fixing an unresolved story date. |
    +| Entry after first warning | Clock starts at 03:17, advances briefly, later returns to 03:17 after the signal | Pivot hands around the center. Inspection text follows the actual reading. Keep the clock independent of the patient's reading speed. |
    +| Kitchen on a return visit | Cold meal for two, displaced chair, cup near the edge, later a broken glass | Move the chair once while out of sight and the destination is clear. Move its collider with it. Keep the glass intact until R4. |
    +| Study after tuning | Notes in two hands, worn dial marks and a desk drawer left ajar | Leave a clear approach to the notebook and radio. Keep documents short. |
    +| Hall revisited | A different angle reveals existing blue ink on the photographs | Change light or framing while out of view. Preserve both original prints and the evidence in the inspector. |
    +| Window during a later storm | A fleeting human-shaped shadow in a flash | Use an exterior branch or coat silhouette, visible for one eligible storm beat. Skip entirely when flashes are disabled. |
    +| Optional return to entry | Disconnected phone rings once | Defer until the prediction resolves. Silence it on interaction and suppress it during essential dialogue. |
    +
    +The channel carries audio. Give each visual anomaly a physical explanation and keep it independent of puzzle completion. Check visibility from the active camera, including the inspection and reveal cameras. Defer a change if a player or door occupies the target space.
    +
    +### H3 · Make weather and wear visible
    +
    +- [ ] In [arrival.gd](../scripts/world/arrival.gd), add sparse shallow puddles along the stone path, masked wet roughness on timber and stone, and subtle reflected sky and porch light. Reuse existing probes where supported. Use material highlights on Low. Keep collision and step-surface classification unchanged.
    +- [ ] Drive crown and grass vertex movement from the pause-aware clock in [storm.gd](../scripts/world/storm.gd). Anchor roots, vary phase across the existing MultiMesh instances and share gust intensity with rain. Expand bounds for maximum sway so trees do not pop at the edge of the view.
    +- [ ] Add sparse dust motes inside the flashlight cone. Fade them near walls and in daylight, and stop emission outdoors or when the light is off. Retain the existing beam on Low, use a small particle budget on Medium and combine particles with volumetric fog on High.
    +- [ ] Extend `tools/generate_graphics_assets.py` and shared materials for peeling paint, moisture at window bases, scratches near handles and chipped furniture edges. Use a few reusable wear masks or atlases. Keep normal maps, roughness, UV scale, texture compression and batching intact.
    +- [ ] Build on the kitchen-to-hall light sequence. Animate fixture emission with actual light energy, relay clicks and a short settling period. Keep moonlight independent of breaker state. Provide a steady transition with reduced flashes. P1 will drive the same functions per circuit.
    +
    +### H4 · Place sounds in rooms
    +
    +- [ ] Derive the listener's room from the shared layout. Blend short wood-room, brighter kitchen and longer stone-stair/basement reverbs at thresholds. Route spatial effects through room sends. Keep thoughts and essential speech intelligible.
    +- [ ] Extend the front door's existing rain mix with a low-pass filter and attenuation based on door angle, room separation and distance. Use known openings for interior paths. Test inside, outside and halfway through the doorway. Avoid filtering the same sound twice.
    +- [ ] Add a quiet electrical hum at powered equipment. Schedule a separate floorboard creak from the last room Brian left. Suppress it while the prediction or dialogue is pending. Trigger restrained breathing after a disturbance, then decay to silence. Keep camera motion and breathing audio independently controllable.
    +- [ ] Create a brief deliberate silence before the real knocks and the final return signal. Fade weather, creaks, breathing and hum down and back up, preserving user volume ratios. Restore the mix on pause/resume, cancellation, scene change and checkpoint load.
    +
    +**0.3 exit test** — Add `inspection_check.gd`, extend storm and house checks, and compare fixed captures with each effect toggled. Complete a direct run and a backtracking run. Check for blocked paths, visible furniture jumps, repeated events, clipped captions and stale sounds. Review one headphone run, one speaker run and one muted run. Record real GPU impact per effect.
    +
    +## 0.4 · Restore power, read the evidence and resume
    +
    +### P1 · Make the electrical puzzle reversible
    +
    +- [ ] Keep the spare fuse and kitchen cabinet. Installing the fuse powers the board and its labels. Replace the four decorative slots with three named toggles and a two-circuit meter. Give the board its own clear, readable close-up. A third selection explains capacity and preserves the active pair. Always allow switching a circuit off.
    +- [ ] Separate `fuse_installed`, active circuits and permanent discoveries. For the first repair, guide the player to the Study feed. The first time it becomes live, play the warning and reveal once. After that, losing power closes the tuner safely. Restoring it resumes access without repeating the warning.
    +- [ ] Use the proposed pairings below. Make the choice matter by requiring a switch from Study to Service after discovering the button. Supply a labeled hint at the relay and a power-independent path back to the board. Keep the flashlight, cabinet and front door usable under every combination.
    +
    +| Circuit | What it powers | What remains possible when off |
    +|---|---|---|
    +| A · Casa | Kitchen, entry, hall, porch and the frame's release relay | Walk, read labels, move the frame, find the button |
    +| B · Estudio | Study lighting and receiver | Inspect the desk and review a previously found clue |
    +| C · Servicio | Hidden panel motor, stairs and basement equipment | Return up the stairs and correct the board |
    +
    +**Solution** — A+B supplies comfortable exploration and tuning. B+C permits tuning in a dark house. A+C energizes both halves of the hidden release. A failed button press identifies the missing feed. Latch the opening mechanically once the panel clears. Never close it on Brian. If C is off downstairs, show the route back to the board and leave the tape available for a later attempt.
    +
    +**Test** all eight requested switch masks including rejection of all three, starting from each valid pair. Cut study power before and after tuning. Restore power after an incomplete call. Toggle feeds after opening the panel. Verify no duplicate warnings, trapped player, lost evidence or inaccessible control.
    +
    +### P2 · Turn the notebook into an experiment log
    +
    +- [ ] Create two short entries in distinct handwriting, a failed measurement and a margin correction. Show the corresponding dial scale and repeated 03:17 readings. Let players infer the shared 88.7 mark, with a legible transcript and the current explicit frequency hint as a fallback.
    +- [ ] Distinguish a visit in darkness, recognizing handwriting and actually reading the figures. Use light from the study fixture or a deliberately aimed flashlight for the detailed view. Keep tuning available without reading. Preserve discovery after power changes.
    +- [ ] Update the hint table for missing circuits, an unpowered receiver, the exposed button and an unpowered tape deck. Use knowledge Brian has actually acquired. Reset the next hint only when the relevant objective changes. Repeated toggle presses must not replay completed thoughts.
    +
    +**Pass when** one fresh player deduces the dial from the log, a second finds it by experimentation and both can explain who was investigating. Check large text, muted audio and finding the log before the fuse.
    +
    +### P3 · Save stable checkpoints
    +
    +- [ ] Add a versioned single-slot save under `user://`, separate from settings. Save at safe points after first entry/recap, first warning, successful call with prediction queued, glass break, panel opening and basement arrival. Commit only when a cue, inspection or movement sequence has reached a stable boundary.
    +- [ ] Store a named safe spawn and facing, flashlight, door state, circuit mask, discoveries, dial, heard station IDs, prediction stage, persistent room changes, hint progress and completion. Exclude live nodes, tweens, audio positions and arbitrary player coordinates. Save a pending required event at a restartable boundary. A loaded game must neither skip the next sound nor play an already completed one.
    +- [ ] Write a temporary file, validate it and replace the slot while retaining a last-good backup. Reject impossible combinations and unknown future versions with a readable recovery message. Keep the previous slot until a confirmed new game reaches a valid checkpoint. On completion, mark the run finished and offer a clearly labeled replay option.
    +- [ ] Add *Continuar partida* to [main_menu.gd](../scripts/menu/main_menu.gd) for valid unfinished runs. Rebuild the connected scene, apply state before guidance or triggers start, then enable input. Clear pending intro recap, stale focus and modal locks. Handle backgrounding on Android by preserving the latest stable snapshot.
    +
    +**0.4 exit test** — Add `circuits_check.gd` and `checkpoint_check.gd`. Round-trip every checkpoint in a fresh process, including a pending prediction, a displaced frame and a dark study. Test a truncated file, interrupted write, obsolete version, absent slot, two successive new games and unchanged settings.

## Assistant

The plan now specifies how the circuits, hidden panel, and checkpoints interact. I’ve proposed a mechanical latch so changing the power can’t trap Brian downstairs. The next sections cover the finale, accessible controls, and release checks on desktop and Android.

## Activity

    file changes: Completed · 1 changes
    Update { move_path: None }: /home/lucho/projects/luuchorocha/the-last-frequency/docs/EPISODE_1_ROADMAP.md
    @@ -115,3 +115,3 @@
     | Entry before power | Both sets of keys, calendar with interrupted routine, worn family belongings | Keep existing keys. Add a marked appointment without fixing an unresolved story date. |
    -| Entry after first warning | Clock starts at 03:17, advances briefly, later returns to 03:17 after the signal | Pivot hands around the center. Inspection text follows the actual reading. Keep the clock independent of the patient's reading speed. |
    +| Entry after first warning | Clock starts at 03:17, advances briefly, later returns to 03:17 after the signal | Pivot hands around the center. Inspection text follows the actual reading. Defer changes during inspection. |
     | Kitchen on a return visit | Cold meal for two, displaced chair, cup near the edge, later a broken glass | Move the chair once while out of sight and the destination is clear. Move its collider with it. Keep the glass intact until R4. |
    @@ -175 +175,93 @@
     **0.4 exit test** — Add `circuits_check.gd` and `checkpoint_check.gd`. Round-trip every checkpoint in a fresh process, including a pending prediction, a displaced frame and a dark study. Test a truncated file, interrupted write, obsolete version, absent slot, two successive new games and unchanged settings.
    +
    +## 0.5 · Finish the descent
    +
    +### B1 · Build the basement in the connected level
    +
    +- [ ] Extend the service stairs to a small equipment room. Block out the route with a clear landing, desk, recorder, transmitter, cable runs and return path. Check headroom, slopes, sight lines, interaction reach and shadow leaks before art. Keep the ground shell clear of the descent.
    +- [ ] Update the service end wall, perimeter guards, floor and ceiling, layout bounds, height-aware room detection, fall recovery and footstep surfaces together. The current service floor limit is −0.95 m. Test overlapping floors in X/Z using height so the player cannot recover into a room above.
    +- [ ] Add a separate basement scene instanced into the same level. Batch fixed equipment and leave tape reels, switches, lamps and the indicator dynamic. Connect C to basement lighting and sound. Add capture poses at the stair turn, room entrance and recorder, plus a safe checkpoint before interacting.
    +
    +**Pass when** the player can descend and return twice with recovery guards disabled, then recover safely from a deliberate fall with them enabled. Check there is no shortcut through the yard, overhead slab, closed panel or outer wall.
    +
    +### B2 · Produce the tape and matching fragments
    +
    +- [ ] Draft a short recording in which the father describes a failed attempt to shut the equipment down. Establish what both parents investigated, leave their fate unresolved and avoid explaining the whole phenomenon. Make the tape playable with one clear action and caption each speaker neutrally.
    +- [ ] Prepare a recording list for the father, the interrupted call's continuation, Brian's later line, the alternate direct-tuning thought, power hints and the voice below. The voice guide currently covers Brian and the woman. Choose a distinct authorized voice for the father. Record the full takes first. Derive 87.9, 88.5, 89.1 and 89.8 from the corresponding performances.
    +- [ ] Keep radio degradation in the mix. Follow [VOICES.md](../VOICES.md) for offline mono WAV format, loudness, true peak and import metadata. Record actual cue times, subtitles, asset paths, speaker source and replay policy. Listen against storm, static and silence. Keep all essential text available without spoken audio.
    +
    +### B3 · Move the episode ending downstairs
    +
    +Propose updating story bible §9 and the episode script before changing the ending. Today the stair interaction ends the chapter with a text card. Preserve the existing warning as a transition and move completion to the last transmission.
    +
    +| Beat | Presentation | State and interruption handling |
    +|---|---|---|
    +| Panel opens | Keep «Ya no podemos apagarla» on the panel. | Preserve the note for review. Finish opening before saving. |
    +| Stair landing | Call from below, a pause, then «No deberías haber vuelto» from behind Brian. | Trigger once. Keep the stairs playable and show directional captions. |
    +| Recorder | Player starts the father's tape. Reels turn, meter moves, room goes quiet. | Pause freezes the sequence. Leaving before completion permits replay. |
    +| Original message | Reuse the interrupted phone message and let it finish with «…no me contestes». | Keep this continuation exclusive to the basement, including after skipping the intro. |
    +| Return signal | Illuminate *TRANSMITIENDO*. Play Brian's line over the receiver just before he speaks it in the room. | Use the same take as the 89.8 fragment. Keep the speaker label neutral until the match is audible. |
    +| Cut and credits | Fade after the response, show credits, then offer menu and quit. | Set completion once. Preserve pause and focus. Allow skipping credits without returning to disabled gameplay. |
    +
    +**0.5 exit test** — Extend `house_check.gd`, `chapter_one_check.gd` and `ux_regressions_check.gd`. Test full and skipped introductions, arrival without power, tape interruption, resume before the tape, backtracking, pausing at each beat, credits skip, menu return and a new game. Verify captions against real playback and test with no audio.
    +
    +## 0.6 · Controls, accessibility and release
    +
    +### U1 · Share settings and support keyboard and gamepad
    +
    +- [ ] Reuse one settings panel and binding controller from both main and pause menus. Version the config in [settings.gd](../scripts/settings.gd). Migrate existing version 2 preferences without resetting quality, render scale or VSync. Validate values, show previews and provide per-section resets.
    +- [ ] Expose mouse sensitivity and base FOV in [player_camera.gd](../scripts/player/player_camera.gd). Preserve the current defaults of 0.002 and 75°. Apply sprint offsets relative to the selected FOV. Restore that FOV after the receiver reveal. Add stick sensitivity and dead zone. Use frame-rate-independent right-stick look and preserve analog movement magnitude.
    +- [ ] Add remapping with conflict resolution, cancel, reset and a guaranteed way back to menus. Update the HUD, tutorials, photos, tuner and board when the active device changes. Map left stick to movement, right stick to look, stick press to sprint, face buttons to interact/cancel/flashlight, shoulders to tune or flip, triggers to zoom and Start to pause. Support focus navigation, hot-plug and disconnect while moving.
    +- [ ] Add independent camera bob/roll, camera shake and lightning intensity controls, including zero flashes. Migrate the existing motion-off preference to reduced effects without silently increasing flashes. Apply the setting to storm, power flicker and reveal sequences. Keep cues readable at zero motion.
    +- [ ] Add subtitle size and background opacity previews. Share styles across intro, HUD, receiver, inspector, tape and ending. Repaginate long text at large sizes. Expose Dialogue, Ambience and Effects sliders, with independent mute, sample playback and persisted levels. Include a breathing toggle.
    +
    +**Pass when** new and migrated profiles agree between both menus after restart. Complete the chapter keyboard/mouse-only and controller-only. Verify maximal text at 960×540, 1280×720 and a wide phone aspect ratio, including paused captions and no overlapping prompts.
    +
    +### U2 · Make the APK playable with touch alone
    +
    +- [ ] Add a touch overlay to the player scene. Reserve the left thumb for a radial virtual stick, right-side drag for look, and separate touch targets for sprint, flashlight, contextual interaction and pause. Track touch IDs independently and preserve simultaneous movement, looking and use. Respect safe areas and avoid covering subtitles or the reticle.
    +- [ ] During inspection, replace movement controls with drag rotation, pinch zoom, flip, confirm and return. Give the receiver a draggable knob plus precise ±0.1 MHz buttons. Make circuit toggles, tape controls, skip, credits and menus tappable. Route gestures through R1 actions. Suppress duplicate emulated mouse actions.
    +- [ ] Release all held actions on touch cancellation, focus loss, device changes and backgrounding. Android Back dismisses the current modal or opens pause. On resume, restore focus and the current input layer without a jump in aim. Keep hardware keyboard and controller usable on phones.
    +
    +**Pass when** a tester can go from fresh install to credits using only touch. Hold movement while looking, use the door, retune both ways, cancel the frame, change circuits, suspend during a sequence and return to the menu. Test at least two screen shapes, including a cutout.
    +
    +### U3 · Tune graphics and verify package identity
    +
    +- [ ] Preserve Forward+ and the existing desktop quality profiles. Start Android testing with a first-run battery preset based on Low at 75% scale and a balanced preset based on Medium at 75%. Offer 50% and native scale. Tune rain count, dust, wind and shadow costs on hardware. Preserve explicit player choices. Hide desktop window and fullscreen controls where irrelevant.
    +- [ ] On a representative lower-end and mid-range ARM64 phone, measure a 15-minute loop through yard, powered house, effects and basement. Record frame pacing, heat-related slowdown, memory pressure and readability. Proposed minimum on the lower device is 30 FPS sustained, with p95 near 33.3 ms. Revisit the preset if it fails. Keep clue visibility independent of shadows and particle count.
    +- [ ] Review the Android application ID in [the sample preset](../tools/export_presets.cfg.example). It currently ends in `thelastfrequenct`. Check distribution history before changing it. If unpublished, confirm the intended namespace and correct the typo to `thelastfrequency` in the template and local preset. If already distributed, preserve the existing ID for updates and document the decision.
    +- [ ] [build.sh](../build.sh) preserves local presets. Never overwrite the local signing configuration or commit credentials. Inspect the exported APK's ID, version, architectures and signing status. Test clean installation and upgrade with an existing checkpoint and customized preferences.
    +
    +### U4 · Release verification
    +
    +- [ ] Add the new suites to F1 as each feature lands. Use the existing audio teardown helper in headless scripts. Check live rendering and audio separately. Keep timing-sensitive dialogue tests in real time.
    +- [ ] Run `./build.sh --all --debug`, then release exports on a configured machine with local signing. Launch each exported build from outside the source tree. Check offline assets, menu, intro/skip, save and resume, the final transmission, credits and quit. Record OS, hardware, version and commit for Linux x86-64, Windows x86-64 and Android ARM64.
    +- [ ] Update the README controls, validation commands, shipping features and next milestones. Refresh episode implementation notes, voice inventory, agreed story changes and progress checklist. Align any public landing-page claims with shipped behavior and run `node --test tests/landing_page_check.mjs`. Keep distribution a separate decision.
    +
    +## Verification and handoff
    +
    +### Test matrix
    +
    +Use at least these journeys. Repeat each affected journey after fixing a progression issue. A script that assigns the target frequency directly can test state transitions, but also exercise the actual controls.
    +
    +| Run | Choices and interruptions | Evidence to collect |
    +|---|---|---|
    +| A · First play | Watch intro, read notebook, tune directly, skip optional props | No external help, prediction plays in order, time to credits and hints used |
    +| B · Curious player | Skip intro, examine both photos early, tune before reading, revisit yard | One recap, correct alternate thought, optional clues remain available |
    +| C · Disruptions | Interrupt preview, reverse dial, sprint into hall, pause during knocks, reload | No missing glass, duplicate event, locked camera or stalled objective |
    +| D · Power | Try every pair, cut study power after lock, return upstairs from a dark basement | Open passage stays safe, board reachable, no repeated warning |
    +| E · Accessibility | Mute audio, maximize text, turn off motion and flashes, remap interaction | Every required clue is legible and every prompt matches its action |
    +| F · Devices | Controller disconnect, phone background/resume, fresh install and upgrade | No stuck actions, lost save or keyboard-only screen |
    +| G · Completion | Skip credits, return to menu, restart, play a second time | No inherited flags, voices, pending recap or leftover UI |
    +
    +### Performance and visual review
    +
    +1. Use [graphics_poses.gd](../tools/graphics_poses.gd) and the capture tool with four separate output folders for default, `--powered`, `--arrival` and `--arrival --powered`. Capture flashlight off/on at Low, Medium and High. Add close-ups of the dial, photos, glass, board and basement. Keep seed, storm phase, camera, brightness and resolution fixed for comparisons.
    +2. Compare with the F2 baseline on the same adapter. Investigate a repeatable increase above 5% in median p95 frame time across three runs on unchanged poses. Treat that percentage as a proposed review threshold. Report new locations separately. Inspect dark routes for navigation, wet surfaces for glare and light leaks, and shadows for lost clues.
    +3. If effects exceed the budget, reduce dust, wind detail, reflection updates and decorative lights first. Retest after each change. Keep core reception, captions, interaction feedback and the prediction on every preset.
    +
    +### First-play evidence
    +
    +Observe a baseline run, another after 0.2 and fresh players after 0.5. For the release candidate, aim for five unassisted first plays across input types, including a muted run. Log build, device, route, minutes, first stall, hints, missed clues and any intervention in the [episode checklist](CHAPTER1_PROGRESS.md). Ask afterward what brought Brian back, what his parents were doing, and which event the player recognized. Avoid suggesting answers.
    +
    +**Proposed release criteria** — All required journeys finish, no known progression or save-loss defect remains, and at least four of five first-time testers can explain the investigation and recognize the prediction without coaching. Treat a small sample as design feedback. Review any repeated stall even when most players finish. Record unresolved issues and the next change to test.

## Activity

    $ git status --short; wc -lw docs/EPISODE_1_ROADMAP.md; rg -n '^(#|\*\*)|[;]' docs/EPISODE_1_ROADMAP.md; cat scripts/world/house_layout.gd; cat scenes/interactables/radio.tscn | rg -i 'knob|tuningwindow|scale|dial|needle'; cat tools/export_presets.cfg.example | head -56
     M README.md
    ?? docs/EPISODE_1_ROADMAP.md
      267  6072 docs/EPISODE_1_ROADMAP.md
    1:# The Last Frequency · Episode 1 implementation plan
    3:**Proposed work for versions 0.2–0.6** · Based on the 0.1 prototype at `8a0d033`, reviewed 18 December 2026. Contains story spoilers. Checkboxes track future work.
    5:**First playable goal** — Restore power, find 88.7 MHz by ear or by reading, hear three knocks and breaking glass over the radio, then hear the same sequence in the house. A player with sound muted should recognize the prediction too.
    7:**Episode goal** — In an unassisted first playthrough of roughly 20–30 minutes, players can explain why Brian returned, what his parents investigated and how they know the signal anticipated an event. Keep the woman's identity, the parents' fate and the origin of the warning open. Measure the time before adding more puzzles.
    11:## Delivery order
    26:## Foundation · Keep a working baseline
    28:### F1 · Isolate tests and run them on pull requests
    35:**Pass when** a clean checkout passes, a deliberately broken assertion fails the job, and local saves and preferences survive. Record the current unassisted route and a muted run as the gameplay baseline.
    37:### F2 · Fix measurements before adding effects
    44:**Pass when** a real GPU run produces comparable reports for the connected yard and house before and after power, with overrides verified. Keep CPU/GPU times, p95/p99 frame time, draw calls, VRAM and load time. Rebaseline after the single-level rebuild before adopting historical performance targets.
    46:### F3 · Split chapter responsibilities incrementally
    53:**Pass when** the original power-to-stairs route still works, before and after exploring rooms early. Check return to the yard, pause, skipping the radio reveal, cancelling a photo and restarting from the menu. Compare fixed views to catch missing meshes or altered lighting.
    55:## 0.2 · Investigate the signal
    57:### R1 · Establish controls, sound and caption ownership
    64:**Pass when** the first door is discoverable from a stationary start, a close-up never moves the player, Esc closes only the active layer and a radio line cannot lose its caption to a prop or hint.
    66:### R2 · Build the receiver and station catalog
    85:### R3 · Make both discovery routes work
    91:### R4 · Deliver the prediction in the house
    97:**0.2 exit test** — Add `radio_check.gd` and `prediction_check.gd`. Send actual input events through the 12 steps from 87.5 to 88.7, sweep past it, reverse, close and reopen. Complete both routes with the prediction heard, missed and interrupted. Verify one photo unlock, one matching sequence, persistent shards, no stale hints, and equivalent information with sound muted. Ask a fresh player what they heard twice before explaining the mechanic.
    99:## 0.3 · Let players investigate a changing house
    101:### H1 · Inspect and return objects
    107:**Pass when** a player can inspect both faces in either order, return, revisit after restoring power and still finish without inspecting the optional objects. Test zoom at both limits, menu interruption, rapid input and leaving the scene mid-inspection.
    109:### H2 · Stage environmental clues and revisits
    125:### H3 · Make weather and wear visible
    133:### H4 · Place sounds in rooms
    140:**0.3 exit test** — Add `inspection_check.gd`, extend storm and house checks, and compare fixed captures with each effect toggled. Complete a direct run and a backtracking run. Check for blocked paths, visible furniture jumps, repeated events, clipped captions and stale sounds. Review one headphone run, one speaker run and one muted run. Record real GPU impact per effect.
    142:## 0.4 · Restore power, read the evidence and resume
    144:### P1 · Make the electrical puzzle reversible
    156:**Solution** — A+B supplies comfortable exploration and tuning. B+C permits tuning in a dark house. A+C energizes both halves of the hidden release. A failed button press identifies the missing feed. Latch the opening mechanically once the panel clears. Never close it on Brian. If C is off downstairs, show the route back to the board and leave the tape available for a later attempt.
    158:**Test** all eight requested switch masks including rejection of all three, starting from each valid pair. Cut study power before and after tuning. Restore power after an incomplete call. Toggle feeds after opening the panel. Verify no duplicate warnings, trapped player, lost evidence or inaccessible control.
    160:### P2 · Turn the notebook into an experiment log
    166:**Pass when** one fresh player deduces the dial from the log, a second finds it by experimentation and both can explain who was investigating. Check large text, muted audio and finding the log before the fuse.
    168:### P3 · Save stable checkpoints
    175:**0.4 exit test** — Add `circuits_check.gd` and `checkpoint_check.gd`. Round-trip every checkpoint in a fresh process, including a pending prediction, a displaced frame and a dark study. Test a truncated file, interrupted write, obsolete version, absent slot, two successive new games and unchanged settings.
    177:## 0.5 · Finish the descent
    179:### B1 · Build the basement in the connected level
    185:**Pass when** the player can descend and return twice with recovery guards disabled, then recover safely from a deliberate fall with them enabled. Check there is no shortcut through the yard, overhead slab, closed panel or outer wall.
    187:### B2 · Produce the tape and matching fragments
    193:### B3 · Move the episode ending downstairs
    206:**0.5 exit test** — Extend `house_check.gd`, `chapter_one_check.gd` and `ux_regressions_check.gd`. Test full and skipped introductions, arrival without power, tape interruption, resume before the tape, backtracking, pausing at each beat, credits skip, menu return and a new game. Verify captions against real playback and test with no audio.
    208:## 0.6 · Controls, accessibility and release
    210:### U1 · Share settings and support keyboard and gamepad
    218:**Pass when** new and migrated profiles agree between both menus after restart. Complete the chapter keyboard/mouse-only and controller-only. Verify maximal text at 960×540, 1280×720 and a wide phone aspect ratio, including paused captions and no overlapping prompts.
    220:### U2 · Make the APK playable with touch alone
    226:**Pass when** a tester can go from fresh install to credits using only touch. Hold movement while looking, use the door, retune both ways, cancel the frame, change circuits, suspend during a sequence and return to the menu. Test at least two screen shapes, including a cutout.
    228:### U3 · Tune graphics and verify package identity
    235:### U4 · Release verification
    241:## Verification and handoff
    243:### Test matrix
    257:### Performance and visual review
    263:### First-play evidence
    267:**Proposed release criteria** — All required journeys finish, no known progression or save-loss defect remains, and at least four of five first-time testers can explain the investigation and recognize the prediction without coaching. Treat a small sample as design feedback. Review any repeated stall even when most players finish. Record unresolved issues and the next change to test.
    extends RefCounted
    ## Clear interior footprints (x,z). Shared thresholds belong to the adjoining slab.
    const ENTRY := Rect2(-3,-2.25,6,4.5)
    const HALL := Rect2(1.35,-7.5,1.6,5)
    const KITCHEN := Rect2(-3,-7.5,4.2,5)
    const STUDY := Rect2(-2.05,-11.65,5,4)
    const SERVICE := Rect2(3.2,-7.2,4.5,1.4)
    const THRESHOLD := Rect2(1.65,2.25,1,.25)
    const YARD := Rect2(-6.5,2.5,13,15)
    const HEIGHT := 2.8
    const DOOR := 2.15
    const PORCH := Rect2(-3.25,2.5,6.5,2)
    const PATH := Rect2(DOOR-.83,PORCH.end.y,1.66,17*.75)
    const TABLE := Vector3(-.9,0,-5.3)
    const DESK := Vector3(-.1,0,-10.7)
    const START := Vector3(2.15,0,1.45)
    
    static func inside(p: Vector3) -> bool:
        var q := Vector2(p.x,p.z)
        if SERVICE.grow(.13).has_point(q):
            return p.y >= -.95 and p.y < .5
        for area: Rect2 in [ENTRY,HALL,KITCHEN,STUDY]:
            if area.grow(.13).has_point(q):
                return p.y >= -.15 and p.y < .5
        return false
    
    static func playable(p: Vector3) -> bool:
        if inside(p):
            return true
        var q := Vector2(p.x,p.z)
        return p.y >= -.15 and p.y < .5 and (THRESHOLD.has_point(q) or YARD.has_point(q))
    [sub_resource type="BoxMesh" id="BoxMesh_needle"]
    [sub_resource type="CylinderMesh" id="CylinderMesh_knob_rose"]
    [sub_resource type="CylinderMesh" id="CylinderMesh_knob"]
    [node name="TuningWindow" type="MeshInstance3D" parent="UVCorrection" groups=["no_batch"]]
    [node name="ScaleTick0" type="MeshInstance3D" parent="UVCorrection"]
    [node name="ScaleTick1" type="MeshInstance3D" parent="UVCorrection"]
    [node name="ScaleTick2" type="MeshInstance3D" parent="UVCorrection"]
    [node name="ScaleTick3" type="MeshInstance3D" parent="UVCorrection"]
    [node name="ScaleTick4" type="MeshInstance3D" parent="UVCorrection"]
    [node name="ScaleTick5" type="MeshInstance3D" parent="UVCorrection"]
    [node name="ScaleNeedle" type="MeshInstance3D" parent="UVCorrection" groups=["no_batch"]]
    mesh = SubResource("BoxMesh_needle")
    mesh = SubResource("CylinderMesh_knob_rose")
    [node name="TuningKnob" type="MeshInstance3D" parent="UVCorrection"]
    mesh = SubResource("CylinderMesh_knob")
    mesh = SubResource("CylinderMesh_knob_rose")
    [node name="VolumeKnob" type="MeshInstance3D" parent="UVCorrection"]
    mesh = SubResource("CylinderMesh_knob")
    [preset.0]
    
    name="Linux"
    platform="Linux"
    export_filter="all_resources"
    include_filter=""
    exclude_filter=""
    export_path="dist/the-last-frequency.x86_64"
    
    [preset.0.options]
    
    binary_format/architecture="x86_64"
    binary_format/embed_pck=true
    debug/export_console_wrapper=0
    
    [preset.1]
    
    name="Windows Desktop"
    platform="Windows Desktop"
    export_filter="all_resources"
    include_filter=""
    exclude_filter=""
    export_path="dist/the-last-frequency.exe"
    
    [preset.1.options]
    
    binary_format/architecture="x86_64"
    binary_format/embed_pck=true
    debug/export_console_wrapper=0
    application/icon="uid://ciddj40orr8n3"
    
    [preset.2]
    
    name="Android"
    platform="Android"
    export_filter="all_resources"
    include_filter=""
    exclude_filter=""
    export_path="dist/the-last-frequency.apk"
    
    [preset.2.options]
    
    gradle_build/use_gradle_build=true
    gradle_build/export_format=0
    architectures/armeabi-v7a=false
    architectures/arm64-v8a=true
    architectures/x86=false
    architectures/x86_64=false
    package/unique_name="com.luchorocha.thelastfrequenct"
    package/name="La Última Frecuencia"
    package/signed=true
    launcher_icons/main_192x192="uid://ciddj40orr8n3"
    ✓ • 0ms

## Activity

    $ cat scripts/world/uv_box_auto.gd; cat scripts/world/mesh_batcher.gd; head -20 docs/CHAPTER1_PROGRESS.md; head -30 docs/EPISODE_1_ROADMAP.md; cat scripts/player/player_controller.gd | tail -39
    extends Node3D
    ## Replaces BoxMesh visuals on direct children with metre-UV boxes at runtime.
    ## Collision shapes are untouched; this only fixes texture density/stretching.
    
    @export var batch_static_children: bool = true
    
    func _ready() -> void:
        for child in get_children():
            var mesh_instance := child as MeshInstance3D
            if mesh_instance == null:
                continue
            var box := mesh_instance.mesh as BoxMesh
            if box == null:
                continue
            mesh_instance.mesh = UVMeshFactory.make_box(box.size)
        for child in get_children():
            var mesh_instance := child as MeshInstance3D
            if mesh_instance == null or mesh_instance.mesh == null:
                continue
            var bounds := mesh_instance.mesh.get_aabb().size * mesh_instance.scale.abs()
            if minf(bounds.x, minf(bounds.y, bounds.z)) <= 0.05:
                mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        if not batch_static_children:
            return
        var static_meshes: Array[MeshInstance3D] = []
        for child in get_children():
            var mesh_instance := child as MeshInstance3D
            if mesh_instance == null or mesh_instance.is_in_group("no_batch") or mesh_instance.get_meta("no_batch", false):
                continue
            static_meshes.append(mesh_instance)
        StaticMeshBatcher.batch_meshes(self, static_meshes)
    class_name StaticMeshBatcher
    extends RefCounted
    ## Combines static mesh surfaces by material and shadow mode while keeping
    ## collision bodies and their shapes in their original scene locations.
    
    static func batch_meshes(parent: Node3D, meshes: Array[MeshInstance3D],
            batch_name: String = "BatchedGeometry") -> Array[MeshInstance3D]:
        var buckets: Dictionary = {}
        var eligible: Array[MeshInstance3D] = []
        for instance in meshes:
            if not is_instance_valid(instance) or instance.mesh == null or not instance.is_inside_tree():
                continue
            var transform := parent.global_transform.affine_inverse() * instance.global_transform
            # SurfaceTool transforms positions, normals and tangents. Keep mirrored
            # geometry untouched because its triangle winding needs explicit reversal.
            if transform.basis.determinant() <= 0.0:
                continue
            eligible.append(instance)
            for surface in instance.mesh.get_surface_count():
                var material := instance.material_override
                if material == null:
                    material = instance.get_surface_override_material(surface)
                if material == null:
                    material = instance.mesh.surface_get_material(surface)
                var cast_shadow := int(instance.cast_shadow)
                var bucket_key := str(cast_shadow)
                var bucket: Dictionary = buckets.get(bucket_key, {})
                if bucket.is_empty():
                    bucket = {"cast_shadow": cast_shadow, "surfaces": {}}
                    buckets[bucket_key] = bucket
                var surface_key := str(material.get_instance_id() if material != null else 0)
                var surfaces: Dictionary = bucket["surfaces"]
                var surface_bucket: Dictionary = surfaces.get(surface_key, {})
                var tool: SurfaceTool
                if surface_bucket.is_empty():
                    tool = SurfaceTool.new()
                    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
                    tool.set_material(material)
                    surface_bucket = {"tool": tool, "material": material}
                    surfaces[surface_key] = surface_bucket
                else:
                    tool = surface_bucket["tool"] as SurfaceTool
                tool.append_from(instance.mesh, surface, transform)
        var result: Array[MeshInstance3D] = []
        var index := 0
        for bucket_key in buckets:
            var bucket: Dictionary = buckets[bucket_key]
            var combined_mesh := ArrayMesh.new()
            for surface_key in bucket["surfaces"]:
                var surface_bucket: Dictionary = bucket["surfaces"][surface_key]
                var tool := surface_bucket["tool"] as SurfaceTool
                var surface_mesh := tool.commit()
                var arrays := surface_mesh.surface_get_arrays(0)
                combined_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
                combined_mesh.surface_set_material(combined_mesh.get_surface_count() - 1,
                        surface_bucket["material"] as Material)
            var combined := MeshInstance3D.new()
            combined.name = "%s_%02d" % [batch_name, index]
            combined.mesh = combined_mesh
            combined.cast_shadow = int(bucket["cast_shadow"]) as GeometryInstance3D.ShadowCastingSetting
            parent.add_child(combined)
            result.append(combined)
            index += 1
        for instance in eligible:
            instance.visible = false
            instance.queue_free()
        return result
    # Episodio 1 — La casa todavía escucha
    
    Seguimiento de las cinco mejoras propuestas para el prototipo. Las casillas reflejan el avance del rediseño. La [implementación actual](CHAPTER1_IMPLEMENTATION.md) ya incluye el fusible, el dial, la foto y el acceso oculto.
    
    ## Progreso general
    
    - [ ] 1. Reescribir y ampliar la progresión narrativa. **En validación.**
    - [ ] 2. Convertir la radio en una herramienta de investigación.
    - [ ] 3. Incorporar inspección de objetos, documentos y puzzles. **En curso.**
    - [ ] 4. Implementar eventos paranormales y cambios ambientales.
    - [ ] 5. Construir la primera habitación del sótano y el nuevo final.
    
    Marcá cada tarea al verificarla. Para cerrar una mejora, completá sus tareas, probá el criterio de cierre y registrá el resultado al final del documento. Después marcá la casilla del resumen.
    
    ## 1. Progresión narrativa
    
    [Plan de trabajo, guion y pruebas](CHAPTER1_NARRATIVE_PLAN.md)
    
    - [x] Revisar los cambios propuestos con la [biblia narrativa](../STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md), especialmente la sintonía libre y el nuevo final. Documentar allí las decisiones aprobadas.
    - [x] Escribir el mensaje interrumpido de la llegada y su continuación en el sótano.
    # The Last Frequency · Episode 1 implementation plan
    
    **Proposed work for versions 0.2–0.6** · Based on the 0.1 prototype at `8a0d033`, reviewed 18 December 2026. Contains story spoilers. Checkboxes track future work.
    
    **First playable goal** — Restore power, find 88.7 MHz by ear or by reading, hear three knocks and breaking glass over the radio, then hear the same sequence in the house. A player with sound muted should recognize the prediction too.
    
    **Episode goal** — In an unassisted first playthrough of roughly 20–30 minutes, players can explain why Brian returned, what his parents investigated and how they know the signal anticipated an event. Keep the woman's identity, the parents' fate and the origin of the warning open. Measure the time before adding more puzzles.
    
    Use the [implementation notes](CHAPTER1_IMPLEMENTATION.md) for current behavior, the [episode checklist](CHAPTER1_PROGRESS.md) for narrative sign-off and playtest evidence, and this document for engineering order. The [story bible](../STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md), [voice guide](../VOICES.md) and [graphics plan](../PERFORMANCE_OPTIMIZATION_PLAN.md) constrain the work.
    
    ## Delivery order
    
    Each ID is a reviewable change or a small sequence of pull requests. Estimates are planning ranges in **person-days** for one developer familiar with Godot, including tests and a first polish pass. They assume existing art tools and available recording talent. Allow separate time for scheduling actors and testers, obtaining devices and revising the game after playtests. Re-estimate after 0.2.
    
    | Milestone | Work and dependencies | Playable result | Estimate |
    |---|---|---|---:|
    | Foundation | F1–F3. F2 and F3 can proceed independently after F1. | Repeatable checks, credible benchmarks, unchanged chapter | 4–7 |
    | 0.2 · Radio | R1–R4 after F3. Record temporary cues while building R1. | Two discovery routes, physical receiver and one complete prediction | 7–12 |
    | 0.3 · House | H1–H4 after R4. Visual work can start after F2. | Inspectable clues, changes on revisits, weather and sound pass | 10–16 |
    | 0.4 · Power and evidence | P1–P3 after H1 and R4. Prototype the circuit puzzle earlier on paper. | Reversible power puzzle, research log, resumable chapter | 7–12 |
    | 0.5 · Basement | B1–B3 after P1. Block out the space once F3 lands. | Walkable finale, father's tape, credits and exit | 8–14 |
    | 0.6 · Controls and release | U1–U4 build on R1. Start device checks at F1 and verify the full route after B3. | Keyboard, gamepad and touch completion, tuned builds | 9–16 |
    
    Total working estimate **45–77 person-days**. The first decision point is the 0.2 playtest. If players miss the connection between the two sounds, adjust the staging before producing the other anomalies. Keep each milestone playable with the existing ending until B3 replaces it.
    
    ## Foundation · Keep a working baseline
    
    ### F1 · Isolate tests and run them on pull requests
    
    - [ ] Add `tools/test.sh` with a configurable Godot executable, explicit suite list, timeouts, nonzero failure status and a separate log for each test. Import the project once in a fresh checkout. Use disposable user data per run, including for captures and benchmarks. On Linux set `XDG_DATA_HOME` before launching Godot. Keep reports outside the disposable directory.
                and event.button_index == MOUSE_BUTTON_LEFT \
                and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
            return
        # Event-driven dispatch: is_action_pressed() ignores key echo events, so a
        # single prolonged key press triggers exactly one interaction.
        if event.is_action_pressed("interact"):
            _try_interact()
    
    func _try_interact() -> void:
        var target := _get_interact_target()
        if target != null:
            target.interact(self)
    
    ## Duck-typed check: any collider exposing interact() qualifies, so the player
    ## never depends on concrete interactable classes.
    func _get_interact_target() -> Node:
        if not interaction_ray.is_colliding():
            return null
        var collider := interaction_ray.get_collider()
        if collider != null and collider.has_method("interact"):
            return collider
        return null
    
    func _update_interaction_prompt() -> void:
        var target := _get_interact_target()
        if target == null:
            _set_interaction_prompt("")
            return
        var label := "Interactuar"
        if "interaction_text" in target:
            label = str(target.get("interaction_text"))
        _set_interaction_prompt(interaction_prompt_prefix + label)
    
    func _set_interaction_prompt(text: String) -> void:
        if text == _last_prompt_text:
            return
        _last_prompt_text = text
        hud.set_interaction_prompt(text)
    ✓ • 0ms

## Assistant

All five milestones are drafted. I’m checking the plan against the original list and the Godot scenes. One detail I caught is that the radio’s tuning knob must stay out of static mesh batching for the player to be able to turn it.

## Activity

    file changes: Completed · 2 changes
    Update { move_path: None }: /home/lucho/projects/luuchorocha/the-last-frequency/docs/CHAPTER1_PROGRESS.md
    @@ -4,2 +4,4 @@
     
    +El [plan de implementación de las versiones 0.2 a 0.6](EPISODE_1_ROADMAP.md) detalla el orden de trabajo, las dependencias y las pruebas de cada entrega. Incluye también rendimiento, accesibilidad, partidas guardadas y controles para Android.
    +
     ## Progreso general
    Update { move_path: None }: /home/lucho/projects/luuchorocha/the-last-frequency/docs/EPISODE_1_ROADMAP.md
    @@ -16,8 +16,8 @@
     |---|---|---|---:|
    -| Foundation | F1–F3. F2 and F3 can proceed independently after F1. | Repeatable checks, credible benchmarks, unchanged chapter | 4–7 |
    -| 0.2 · Radio | R1–R4 after F3. Record temporary cues while building R1. | Two discovery routes, physical receiver and one complete prediction | 7–12 |
    -| 0.3 · House | H1–H4 after R4. Visual work can start after F2. | Inspectable clues, changes on revisits, weather and sound pass | 10–16 |
    -| 0.4 · Power and evidence | P1–P3 after H1 and R4. Prototype the circuit puzzle earlier on paper. | Reversible power puzzle, research log, resumable chapter | 7–12 |
    -| 0.5 · Basement | B1–B3 after P1. Block out the space once F3 lands. | Walkable finale, father's tape, credits and exit | 8–14 |
    -| 0.6 · Controls and release | U1–U4 build on R1. Start device checks at F1 and verify the full route after B3. | Keyboard, gamepad and touch completion, tuned builds | 9–16 |
    +| [Foundation](#foundation) | F1–F3. F2 and F3 can proceed independently after F1. | Repeatable checks, credible benchmarks, unchanged chapter | 4–7 |
    +| [0.2 · Radio](#radio) | R1–R4 after F3. Record temporary cues while building R1. | Two discovery routes, physical receiver and one complete prediction | 7–12 |
    +| [0.3 · House](#house) | H1–H4 after R4. Visual work can start after F2. | Inspectable clues, changes on revisits, weather and sound pass | 10–16 |
    +| [0.4 · Power and evidence](#power) | P1–P3 after H1 and R4. Prototype the circuit puzzle earlier on paper. | Reversible power puzzle, research log, resumable chapter | 7–12 |
    +| [0.5 · Basement](#basement) | B1–B3 after P1. Block out the space once F3 lands. | Walkable finale, father's tape, credits and exit | 8–14 |
    +| [0.6 · Controls and release](#release) | U1–U4 build on R1. Start device checks at F1 and verify the full route after B3. | Keyboard, gamepad and touch completion, tuned builds | 9–16 |
     
    @@ -25,2 +25,4 @@
     
    +<a id="foundation"></a>
    +
     ## Foundation · Keep a working baseline
    @@ -54,2 +56,4 @@
     
    +<a id="radio"></a>
    +
     ## 0.2 · Investigate the signal
    @@ -69,3 +73,3 @@
     - [ ] Represent the dial as integer tenths from 875 to 900 and convert for display. Use the closest eligible station, then priority and a stable ID to break ties. Smooth the strength curve. A brief dwell on a station starts its clip. Start with 0.4 seconds and tune by playtest. Sweeping through 88.7 must allow reaching the higher stations.
    -- [ ] Replace the static panel with a close view of [radio.tscn](../scenes/interactables/radio.tscn). Drive the knob, needle, backlit scale, signal meter, readout and captions from the same dial value. Keep the close-up readable with motion disabled. Support a single step, held input with bounded repeat and pointer dragging. Reopening preserves the last frequency.
    +- [ ] Replace the static panel with a close view of [radio.tscn](../scenes/interactables/radio.tscn). Give `TuningKnob` the same `no_batch` group as `ScaleNeedle` so it survives mesh assembly. Drive both parts, the backlit scale, signal meter, readout and captions from the same dial value. Keep the close-up readable with motion disabled. Support a single step, held input with bounded repeat and pointer dragging. Reopening preserves the last frequency.
     - [ ] In [radio.gd](../scripts/interactables/radio.gd), generate or import a seamless noise loop once. Crossfade static, hum, filtered fragments and clean speech with reception. Keep the existing one-second burst for powering on. Fade on retune, exit and power loss. Stop old clips before starting new ones. Caption audible fragments progressively and provide a visual strength cue throughout.
    @@ -98,2 +102,4 @@
     
    +<a id="house"></a>
    +
     ## 0.3 · Let players investigate a changing house
    @@ -141,2 +147,4 @@
     
    +<a id="power"></a>
    +
     ## 0.4 · Restore power, read the evidence and resume
    @@ -157,3 +165,3 @@
     
    -**Test** all eight requested switch masks including rejection of all three, starting from each valid pair. Cut study power before and after tuning. Restore power after an incomplete call. Toggle feeds after opening the panel. Verify no duplicate warnings, trapped player, lost evidence or inaccessible control.
    +**Test** all eight switch combinations, including rejection of the third active circuit, starting from each valid pair. Cut study power before and after tuning. Restore power after an incomplete call. Toggle feeds after opening the panel. Verify no duplicate warnings, trapped player, lost evidence or inaccessible control.
     
    @@ -169,3 +177,3 @@
     
    -- [ ] Add a versioned single-slot save under `user://`, separate from settings. Save at safe points after first entry/recap, first warning, successful call with prediction queued, glass break, panel opening and basement arrival. Commit only when a cue, inspection or movement sequence has reached a stable boundary.
    +- [ ] Add a versioned single-slot save under `user://`, separate from settings. Save at safe points after first entry/recap, first warning, successful call with prediction queued, completed knocks, glass break, frame displacement and panel opening. Add basement arrival in B1. Commit only when a cue, inspection or movement sequence has reached a stable boundary.
     - [ ] Store a named safe spawn and facing, flashlight, door state, circuit mask, discoveries, dial, heard station IDs, prediction stage, persistent room changes, hint progress and completion. Exclude live nodes, tweens, audio positions and arbitrary player coordinates. Save a pending required event at a restartable boundary. A loaded game must neither skip the next sound nor play an already completed one.
    @@ -176,2 +184,4 @@
     
    +<a id="basement"></a>
    +
     ## 0.5 · Finish the descent
    @@ -207,2 +217,4 @@
     
    +<a id="release"></a>
    +
     ## 0.6 · Controls, accessibility and release

## Activity

    $ git diff --check -- docs; git status --short; python3 - <<'PY'
        from pathlib import Path
        import re
        path = Path('docs/EPISODE_1_ROADMAP.md')
        s = path.read_text()
        assert "EPISODE_1_ROADMAP.md" in path.with_name("CHAPTER1_PROGRESS.md").read_text()
        links = re.findall(r'\]\(([^)]+)\)',s)
        for link in links:
            target,_,anchor = link.partition('#')
            dst = (path.parent/target) if target else path
            assert dst.is_file(), dst
            if anchor:
                body=dst.read_text()
                assert f'id="{anchor}"' in body or f'## {anchor}' in body.lower(), link
        prev=0
        for i,l in enumerate(s.splitlines(),1):
            assert l==l.rstrip(), i
            if l.startswith('|'):
                assert not prev or prev==l.count('|'), i
                prev = l.count('|')
            else:
                prev=0
        ids=re.findall(r'^### (\w\d) ·',s,re.M)
        assert ids == [f'{k}{n+1}' for k,v in dict(F=3,R=4,H=4,P=3,B=3,U=4).items() for n in range(v)]
        costs = re.findall(r'\| (\d+)–(\d+) \|$',s,re.M)
        lo,hi=map(lambda nums:sum(map(int,nums)), zip(*costs))
        assert f'{lo}–{hi} person-days' in s
        print(f'Checked {len(links)} links, {len(ids)} work packages, {len(costs)} estimates ({lo}–{hi} days), tables and whitespace.')
        PY
     M README.md
     M docs/CHAPTER1_PROGRESS.md
    ?? docs/EPISODE_1_ROADMAP.md
    Checked 36 links, 21 work packages, 6 estimates (45–77 days), tables and whitespace.
    ✓ • 0ms

## Assistant

Created the **[Detailed Episode 1 Implementation Plan](docs/EPISODE_1_ROADMAP.md)** covering all the proposed improvements, organized into 21 work packages.

| Phase | Deliverable | Estimated effort |
|---|---|---:|
| Foundation | Architecture, automated testing and benchmark fixes | 4–7 days |
| 0.2 | Interactive radio and predictive transmissions | 7–12 days |
| 0.3 | Environmental horror, object inspection, graphics and audio | 10–16 days |
| 0.4 | Electrical puzzle, research documents and checkpoints | 7–12 days |
| 0.5 | Playable basement and cinematic ending | 8–14 days |
| 0.6 | Accessibility, gamepad, Android controls and release | 9–16 days |
| **Total** | | **45–77 days** |

The plan includes:

- Implementation checklists and dependencies.
- Specific scripts, scenes and assets to modify.
- Narrative continuity requirements.
- Radio frequencies and transmission behavior.
- Performance budgets and optimization strategies.
- Automated tests and manual playtesting scenarios.
- Acceptance criteria for each milestone.

The estimates assume one developer familiar with Godot and exclude external recording and playtesting delays.

I've also linked it from the [existing episode checklist](docs/CHAPTER1_PROGRESS.md). All document links and milestone estimates were validated.

**Recommended starting point:** Foundation, followed by version 0.2. The radio should establish the game's distinctive horror mechanic before expanding the remaining content.

No gameplay code was changed.

## User

/goal complete the 1st phase of the implementation plan, called 'foundation'

## Assistant

I’ll work through Foundation F1–F3, starting with test isolation and a baseline, then fix the benchmark and split the chapter code. I’ll keep the existing README edit intact and verify the playable route after each extraction.

## Activity

    $ git status --short --branch; git log -3 --oneline; cat docs/EPISODE_1_ROADMAP.md | head -58; ls -la .github/workflows; cat scripts/settings.gd; echo "DISPLAY=$DISPLAY WAYLAND=$WAYLAND_DISPLAY"; which godot; ls /dev/dri; df -h .
    ## main...origin/main [ahead 1]
     M README.md
     M docs/CHAPTER1_PROGRESS.md
    ?? docs/EPISODE_1_ROADMAP.md
    8a0d033 Add build script
    8f31b79 Add ambient sounds and foot steps
    2f574ec Wait for Godot's audio mixer before ending fixed-FPS tests
    # The Last Frequency · Episode 1 implementation plan
    
    **Proposed work for versions 0.2–0.6** · Based on the 0.1 prototype at `8a0d033`, reviewed 18 December 2026. Contains story spoilers. Checkboxes track future work.
    
    **First playable goal** — Restore power, find 88.7 MHz by ear or by reading, hear three knocks and breaking glass over the radio, then hear the same sequence in the house. A player with sound muted should recognize the prediction too.
    
    **Episode goal** — In an unassisted first playthrough of roughly 20–30 minutes, players can explain why Brian returned, what his parents investigated and how they know the signal anticipated an event. Keep the woman's identity, the parents' fate and the origin of the warning open. Measure the time before adding more puzzles.
    
    Use the [implementation notes](CHAPTER1_IMPLEMENTATION.md) for current behavior, the [episode checklist](CHAPTER1_PROGRESS.md) for narrative sign-off and playtest evidence, and this document for engineering order. The [story bible](../STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md), [voice guide](../VOICES.md) and [graphics plan](../PERFORMANCE_OPTIMIZATION_PLAN.md) constrain the work.
    
    ## Delivery order
    
    Each ID is a reviewable change or a small sequence of pull requests. Estimates are planning ranges in **person-days** for one developer familiar with Godot, including tests and a first polish pass. They assume existing art tools and available recording talent. Allow separate time for scheduling actors and testers, obtaining devices and revising the game after playtests. Re-estimate after 0.2.
    
    | Milestone | Work and dependencies | Playable result | Estimate |
    |---|---|---|---:|
    | [Foundation](#foundation) | F1–F3. F2 and F3 can proceed independently after F1. | Repeatable checks, credible benchmarks, unchanged chapter | 4–7 |
    | [0.2 · Radio](#radio) | R1–R4 after F3. Record temporary cues while building R1. | Two discovery routes, physical receiver and one complete prediction | 7–12 |
    | [0.3 · House](#house) | H1–H4 after R4. Visual work can start after F2. | Inspectable clues, changes on revisits, weather and sound pass | 10–16 |
    | [0.4 · Power and evidence](#power) | P1–P3 after H1 and R4. Prototype the circuit puzzle earlier on paper. | Reversible power puzzle, research log, resumable chapter | 7–12 |
    | [0.5 · Basement](#basement) | B1–B3 after P1. Block out the space once F3 lands. | Walkable finale, father's tape, credits and exit | 8–14 |
    | [0.6 · Controls and release](#release) | U1–U4 build on R1. Start device checks at F1 and verify the full route after B3. | Keyboard, gamepad and touch completion, tuned builds | 9–16 |
    
    Total working estimate **45–77 person-days**. The first decision point is the 0.2 playtest. If players miss the connection between the two sounds, adjust the staging before producing the other anomalies. Keep each milestone playable with the existing ending until B3 replaces it.
    
    <a id="foundation"></a>
    
    ## Foundation · Keep a working baseline
    
    ### F1 · Isolate tests and run them on pull requests
    
    - [ ] Add `tools/test.sh` with a configurable Godot executable, explicit suite list, timeouts, nonzero failure status and a separate log for each test. Import the project once in a fresh checkout. Use disposable user data per run, including for captures and benchmarks. On Linux set `XDG_DATA_HOME` before launching Godot. Keep reports outside the disposable directory.
    - [ ] Protect direct tool invocations too. Route settings writes for test and capture modes to a temporary config path before the Settings autoload reads or writes. Cover the resets in [graphics_check.gd](../tests/graphics_check.gd) and [capture_graphics.gd](../tools/capture_graphics.gd). Apply the same isolation to checkpoints in P3. Seed a non-default profile, run tools successfully and interrupt a run, then compare the original files byte for byte.
    - [ ] Add `.github/workflows/game-checks.yml` for pull requests and pushes to main. Pin the tested Godot 4.8 release, use a clean import, run the eight [documented suites](../README.md#validation) and publish failure logs. Run `intro_voice_check` in real time and the other seven at fixed 60 FPS. Fail on script errors even if the process exits successfully. Keep the existing Pages deployment separate.
    - [ ] Audit legacy `phase1_check.gd` separately. Port still-useful controls and persistence cases into current suites. Document obsolete assumptions about the old room and radio. Keep real GPU checks out of headless CI.
    
    **Pass when** a clean checkout passes, a deliberately broken assertion fails the job, and local saves and preferences survive. Record the current unassisted route and a muted run as the gameplay baseline.
    
    ### F2 · Fix measurements before adding effects
    
    - [ ] In [benchmark_perf.gd](../tools/benchmark_perf.gd), split each option at the first equals sign, then parse the key/value pair for `--set`. Validate keys, types and ranges. Report invalid input and stop. Record requested and effective values.
    - [ ] In [graphics.gd](../scripts/graphics/graphics.gd), merge temporary overrides into a fresh preset before applying it to the viewport, environment, lights, probes and post-processing. Keep overrides active for newly added nodes and preset changes during the run. Clear them at teardown. Avoid persisting overrides.
    - [ ] Add a regression test for `--presets=medium --set=positional_shadow_atlas_size=1024 --no=glow`. The parser currently drops the override, and changing the dictionary alone leaves the viewport at 2048. Assert both dictionary and viewport read 1024, glow is off in the scene, and an ordinary Medium run restores 2048 and glow.
    - [ ] Extend the report with actual window and render sizes, adapter, preset, VSync, seed and commit. Add configurable warm-up and sample lengths. Use a deterministic storm and fixed poses for comparisons, plus a separate live-storm run. Repeat three times per preset with at least 600 measured frames per pose for release comparisons. The current 60-frame p99 is just the slowest frame.
    
    **Pass when** a real GPU run produces comparable reports for the connected yard and house before and after power, with overrides verified. Keep CPU/GPU times, p95/p99 frame time, draw calls, VRAM and load time. Rebaseline after the single-level rebuild before adopting historical performance targets.
    
    ### F3 · Split chapter responsibilities incrementally
    
    - [ ] Keep [chapter_one.gd](../scripts/world/chapter_one.gd) as the scene coordinator. Preserve the `ChapterOne` node, `chapter_progression` group, `interact(actor)` contract and public methods used by tools while moving one responsibility at a time. Run the chapter, house and reveal suites after each extraction.
    - [ ] Move assembly and furnishing into a house builder using [house_layout.gd](../scripts/world/house_layout.gd). Return explicit handles to lights, props and moving parts. Batch only immutable surfaces. [StaticMeshBatcher](../scripts/world/mesh_batcher.gd) removes the original meshes.
    - [ ] Introduce per-run chapter state with a single place to apply transitions. Separate permanent discoveries, current circuit power and pending events. Derive the current objective from that state. Retain the existing flags as a compatibility view during migration. Test starting a second game in the same process.
    - [ ] Extract hints and timed sequences from geometry. Let the receiver, inspector and circuit board own their UI. Give one interaction controller responsibility for entering and leaving a close-up, disabling movement, hiding prompts, restoring the camera, cursor and focus, and consuming the closing input once.
    
    **Pass when** the original power-to-stairs route still works, before and after exploring rooms early. Check return to the yard, pause, skipping the radio reveal, cancelling a photo and restarting from the menu. Compare fixed views to catch missing meshes or altered lighting.
    
    <a id="radio"></a>
    
    total 12
    drwxrwxr-x 2 lucho lucho 4096 Dec 17 11:04 .
    drwxrwxr-x 3 lucho lucho 4096 Dec 17 11:04 ..
    -rw-rw-r-- 1 lucho lucho 1755 Dec 17 17:59 pages.yml
    extends Node
    ## Global game settings autoload: brightness, window resolution, 3D render
    ## scale, graphics quality and fullscreen. Persisted to user://settings.cfg
    ## so choices survive between runs. Display-mode settings are applied here;
    ## the Graphics autoload listens for `changed` and applies rendering quality,
    ## brightness and viewport settings. Also owns the F11 fullscreen and F3 FPS hotkeys.
    
    signal changed
    
    const CONFIG_PATH := "user://settings.cfg"
    const SECTION := "video"
    const CONFIG_VERSION := 2
    const BRIGHTNESS_MIN := 0.5
    const BRIGHTNESS_MAX := 1.5
    
    const DEFAULT_BRIGHTNESS := 1.0
    const DEFAULT_WINDOW_SIZE := Vector2i(1280, 720)
    const DEFAULT_RENDER_SCALE := 1.0
    const DEFAULT_QUALITY := "medium"
    const DEFAULT_FULLSCREEN := false
    const DEFAULT_VSYNC := true
    const DEFAULT_SHOW_FPS := false
    
    ## Preset OS window resolutions offered in the configuration screen.
    const WINDOW_SIZES: Array[Vector2i] = [
        Vector2i(960, 540),
        Vector2i(1280, 720),
        Vector2i(1600, 900),
        Vector2i(1920, 1080),
    ]
    ## Explicit 3D render scales. 1.0 renders 3D at the real window resolution.
    const RENDER_SCALES: Array[float] = [1.0, 0.75, 0.5]
    const RENDER_SCALE_LABELS: Array[String] = ["Nativa (100%)", "75%", "50%"]
    const QUALITY_IDS: Array[String] = ["low", "medium", "high"]
    const QUALITY_LABELS := {
        "low": "Baja",
        "medium": "Media",
        "high": "Alta",
    }
    
    var brightness: float = DEFAULT_BRIGHTNESS
    var window_size: Vector2i = DEFAULT_WINDOW_SIZE
    var render_scale: float = DEFAULT_RENDER_SCALE
    var quality: String = DEFAULT_QUALITY
    var fullscreen: bool = DEFAULT_FULLSCREEN
    var vsync: bool = DEFAULT_VSYNC
    var camera_motion := true
    var show_fps: bool = DEFAULT_SHOW_FPS
    
    func _ready() -> void:
        # F11 must toggle fullscreen even while the pause menu has the tree
        # frozen, so this autoload keeps processing input.
        process_mode = Node.PROCESS_MODE_ALWAYS
        _load()
        _apply_display()
    
    func _unhandled_input(event: InputEvent) -> void:
        # is_action_pressed() ignores key echo events: holding F11 toggles once.
        if event.is_action_pressed("fullscreen"):
            set_fullscreen(not fullscreen)
        elif event.is_action_pressed("toggle_fps"):
            set_show_fps(not show_fps)
    
    func set_brightness(value: float) -> void:
        brightness = clampf(value, BRIGHTNESS_MIN, BRIGHTNESS_MAX)
        _save()
        changed.emit()
    
    func set_window_size(value: Vector2i) -> void:
        if value.x <= 0 or value.y <= 0:
            return
        window_size = value
        _apply_window_size()
        _save()
        changed.emit()
    
    func set_render_scale(value: float) -> void:
        var scale := _sanitize_render_scale(value)
        render_scale = scale
        _save()
        changed.emit()
    
    func set_quality(value: String) -> void:
        quality = _sanitize_quality(value)
        _save()
        changed.emit()
    
    func set_fullscreen(value: bool) -> void:
        fullscreen = value
        _apply_fullscreen()
        _save()
        changed.emit()
    
    func set_vsync(value: bool) -> void:
        vsync = value
        _apply_vsync()
        _save()
        changed.emit()
    
    func set_camera_motion(value: bool) -> void:
        camera_motion = value
        _save()
        changed.emit()
    
    func set_show_fps(value: bool) -> void:
        show_fps = value
        _save()
        changed.emit()
    
    ## Restores every setting to its default and persists the result.
    func reset_to_defaults() -> void:
        brightness = DEFAULT_BRIGHTNESS
        window_size = DEFAULT_WINDOW_SIZE
        render_scale = DEFAULT_RENDER_SCALE
        quality = DEFAULT_QUALITY
        fullscreen = DEFAULT_FULLSCREEN
        vsync = DEFAULT_VSYNC
        camera_motion = true
        show_fps = DEFAULT_SHOW_FPS
        _apply_display()
        _save()
        changed.emit()
    
    ## Reloads persisted settings and reapplies them. Useful after external
    ## configuration changes and for exercising migration paths.
    func reload() -> void:
        _load()
        _apply_display()
        changed.emit()
    
    func _apply_display() -> void:
        _apply_window_size()
        # Mode last: leaving fullscreen must restore the chosen window size.
        _apply_fullscreen()
        _apply_vsync()
    
    func _apply_window_size() -> void:
        DisplayServer.window_set_size(window_size)
    
    func _apply_fullscreen() -> void:
        DisplayServer.window_set_mode(
                DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen
                else DisplayServer.WINDOW_MODE_WINDOWED)
    
    func _apply_vsync() -> void:
        DisplayServer.window_set_vsync_mode(
                DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
    
    func _save() -> void:
        var cfg := ConfigFile.new()
        cfg.set_value(SECTION, "version", CONFIG_VERSION)
        cfg.set_value(SECTION, "brightness", brightness)
        cfg.set_value(SECTION, "window_size", window_size)
        cfg.set_value(SECTION, "render_scale", render_scale)
        cfg.set_value(SECTION, "quality", quality)
        cfg.set_value(SECTION, "fullscreen", fullscreen)
        cfg.set_value(SECTION, "vsync", vsync)
        cfg.set_value(SECTION, "camera_motion", camera_motion)
        cfg.set_value(SECTION, "show_fps", show_fps)
        cfg.save(CONFIG_PATH)
    
    func _load() -> void:
        var cfg := ConfigFile.new()
        if cfg.load(CONFIG_PATH) != OK:
            return
        var version := int(cfg.get_value(SECTION, "version", 0))
        brightness = clampf(
                float(cfg.get_value(SECTION, "brightness", DEFAULT_BRIGHTNESS)),
                BRIGHTNESS_MIN, BRIGHTNESS_MAX)
        var loaded_window: Variant = cfg.get_value(SECTION, "window_size", DEFAULT_WINDOW_SIZE)
        if loaded_window is Vector2i and loaded_window.x > 0 and loaded_window.y > 0:
            window_size = loaded_window
        else:
            window_size = DEFAULT_WINDOW_SIZE
        fullscreen = bool(cfg.get_value(SECTION, "fullscreen", DEFAULT_FULLSCREEN))
        vsync = bool(cfg.get_value(SECTION, "vsync", DEFAULT_VSYNC))
        camera_motion = bool(cfg.get_value(SECTION, "camera_motion", true))
        show_fps = bool(cfg.get_value(SECTION, "show_fps", DEFAULT_SHOW_FPS))
        if version < CONFIG_VERSION or cfg.has_section_key(SECTION, "internal_size"):
            # Version 1 stored a fixed low internal resolution (for example
            # 426x240). Migrate to native rendering; never reuse the old key.
            render_scale = DEFAULT_RENDER_SCALE
            quality = DEFAULT_QUALITY
            _save()
        else:
            render_scale = _sanitize_render_scale(
                    cfg.get_value(SECTION, "render_scale", DEFAULT_RENDER_SCALE))
            quality = _sanitize_quality(
                    str(cfg.get_value(SECTION, "quality", DEFAULT_QUALITY)))
    
    func _sanitize_render_scale(value: Variant) -> float:
        var candidate := float(value)
        for supported: float in RENDER_SCALES:
            if absf(candidate - supported) < 0.001:
                return supported
        return DEFAULT_RENDER_SCALE
    
    func _sanitize_quality(value: String) -> String:
        return value if QUALITY_IDS.has(value) else DEFAULT_QUALITY
    DISPLAY=:0 WAYLAND=wayland-0
    /home/lucho/.local/bin/godot
    ls: no se puede acceder a '/dev/dri': No existe el archivo o directorio
    Filesystem      Size  Used Avail Use% Mounted on
    /dev/nvme0n1p5  366G  276G   74G  79% /home/lucho/projects/luuchorocha/the-last-frequency
    ✓ • 0ms

## Activity

    • Started `/root/f1`

## Activity

    • Started `/root/f2`

## Activity

    $ mktemp -d /tmp/tlf-foundation.XXXXXXXX; rg 'chapter\.|\bChapterOne\b|modal_interaction|chapter_progression' tests scripts tools --glob '*.gd' | grep -v 'chapter_one.gd'; cat scripts/world/chapter_prop.gd; cat tests/reveal_check.gd; cat tests/ux_regressions_check.gd
    /tmp/tlf-foundation.HyAwsuDr
    tools/benchmark_perf.gd:        var chapter := scene.get_node_or_null("ChapterOne")
    tools/benchmark_perf.gd:            chapter.call("_set_scene_lighting", state == "powered")
    tools/capture_graphics.gd:    main.get_node("ChapterOne").call("_set_scene_lighting", powered)
    scripts/player/player_camera.gd:    if get_tree().has_group("modal_interaction"):
    scripts/player/player_camera.gd:    var active := not get_tree().has_group("modal_interaction")
    tests/chapter_one_check.gd:        var chapter := scene.get_node("ChapterOne")
    tests/chapter_one_check.gd:            chapter.get_node("Keys").interact(null)
    tests/chapter_one_check.gd:            chapter.get_node("Dinner").interact(null)
    tests/chapter_one_check.gd:            chapter.get_node("Family photographs").interact(null)
    tests/chapter_one_check.gd:            _check(chapter.photo_view.get_node("Print").texture == chapter.FAMILY_PHOTO, "family preview")
    tests/chapter_one_check.gd:            chapter.get_node("Brian photograph").interact(null)
    tests/chapter_one_check.gd:            _check(chapter.photo_view.get_node("Print").texture == chapter.BRIAN_PHOTO, "river preview")
    tests/chapter_one_check.gd:            _check(chapter.photo_view.get_node("Caption").text.contains("tinta"), "matching drawings")
    tests/chapter_one_check.gd:            chapter.get_node("Research notebook").interact(null)
    tests/chapter_one_check.gd:            _check(not chapter.flags.photographs_examined and not chapter.flags.research_note_read, "early exploration")
    tests/chapter_one_check.gd:            chapter._process(90)
    tests/chapter_one_check.gd:            _check(chapter.hint_level == 0, "reading suppressed hints")
    tests/chapter_one_check.gd:        chapter.get_node("Fuse box").interact(null)
    tests/chapter_one_check.gd:        _check(not chapter.flags.power_restored, "missing fuse")
    tests/chapter_one_check.gd:        chapter.hint_elapsed = 44.9
    tests/chapter_one_check.gd:        _check(chapter.hint_level == 0, "pause suspended hints")
    tests/chapter_one_check.gd:        _check(chapter.hint_level == 1 and hud.active_message_text.contains("repuesto"), "first hint")
    tests/chapter_one_check.gd:            chapter._process(45.0)
    tests/chapter_one_check.gd:            _check(chapter.hint_level == 2 and hud.active_message_text.contains("escritorio"), "second hint")
    tests/chapter_one_check.gd:            chapter._process(90.0)
    tests/chapter_one_check.gd:        chapter.get_node("Spare fuse").interact(null)
    tests/chapter_one_check.gd:        _check(chapter.hint_objective == "power" and chapter.hint_level == 0, "obsolete hints")
    tests/chapter_one_check.gd:        chapter.get_node("Fuse box").interact(null)
    tests/chapter_one_check.gd:        chapter.get_node("Research notebook").interact(null)
    tests/chapter_one_check.gd:        chapter.on_hidden_radio_interacted()
    tests/chapter_one_check.gd:        _check(chapter.radio_open, "tuner unlocked")
    tests/chapter_one_check.gd:        chapter.tuned_frequency = 88.7
    tests/chapter_one_check.gd:        chapter._update_radio_feedback()
    tests/chapter_one_check.gd:        _check(chapter.hidden_radio.voice_player.stream.resource_path.ends_with("radio_call.wav"), "second audio")
    tests/chapter_one_check.gd:        chapter.get_node("Hidden panel").interact(null)
    tests/chapter_one_check.gd:        _check(not chapter.flags.hidden_access_revealed, "panel bypass")
    tests/chapter_one_check.gd:        chapter.get_node("Family photographs").interact(null)
    tests/chapter_one_check.gd:        _check(not chapter.flags.hidden_button_found and not paused, "cancel frame")
    tests/chapter_one_check.gd:        chapter.get_node("Family photographs").interact(null)
    tests/chapter_one_check.gd:        _check(chapter.flags.hidden_button_found, "button exposed")
    tests/chapter_one_check.gd:        chapter.get_node("Hidden button").interact(null)
    tests/chapter_one_check.gd:        _check(chapter.flags.hidden_access_revealed and hud.active_message_text.contains("apagarla"), "note at stairs")
    tests/chapter_one_check.gd:        chapter.get_node("Basement stair").interact(null)
    tests/chapter_one_check.gd:        _check(chapter.flags.chapter_completed, "chapter ending")
    tests/storm_check.gd:    var radio: AudioStreamPlayer3D = scene.get_node("ChapterOne").hidden_radio.voice_player
    tests/storm_check.gd:    modal.add_to_group("modal_interaction")
    scripts/player/flashlight.gd:    if get_tree().has_group("modal_interaction"):
    tests/graphics_check.gd:        _expect(main.has_node("ChapterOne/Hall floor") and not room.has_node("CorridorEndWall"), "exit corridor is incomplete")
    tests/graphics_check.gd:    for section in ["Room", "ChapterOne"]:
    scripts/interactables/radio.gd:    get_tree().call_group("chapter_progression", "on_hidden_radio_interacted")
    scripts/interactables/radio.gd:    get_tree().call_group("chapter_progression", "on_first_warning")
    scripts/player/player_controller.gd:    var modal_active := get_tree().has_group("modal_interaction")
    scripts/player/player_controller.gd:    if get_tree().has_group("modal_interaction"):
    tests/house_check.gd:    var chapter := scene.get_node("ChapterOne")
    tests/house_check.gd:    chapter.safeguards = false
    tests/house_check.gd:        var target := chapter.get_node(key) as Node3D
    tests/house_check.gd:    chapter._reveal_hidden_access()
    tests/house_check.gd:    chapter.safeguards = true
    tests/house_check.gd:    if chapter.recoveries != 1 or not Layout.inside(player.position): errors.append("Recovery failed")
    tests/arrival_check.gd:    var chapter := scene.get_node("ChapterOne")
    tests/arrival_check.gd:    _check(not chapter.entered_house and intro.recap_pending and chapter.hint_elapsed == 0,"Premature chapter")
    tests/arrival_check.gd:    chapter.safeguards = false
    tests/arrival_check.gd:    chapter.safeguards = true
    tests/arrival_check.gd:    _check(chapter.entered_house and not intro.recap_pending and player.position.z < 1,"First entry")
    tests/arrival_check.gd:    chapter.handle_prop("fuse_box","","")
    tests/arrival_check.gd:    chapter.handle_prop("fuse_found","","")
    tests/arrival_check.gd:    chapter.handle_prop("fuse_box","","")
    tests/arrival_check.gd:    _check(chapter.flags.first_warning_heard,"Missing radio warning")
    tests/arrival_check.gd:    chapter.handle_prop("research_note_read","","")
    tests/arrival_check.gd:    var elapsed: float = chapter.hint_elapsed
    tests/arrival_check.gd:    _check(chapter.hint_elapsed == elapsed,"Indoor hints advanced in yard")
    tests/arrival_check.gd:    _check(chapter.flags.research_note_read and chapter.flags.power_restored and not flash.visible,"Lost progress")
    tests/arrival_check.gd:    _check(not chapter.has_node("Spare fuse") and scene.get_node("CeilingLamp/Light").visible,"Lost room state")
    tests/arrival_check.gd:    _check(chapter.recoveries == 0 and current_scene == scene,"Recovery or reload crossing threshold")
    tests/arrival_check.gd:    chapter = scene.get_node("ChapterOne")
    tests/arrival_check.gd:    _check(player.position.z < 1 and chapter.entered_house and chapter.recoveries == 0,"Continuous entry")
    tests/ux_regressions_check.gd:    var chapter := main.get_node("ChapterOne")
    tests/ux_regressions_check.gd:    if chapter.get_node_or_null("Phone message") != null: errors.append("duplicate physical intro message prop still exists")
    tests/ux_regressions_check.gd:    if chapter.get_node_or_null("HiddenShortwaveRadio") == null: errors.append("desk radio is missing")
    tests/ux_regressions_check.gd:    if chapter.power_lights.size() < 6: errors.append("chapter rooms are missing practical light sources")
    tests/ux_regressions_check.gd:    for light: OmniLight3D in chapter.power_lights:
    tests/ux_regressions_check.gd:        chapter.flags[key] = true
    tests/ux_regressions_check.gd:    chapter.handle_prop("chapter_completed", "", "")
    tests/ux_regressions_check.gd:    if not paused or not pause.visible or chapter.get_node("ChapterEnding").layer >= pause.layer:
    tests/reveal_check.gd:        var chapter := scene.get_node("ChapterOne")
    tests/reveal_check.gd:        chapter.handle_prop("fuse_found", "", "")
    tests/reveal_check.gd:        chapter.handle_prop("fuse_box", "", "")
    tests/reveal_check.gd:        assert(chapter.flags.first_warning_heard and chapter.reveal.current)
    tests/reveal_check.gd:        assert(has_group("modal_interaction") and not camera.current)
    tests/reveal_check.gd:        var pose: Transform3D = chapter.reveal.transform
    tests/reveal_check.gd:        assert(chapter.reveal.transform == pose)
    tests/reveal_check.gd:        assert(camera.current and not has_group("modal_interaction"))
    tests/reveal_check.gd:        assert(is_equal_approx(chapter.hidden_radio.needle.position.x, .035))
    scripts/world/arrival.gd:## Exterior of the same house as ChapterOne. Coordinates match the entry
    scripts/world/footsteps.gd:            or get_tree().has_group("modal_interaction") or distance < 0.001:
    scripts/world/storm.gd:@onready var chapter = $"../ChapterOne"
    scripts/world/storm.gd:    var quiet: bool = player.thought_voice.playing or chapter.hidden_radio.voice_player.playing \
    scripts/world/storm.gd:            or get_tree().has_group("modal_interaction") or chapter.flags.chapter_completed
    extends StaticBody3D
    ## Small chapter-specific interactable forwarding narrative state to its owner.
    var interaction_text := "Examinar"
    func _ready() -> void:
        interaction_text = str(get_meta("prompt", "Examinar"))
    func interact(_actor: Node3D) -> void:
        var owner_node: Node = get_meta("owner")
        if is_instance_valid(owner_node):
            owner_node.handle_prop(str(get_meta("key", "")), interaction_text, str(get_meta("line", "")))
    extends SceneTree
    
    const AudioTeardown = preload("res://scripts/audio_teardown.gd")
    
    func _initialize() -> void:
        call_deferred("_run")
    
    func _run() -> void:
        create_timer(20).timeout.connect(func(): quit(1))
        var settings := root.get_node("Settings")
        var original: bool = settings.camera_motion
        for skip in [true, false]:
            settings.set_camera_motion(skip)
            settings.reload()
            assert(settings.camera_motion == skip)
            var scene := (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
            root.add_child(scene)
            await physics_frame
            var chapter := scene.get_node("ChapterOne")
            var camera := scene.get_node("Player/CameraPivot/Camera3D")
            var flash := camera.get_node("Flashlight")
            flash.toggle()
            assert(not flash.visible)
            flash.toggle()
            Input.action_press("move_forward")
            Input.action_press("run")
            for frame in 40: await physics_frame
            Input.action_release("run")
            Input.action_release("move_forward")
            assert((camera.fov > 75) == skip and flash.light_energy > 0)
            assert(skip or camera.position == Vector3.ZERO)
            var environment: Environment = scene.get_node("WorldEnvironment").environment
            assert(environment.ambient_light_energy > 0 and environment.ambient_light_energy < .18)
            chapter.handle_prop("fuse_found", "", "")
            chapter.handle_prop("fuse_box", "", "")
            await create_timer(1.25).timeout
            assert(chapter.flags.first_warning_heard and chapter.reveal.current)
            assert(has_group("modal_interaction") and not camera.current)
            assert(is_equal_approx(environment.ambient_light_energy, .18))
            paused = true
            var pose: Transform3D = chapter.reveal.transform
            await create_timer(.2).timeout
            assert(chapter.reveal.transform == pose)
            paused = false
            if skip:
                var key := InputEventKey.new()
                key.keycode = KEY_SPACE
                key.pressed = true
                root.push_input(key)
            else:
                await create_timer(2.0).timeout
            await process_frame
            assert(camera.current and not has_group("modal_interaction"))
            assert(is_equal_approx(chapter.hidden_radio.needle.position.x, .035))
            scene.queue_free()
            await process_frame
        settings.set_camera_motion(original)
        if not await AudioTeardown.drain(self):
            quit(1)
            return
        print("[reveal] PASS")
        quit()
    extends SceneTree
    
    ## Checks the first-scene props, spawn height, and pause/resume regression.
    ## Run: godot --headless --path . -s res://tests/ux_regressions_check.gd
    
    const AudioTeardown = preload("res://scripts/audio_teardown.gd")
    const MAIN := "res://scenes/main/main.tscn"
    var errors: Array[String] = []
    
    func _initialize() -> void:
        var packed := load(MAIN) as PackedScene
        if packed == null:
            push_error("Could not load main scene")
            quit(1)
            return
        var main := packed.instantiate()
        root.add_child(main)
        current_scene = main
        await process_frame
        var player := main.get_node("Player") as CharacterBody3D
        var chapter := main.get_node("ChapterOne")
        var pause := main.get_node("PauseMenu")
        var room := main.get_node("Room")
        await physics_frame
        if not is_zero_approx(player.position.y): errors.append("player spawn origin is not aligned to floor y=0")
        if chapter.get_node_or_null("Phone message") != null: errors.append("duplicate physical intro message prop still exists")
        if chapter.get_node_or_null("HiddenShortwaveRadio") == null: errors.append("desk radio is missing")
        if room.get_node_or_null("CorridorEndWall") != null: errors.append("corridor extension is blocked by the original end wall")
        if chapter.power_lights.size() < 6: errors.append("chapter rooms are missing practical light sources")
        for light: OmniLight3D in chapter.power_lights:
            if light.light_energy > 0.01: errors.append("chapter practical light was on before the fuse was replaced")
        var flashlight := player.get_node_or_null("CameraPivot/Camera3D/Flashlight") as SpotLight3D
        if flashlight == null or not flashlight.visible: errors.append("flashlight should start on")
        for path in ["CeilingLamp/Light", "LightingRig/WindowFill", "LightingRig/CorridorFill"]:
            var scene_light := main.get_node_or_null(path) as Light3D
            if scene_light != null and scene_light.light_energy > 0.01:
                errors.append("scene light %s was on before the fuse was replaced" % path)
        Input.action_press("move_forward")
        for _frame in range(108): await physics_frame
        Input.action_release("move_forward")
        if player.global_position.z > -3.4: errors.append("player could not walk from the bedroom into the hall")
        Input.action_press("move_forward")
        for _frame in range(20): await physics_frame
        Input.action_release("move_forward")
        Input.action_press("move_left")
        for _frame in range(42): await physics_frame
        Input.action_release("move_left")
        if player.global_position.x > .95: errors.append("player could not enter the kitchen through the west opening")
        var original_position := player.global_position
        player.velocity = Vector3(1.0, 0.0, 0.0)
        pause.open()
        if not paused: errors.append("pause did not freeze the tree")
        if player.velocity != Vector3.ZERO: errors.append("player velocity was not cleared on pause")
        pause.close()
        await process_frame
        if paused: errors.append("continue left the tree paused")
        if pause.visible: errors.append("pause menu stayed visible after continue")
        if not is_instance_valid(main) or not main.is_inside_tree(): errors.append("continue replaced the running scene")
        if player.global_position.distance_to(original_position) > 0.01: errors.append("player position changed across pause/resume")
        var position_after_resume := player.global_position
        Input.action_press("move_backward")
        for _frame in range(20): await physics_frame
        Input.action_release("move_backward")
        if player.global_position.distance_to(position_after_resume) < 0.1: errors.append("player did not regain movement after resume")
        if DisplayServer.get_name() != "headless" and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
            errors.append("mouse was not recaptured on resume")
        if pause.has_node("Panel/Background") or not pause.get_node("Panel/Dim").material is ShaderMaterial:
            errors.append("pause must overlay the gameplay")
        for key in ["power_restored", "research_note_read", "correct_frequency_found", "photographs_examined", "hidden_access_revealed"]:
            chapter.flags[key] = true
        chapter.handle_prop("chapter_completed", "", "")
        await process_frame
        _press_escape()
        await process_frame
        if not paused or not pause.visible or chapter.get_node("ChapterEnding").layer >= pause.layer:
            errors.append("ending obscures pause")
        _press_escape()
        if paused: errors.append("Esc did not resume the ending")
        await create_timer(8.0).timeout
        var menu := pause.get_node("Panel/Center/ContentCenter/Box/MenuButton") as Button
        if not paused or not pause.visible or not menu.has_focus() or pause.continue_button.visible:
            errors.append("chapter end did not offer an exit (paused=%s, visible=%s, focus=%s, finished=%s)" % [paused, pause.visible, menu.has_focus(), pause.chapter_finished])
        _press_escape()
        await process_frame
        if not pause.visible: errors.append("Esc dismissed chapter exit controls")
        menu.pressed.emit()
        await create_timer(1.0).timeout
        if paused or current_scene == null or current_scene.scene_file_path != "res://scenes/menu/main_menu.tscn":
            errors.append("could not return to main menu after chapter end")
        if not await AudioTeardown.drain(self, current_scene):
            errors.append("Audio did not finish")
        if errors.is_empty():
            print("[ux-regressions] RESULT: PASS")
        else:
            for error in errors: push_error("[ux-regressions] " + error)
        quit(0 if errors.is_empty() else 1)
    
    func _press_escape() -> void:
        var event := InputEventKey.new()
        event.keycode = KEY_ESCAPE
        event.pressed = true
        root.push_input(event)
        event.pressed = false
        root.push_input(event)
    ✓ • 0ms

## Activity

    $ head -8 /tmp/tlf-foundation.HyAwsuDr/before-main.log; rg -n '^func|^var|^const|^static|^@onready' scripts/world/chapter_one.gd; cat scripts/world/chapter_prop.gd; sed -n '570,652p' scripts/world/chapter_one.gd; cat scripts/player/player_controller.gd | head -100; ls -al .godot | head -20
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    Vulkan 1.4.354 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics (RADV RENOIR)
    
    [capture] adapter: AMD Radeon Graphics (RADV RENOIR) | renderer: forward_plus
    [capture] low/lamp_desk -> /tmp/tlf-foundation.HyAwsuDr/before-main/low_lamp_desk_off.png  mean=0.246 p05=0.114 p95=0.430  (1280x720)
    [capture] low/lamp_desk -> /tmp/tlf-foundation.HyAwsuDr/before-main/low_lamp_desk_on.png  mean=0.258 p05=0.116 p95=0.464  (1280x720)
    [capture] low/window -> /tmp/tlf-foundation.HyAwsuDr/before-main/low_window_off.png  mean=0.193 p05=0.068 p95=0.322  (1280x720)
    [capture] low/window -> /tmp/tlf-foundation.HyAwsuDr/before-main/low_window_on.png  mean=0.208 p05=0.072 p95=0.337  (1280x720)
    5:const Layout = preload("res://scripts/world/house_layout.gd")
    6:var last_safe := Layout.START
    7:var entered_house := false
    8:var recoveries := 0
    9:const InteractableScript = preload("res://scripts/world/chapter_prop.gd")
    10:const MAT_FLOOR := preload("res://materials/floor_wood.tres")
    11:const MAT_WALL := preload("res://materials/plaster_wall.tres")
    12:const MAT_CEILING := preload("res://materials/ceiling_boards.tres")
    13:const MAT_WOOD := preload("res://materials/furniture_wood.tres")
    14:const MAT_OUTDOOR_WOOD := preload("res://materials/outdoor_timber.tres")
    15:const MAT_METAL := preload("res://materials/painted_metal.tres")
    16:const MAT_BRASS := preload("res://materials/brass.tres")
    17:const MAT_PAPER := preload("res://materials/paper.tres")
    18:const MAT_STONE := preload("res://materials/stone.tres")
    19:const HIDDEN_RADIO_SCENE = preload("res://scenes/interactables/radio.tscn")
    20:const CHAPTER_TRANSMISSION = preload("res://resources/transmissions/chapter_one_call.tres")
    21:const Intro := preload("res://scripts/menu/intro_cinematic.gd")
    22:const THOUGHTS := {
    43:const HINTS := {
    53:var hint_objective := ""
    54:var hint_elapsed := 0.0
    55:var hint_level := 0
    56:const FAMILY_PHOTO := preload("res://assets/photos/family_photo_1.png")
    57:const BRIAN_PHOTO := preload("res://assets/photos/brian_photo_1.png")
    58:const PHOTO_VIEW := preload("res://scenes/interactables/photo_view.tscn")
    59:var photo_view: CanvasLayer
    60:var can_move_frame := false
    61:var saw_brian_photo := false
    62:var saw_photo := false
    63:@onready var player_body: PlayerController = get_parent().get_node("Player")
    64:@onready var hud: PlayerHud = player_body.get_node("UI")
    66:static var _cylinder_cache: Dictionary = {}
    67:static var _sphere_cache: Dictionary = {}
    68:static var _box_mesh_cache: Dictionary = {}
    69:var flags := {"first_warning_heard": false,
    75:var power_lights: Array[OmniLight3D] = []
    76:var bulb_materials := {}
    77:var static_batch_meshes: Array[MeshInstance3D] = []
    78:var _batching_static_visuals := true
    79:var radio_open := false
    80:var tuned_frequency := 87.5
    81:var radio_panel: PanelContainer
    82:var radio_readout: Label
    83:var radio_meter: ProgressBar
    84:var hidden_panel_body: StaticBody3D
    85:var family_photographs_body: StaticBody3D
    86:var family_photographs_collision: CollisionShape3D
    87:var hidden_button_body: StaticBody3D
    88:var hidden_button_collision: CollisionShape3D
    89:var spare_fuse_body: StaticBody3D
    90:var hidden_radio: Radio
    91:var generated_materials: Dictionary = {}
    93:func _ready() -> void:
    121:func _arrival_guidance() -> void:
    127:func _enter_house() -> void:
    131:func _show_initial_guidance() -> void:
    143:func _think(key: String) -> void:
    147:func _objective() -> String:
    158:func _process(delta: float) -> void:
    179:func on_first_warning() -> void:
    191:func _play_first_warning_after_power() -> void:
    199:func on_hidden_radio_interacted() -> void:
    212:func _input(event: InputEvent) -> void:
    238:var safeguards := true
    240:func _physics_process(_delta: float) -> void:
    253:func _wall(n: String, x: float, z: float, w: float, d: float, bottom := 0.0) -> void:
    260:func _slab(n: String, area: Rect2) -> void:
    266:func _doorway(label: String, center: Vector3, axis: Vector3, start: float, end: float) -> void:
    283:func _build_wings() -> void:
    343:func _box_mesh(size: Vector3) -> ArrayMesh:
    349:func _box(n: String, p: Vector3, s: Vector3, material: Material) -> void:
    363:func _add_practical_light(p: Vector3, zone: String) -> void:
    396:func _set_scene_lighting(powered: bool) -> void:
    399:func _light_level(level: float) -> void:
    435:func _set_emission(node: Node, enabled: bool, energy: float) -> void:
    463:func _add_prop(n: String, p: Vector3, prompt: String, message: String, key: String) -> StaticBody3D:
    513:func _build_clock(prop: Node3D) -> void:
    524:func _build_photo(prop: Node3D, texture: Texture2D) -> void:
    538:func _inspect_photo(family: bool) -> void:
    557:func _close_photo(confirm: bool) -> void:
    566:func _build_fuse(prop: Node3D) -> void:
    573:func _build_fuse_box(prop: Node3D) -> void:
    582:func _build_document(prop: Node3D, key: String) -> void:
    600:func _build_hidden_panel(prop: Node3D) -> void:
    618:func _build_hidden_button(prop: Node3D) -> void:
    623:func _add_box_visual(parent: Node, node_name: String, pos: Vector3, size: Vector3,
    631:func _add_cylinder(parent: Node, node_name: String, pos: Vector3, radius: float, height: float,
    641:func _add_sphere(parent: Node, node_name: String, pos: Vector3, radius: float,
    648:func _cylinder_mesh(radius: float, height: float, segments: int) -> CylinderMesh:
    656:func _sphere_mesh(radius: float, height: float, segments: int, rings: int) -> SphereMesh:
    664:func _mat(color: Color, roughness: float = .9, metallic: float = 0.0,
    675:func _build_kitchen_table() -> void:
    688:func _build_kitchen_dressing() -> void:
    745:func _build_study_desk() -> void:
    760:func _build_stairs() -> void:
    790:func handle_prop(key: String, _prompt: String, line: String) -> void:
    842:func _reveal_hidden_access() -> void:
    867:func _reveal_hidden_button() -> void:
    885:func _open_radio() -> void:
    893:func _close_radio() -> void:
    898:func _build_radio_ui() -> void:
    907:func _update_radio_feedback() -> void:
    921:func _transmission_conditions_met() -> bool:
    927:func _play_ending() -> void:
    953:var reveal: Camera3D
    954:var reveal_tween: Tween
    956:func _restore_power() -> void:
    970:func _start_reveal() -> void:
    989:func _finish_reveal() -> void:
    extends StaticBody3D
    ## Small chapter-specific interactable forwarding narrative state to its owner.
    var interaction_text := "Examinar"
    func _ready() -> void:
        interaction_text = str(get_meta("prompt", "Examinar"))
    func interact(_actor: Node3D) -> void:
        var owner_node: Node = get_meta("owner")
        if is_instance_valid(owner_node):
            owner_node.handle_prop(str(get_meta("key", "")), interaction_text, str(get_meta("line", "")))
        _add_box_visual(prop,"PaperWrap",Vector3(0,.02,.005),Vector3(.056,.008,.027),_mat(Color(.68,.58,.4),1.0),Vector3(0,.08,0))
        _add_box_visual(prop,"InkMark",Vector3(0,.025,.005),Vector3(.014,.002,.019),_mat(Color(.24,.18,.12),.95))
    
    func _build_fuse_box(prop: Node3D) -> void:
        _add_box_visual(prop,"Cabinet",Vector3(-.38,0,0),Vector3(.1,.55,.4),MAT_METAL)
        _add_box_visual(prop,"DoorInset",Vector3(-.322,0,0),Vector3(.018,.47,.33),MAT_METAL)
        _add_box_visual(prop,"Label",Vector3(-.309,.13,0),Vector3(.006,.1,.19),MAT_PAPER)
        for i in 4:
            _add_box_visual(prop,"FuseSlot%d"%i,Vector3(-.305,.015,-.105+float(i)*.07),Vector3(.008,.05,.042),_mat(Color(.12,.14,.13),.75,.2))
            _add_sphere(prop,"Fastener%d"%i,Vector3(-.302,-.22 if i<2 else .22,-.14 if i%2==0 else .14),.5,Color(.62,.5,.31),Vector3(.01,.014,.014))
        _add_box_visual(prop,"Handle",Vector3(-.29,-.1,.125),Vector3(.018,.11,.035),MAT_BRASS,Vector3(0,0,-.14))
    
    func _build_document(prop: Node3D, key: String) -> void:
        var paper: Material = MAT_PAPER
        var ink := _mat(Color(.19,.16,.12),.96)
        if key=="research_note":
            _add_box_visual(prop,"BackCover",Vector3(0,-.012,0),Vector3(.43,.014,.34),MAT_WOOD)
            _add_box_visual(prop,"LeftPage",Vector3(-.105,.001,0),Vector3(.205,.009,.32),paper,Vector3(-.02,0,.025))
            _add_box_visual(prop,"RightPage",Vector3(.105,.001,0),Vector3(.205,.009,.32),paper,Vector3(.015,0,-.018))
            _add_box_visual(prop,"Spine",Vector3(0,.008,0),Vector3(.025,.014,.34),MAT_WOOD)
            for row in 5:
                _add_box_visual(prop,"LeftWriting%d"%row,Vector3(-.11,.008,-.105+float(row)*.047),Vector3(.14,.002,.004),ink,Vector3(0,0,.035))
                _add_box_visual(prop,"RightWriting%d"%row,Vector3(.105,.008,-.105+float(row)*.047),Vector3(.145,.002,.004),ink,Vector3(0,0,-.025))
            _add_box_visual(prop,"FrequencyCircle",Vector3(.11,.01,-.055),Vector3(.05,.002,.028),_mat(Color(.47,.2,.12),.9),Vector3(0,0,.1))
        else:
            _add_box_visual(prop,"LooseNote",Vector3(0,0,0),Vector3(.29,.01,.25),paper,Vector3(0,0,-.035))
            for row in 4:
                _add_box_visual(prop,"Handwriting%d"%row,Vector3(-.01,.008,-.065+float(row)*.04),Vector3(.19 if row%2==0 else .14,.002,.005),ink,Vector3(0,0,-.05))
            _add_box_visual(prop,"RedUnderline",Vector3(.015,.01,.036),Vector3(.13,.002,.004),_mat(Color(.4,.17,.12),.9),Vector3(0,0,.04))
    
    func _build_hidden_panel(prop: Node3D) -> void:
        var occluder := OccluderInstance3D.new()
        var box_occluder := BoxOccluder3D.new()
        box_occluder.size=Vector3(.25,2.1,1.4)
        occluder.occluder=box_occluder
        prop.add_child(occluder)
        var visuals := Node3D.new(); visuals.scale=Vector3(.59,1,2.0/3.0); visuals.name="PanelVisuals"; prop.add_child(visuals)
        _add_box_visual(visuals,"PanelCore",Vector3.ZERO,Vector3(.35,2.1,2.1),MAT_OUTDOOR_WOOD)
        for plank in 5:
            _add_box_visual(visuals,"PanelBoard%d"%plank,Vector3(-.185,-.82+float(plank)*.41,0),Vector3(.018,.39,2.0),MAT_OUTDOOR_WOOD)
        for side in [-1,1]:
            _add_box_visual(visuals,"PanelStile%d"%side,Vector3(-.2,0,float(side)*1.0),Vector3(.035,2.05,.07),MAT_OUTDOOR_WOOD)
        for rail in [-1,1]:
            _add_box_visual(visuals,"PanelRail%d"%rail,Vector3(-.2,float(rail)*.99,0),Vector3(.035,.07,2.1),MAT_OUTDOOR_WOOD)
        for row in 5:
            for side in [-1,1]:
                _add_box_visual(visuals,"Nail%d_%d"%[row,side],Vector3(-.222,-.7+float(row)*.35,float(side)*.84),Vector3(.008,.018,.012),_mat(Color(.09,.09,.08),.7,.5))
    
    func _build_hidden_button(prop: Node3D) -> void:
        _add_box_visual(prop,"ButtonPlate",Vector3.ZERO,Vector3(.025,.16,.16),_mat(Color(.12,.11,.1),.78,.25))
        _add_box_visual(prop,"ButtonCap",Vector3(-.022,0,0),Vector3(.03,.065,.065),_mat(Color(.52,.12,.07),.52,.35))
        _add_sphere(prop,"ButtonIndicator",Vector3(-.04,.045,0),.5,Color(.62,.18,.09),Vector3(.008,.012,.012))
    
    func _add_box_visual(parent: Node, node_name: String, pos: Vector3, size: Vector3,
            material: Material, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
        var instance := MeshInstance3D.new(); instance.name=node_name; instance.position=pos; instance.rotation=rotation
        instance.mesh=_box_mesh(size); instance.material_override=material
        if minf(size.x, minf(size.y, size.z)) <= 0.01:
            instance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        parent.add_child(instance); return instance
    
    func _add_cylinder(parent: Node, node_name: String, pos: Vector3, radius: float, height: float,
            color: Color, rotation: Vector3 = Vector3.ZERO, metallic: float = 0.0,
            surface_material: Material = null) -> MeshInstance3D:
        var instance := MeshInstance3D.new(); instance.name=node_name; instance.position=pos; instance.rotation=rotation
        instance.mesh=_cylinder_mesh(radius,height,16)
        instance.material_override=surface_material if surface_material != null else _mat(color,.7,metallic)
        if radius <= 0.03 or height <= 0.015:
            instance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        parent.add_child(instance); return instance
    
    func _add_sphere(parent: Node, node_name: String, pos: Vector3, radius: float,
            color: Color, scale: Vector3 = Vector3.ONE) -> MeshInstance3D:
        var instance := MeshInstance3D.new(); instance.name=node_name; instance.position=pos; instance.scale=scale
        instance.mesh=_sphere_mesh(radius,radius*2.0,8,6); instance.material_override=_mat(color,.91)
        instance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        parent.add_child(instance); return instance
    
    func _cylinder_mesh(radius: float, height: float, segments: int) -> CylinderMesh:
        var key := "%.4f:%.4f:%d" % [radius,height,segments]
        if not _cylinder_cache.has(key):
            var mesh := CylinderMesh.new()
            mesh.top_radius=radius; mesh.bottom_radius=radius; mesh.height=height; mesh.radial_segments=segments
    class_name PlayerController
    extends CharacterBody3D
    ## First-person player controller: WASD movement with acceleration,
    ## gravity, mouse capture handling and interaction dispatch.
    ## All tuning parameters are exported for inspector editing.
    
    @export_group("Movement")
    @export var walk_speed: float = 3.0
    @export var sprint_speed: float = 4.8
    @export var acceleration: float = 12.0
    @export var deceleration: float = 14.0
    @export var gravity: float = 18.0
    
    @export_group("Body")
    ## Total capsule height in metres (feet to head).
    @export var player_height: float = 1.7
    ## Height of the camera pivot above the player origin (feet level).
    @export var camera_height: float = 1.58
    
    @export_group("Interaction")
    @export var interaction_prompt_prefix: String = "[E] "
    
    @onready var collision_shape: CollisionShape3D = $CollisionShape3D
    @onready var camera_pivot: Node3D = $CameraPivot
    @onready var camera: Camera3D = $CameraPivot/Camera3D
    @onready var interaction_ray: RayCast3D = $CameraPivot/Camera3D/InteractionRay
    @onready var hud: PlayerHud = $UI
    @onready var thought_voice: AudioStreamPlayer = $ThoughtVoice
    var _last_prompt_text := ""
    
    func _ready() -> void:
        add_to_group("player_voice")
        _apply_body_dimensions()
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    
    func narrate_thought(stream: AudioStream, subtitles: String) -> void:
        if stream == null:
            return
        thought_voice.stop()
        thought_voice.stream = stream
        thought_voice.play()
        hud.show_message(subtitles, maxf(2.5, stream.get_length() + 0.5))
    
    func stop_thought() -> void:
        thought_voice.stop()
    
    func _apply_body_dimensions() -> void:
        var capsule := collision_shape.shape as CapsuleShape3D
        if capsule != null:
            capsule.height = player_height
        collision_shape.position.y = player_height * 0.5
        camera_pivot.position.y = camera_height
    
    func _physics_process(delta: float) -> void:
        var modal_active := get_tree().has_group("modal_interaction")
        if interaction_ray.enabled == modal_active:
            interaction_ray.enabled = not modal_active
        if modal_active:
            velocity = Vector3.ZERO
            _set_interaction_prompt("")
            return
        if not is_on_floor():
            velocity.y -= gravity * delta
        else:
            velocity.y = 0.0
    
        # get_vector already clamps to a unit circle, so diagonals stay normalized.
        var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
        var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
        var target_speed := sprint_speed if Input.is_action_pressed("run") else walk_speed
        var target_velocity := direction * target_speed
        var rate := acceleration if direction != Vector3.ZERO else deceleration
    
        velocity.x = move_toward(velocity.x, target_velocity.x, rate * delta)
        velocity.z = move_toward(velocity.z, target_velocity.z, rate * delta)
    
        move_and_slide()
        _update_interaction_prompt()
    
    func _unhandled_input(event: InputEvent) -> void:
        if get_tree().has_group("modal_interaction"):
            return
        # Esc is owned by the pause menu (it opens the menu and releases the
        # cursor); this controller only recaptures the mouse on click.
        if event is InputEventMouseButton and event.pressed \
                and event.button_index == MOUSE_BUTTON_LEFT \
                and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
            return
        # Event-driven dispatch: is_action_pressed() ignores key echo events, so a
        # single prolonged key press triggers exactly one interaction.
        if event.is_action_pressed("interact"):
            _try_interact()
    
    func _try_interact() -> void:
        var target := _get_interact_target()
        if target != null:
            target.interact(self)
    
    ## Duck-typed check: any collider exposing interact() qualifies, so the player
    total 100
    drwxrwxr-x  6 lucho lucho  4096 Dec 18 20:06 .
    drwxrwxr-x 21 lucho lucho  4096 Dec 18 23:56 ..
    -rw-rw-r--  1 lucho lucho     1 Dec 15 01:34 .gdignore
    drwxrwxr-x  2 lucho lucho 20480 Dec 18 20:06 editor
    -rw-------  1 lucho lucho   486 Dec 17 23:25 export_credentials.cfg
    drwxrwxr-x  3 lucho lucho  4096 Dec 15 13:25 exported
    -rw-r--r--  1 lucho lucho  1795 Dec 18 20:06 global_script_class_cache.cfg
    drwxrwxr-x  2 lucho lucho 32768 Dec 18 19:26 imported
    -rw-r--r--  1 lucho lucho    96 Dec 15 18:59 scene_groups_cache.cfg
    drwxrwxr-x 85 lucho lucho  4096 Dec 15 15:55 shader_cache
    -rw-r--r--  1 lucho lucho  7156 Dec 18 20:06 uid_cache.bin
    ✓ • 0ms

## Activity

    • Started `/root/route`

## Activity

    $ nl -ba scripts/world/chapter_one.gd | sed -n '65,125p;330,410p;784,1000p'; tail -3 /tmp/tlf-foundation.HyAwsuDr/before-yardlit.log
        65
        66    static var _cylinder_cache: Dictionary = {}
        67    static var _sphere_cache: Dictionary = {}
        68    static var _box_mesh_cache: Dictionary = {}
        69    var flags := {"first_warning_heard": false,
        70        "hall_explored": false, "fuse_found": false, "power_restored": false,
        71        "study_discovered": false, "research_note_read": false,
        72        "radio_tuning_unlocked": false, "correct_frequency_found": false,
        73        "photographs_examined": false, "hidden_button_found": false,
        74        "hidden_access_revealed": false, "chapter_completed": false}
        75    var power_lights: Array[OmniLight3D] = []
        76    var bulb_materials := {}
        77    var static_batch_meshes: Array[MeshInstance3D] = []
        78    var _batching_static_visuals := true
        79    var radio_open := false
        80    var tuned_frequency := 87.5
        81    var radio_panel: PanelContainer
        82    var radio_readout: Label
        83    var radio_meter: ProgressBar
        84    var hidden_panel_body: StaticBody3D
        85    var family_photographs_body: StaticBody3D
        86    var family_photographs_collision: CollisionShape3D
        87    var hidden_button_body: StaticBody3D
        88    var hidden_button_collision: CollisionShape3D
        89    var spare_fuse_body: StaticBody3D
        90    var hidden_radio: Radio
        91    var generated_materials: Dictionary = {}
        92
        93    func _ready() -> void:
        94        add_to_group("chapter_progression")
        95        _build_wings()
        96        StaticMeshBatcher.batch_meshes(self, static_batch_meshes, "BatchedChapterOne")
        97        static_batch_meshes.clear()
        98        _batching_static_visuals = false
        99        _set_scene_lighting(false)
       100        _add_prop("Clock", Vector3(2.65, 1.4, -1.5), "Examinar el reloj", "El reloj está detenido. La casa parece llevar mucho tiempo sin electricidad.", "hall_explored")
       101        family_photographs_body = _add_prop("Family photographs", Vector3(2.88, 1.55, -5.15), "Examinar la foto familiar", "", "photographs_examined")
       102        _add_prop("Brian photograph", Vector3(2.88, 1.55, -3.65), "Examinar la foto del río", "", "brian_photo")
       103        hidden_button_body = _add_prop("Hidden button", Vector3(2.92, 1.55, -5.15), "Presionar el botón", "", "hidden_button")
       104        spare_fuse_body = _add_prop("Spare fuse", Vector3(-2.68, 0.798, -1.0), "Tomar el fusible", "", "fuse_found")
       105        _add_prop("Fuse box", Vector3(-2.57, 1.5, -6.6), "Revisar la caja de fusibles", "", "fuse_box")
       106        _add_prop("Research notebook", Layout.DESK + Vector3(-.2,.835,.35), "Leer el cuaderno", "", "research_note_read")
       107        hidden_radio = HIDDEN_RADIO_SCENE.instantiate() as Radio
       108        hidden_radio.name="HiddenShortwaveRadio"
       109        hidden_radio.position=Layout.DESK + Vector3(.65,.83,-.4)
       110        add_child(hidden_radio)
       111        hidden_panel_body = _add_prop("Hidden panel", Vector3(3.075, 1.05, -6.5), "Examinar el panel", "", "hidden_access_revealed")
       112        _add_prop("Basement stair", Vector3(7.1, -0.74, -6.5), "Bajar los últimos escalones", "", "chapter_completed")
       113        _add_prop("Keys", Vector3(2.95, 1.28, 1.25), "Examinar los llaveros", "Las llaves de los dos. Papá nunca salía sin las suyas.", "keys")
       114        _add_prop("Dinner", Layout.TABLE + Vector3.UP*.865, "Examinar la mesa", "Dos platos. El café está frío. Ni siquiera levantaron la mesa.", "dinner")
       115        last_safe = player_body.position
       116        if Layout.inside(player_body.position):
       117            _enter_house()
       118        else:
       119            _arrival_guidance()
       120
       121    func _arrival_guidance() -> void:
       122        await get_tree().create_timer(.8, false).timeout
       123        if not entered_house and not Intro.recap_pending:
       124            player_body.narrate_thought(preload("res://assets/audio/thoughts/return_home.wav"),
       125                    "Nunca pensé que fuera a volver a esta casa.")
       330                var pos := Vector3(-1.65,.1+shelf*.47+h*.5,-10.28+book*.155)
       331                _add_box_visual(self,"Journal",pos,Vector3(.13,h,.12),[MAT_WOOD,MAT_PAPER,MAT_OUTDOOR_WOOD][(book+shelf)%3])
       332            _add_box_visual(self,"Shelf",Vector3(-1.64,.08+shelf*.47,-9.32),Vector3(.19,.04,2.25),MAT_WOOD)
       333        for p in [Vector3(-1.8,2.55,-4), Vector3(.1,2.55,-6.4)]:
       334            _add_practical_light(p,"kitchen")
       335        _add_practical_light(Vector3(2.15,2.55,-6.4),"hall")
       336        for p in [Vector3(-.7,2.55,-10), Vector3(1.85,2.55,-9), Vector3(4.4,2.55,-6.5)]:
       337            _add_practical_light(p,"other")
       338        for mesh in find_children("*", "MeshInstance3D", true, false):
       339            var instance := mesh as MeshInstance3D
       340            if instance != null and _batching_static_visuals and not static_batch_meshes.has(instance):
       341                static_batch_meshes.append(instance)
       342
       343    func _box_mesh(size: Vector3) -> ArrayMesh:
       344        var key := Vector3(snappedf(size.x, 0.0005), snappedf(size.y, 0.0005), snappedf(size.z, 0.0005))
       345        if not _box_mesh_cache.has(key):
       346            _box_mesh_cache[key] = UVMeshFactory.make_box(size)
       347        return _box_mesh_cache[key] as ArrayMesh
       348
       349    func _box(n: String, p: Vector3, s: Vector3, material: Material) -> void:
       350        var body := StaticBody3D.new(); body.name=n; body.position=p
       351        var mesh := MeshInstance3D.new(); mesh.mesh=_box_mesh(s)
       352        mesh.material_override=material; body.add_child(mesh)
       353        if material == MAT_WALL:
       354            var occluder := OccluderInstance3D.new()
       355            var box_occluder := BoxOccluder3D.new()
       356            box_occluder.size=s
       357            occluder.occluder=box_occluder
       358            body.add_child(occluder)
       359        if _batching_static_visuals:
       360            static_batch_meshes.append(mesh)
       361        var collision:=CollisionShape3D.new(); var shape:=BoxShape3D.new(); shape.size=s; collision.shape=shape; body.add_child(collision); add_child(body)
       362
       363    func _add_practical_light(p: Vector3, zone: String) -> void:
       364        var light:=OmniLight3D.new()
       365        light.position=p
       366        light.light_color=Color(1.0,.69,.42)
       367        light.light_energy=0.0
       368        light.omni_range=4.6
       369        light.omni_attenuation=1.35
       370        light.distance_fade_enabled=true
       371        light.distance_fade_begin=9.0
       372        light.distance_fade_length=3.0
       373        light.shadow_enabled=false
       374        light.add_to_group("graphics_quality_light")
       375        add_child(light)
       376        power_lights.append(light)
       377        light.set_meta("zone", zone)
       378        if not bulb_materials.has(zone):
       379            var power_bulb_material: StandardMaterial3D
       380            power_bulb_material=StandardMaterial3D.new()
       381            power_bulb_material.albedo_color=Color(1.0,.72,.48)
       382            power_bulb_material.emission_enabled=true
       383            power_bulb_material.emission=Color(1.0,.48,.2)
       384            power_bulb_material.emission_energy_multiplier=0.0
       385            bulb_materials[zone] = power_bulb_material
       386        var bulb:=MeshInstance3D.new()
       387        bulb.name="PracticalBulb"
       388        bulb.position=p
       389        bulb.mesh=_sphere_mesh(.055,.11,8,6)
       390        bulb.material_override=bulb_materials[zone]
       391        bulb.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
       392        add_child(bulb)
       393        if _batching_static_visuals:
       394            static_batch_meshes.append(bulb)
       395
       396    func _set_scene_lighting(powered: bool) -> void:
       397        _light_level(1.0 if powered else 0.0)
       398
       399    func _light_level(level: float) -> void:
       400        var levels := {"kitchen": level, "hall": smoothstep(.25, 1, level), "other": smoothstep(.65, 1, level)}
       401        for light in power_lights:
       402            light.light_energy = 3.2 * levels[light.get_meta("zone")]
       403            light.visible = light.light_energy > 0
       404        for zone in bulb_materials:
       405            bulb_materials[zone].emission_energy_multiplier = 2.2 * levels[zone]
       406        level = levels.other
       407        var powered := level > 0.0
       408        var main := get_parent()
       409        if main == null:
       410            return
       784        _box("Basement landing",Vector3(7.05,-.88,-6.5),Vector3(1.3,.16,1.4),MAT_STONE)
       785        var rail_material: Material = MAT_WOOD
       786        for side in [-1,1]:
       787            var side_z := -6.5+float(side)*.67
       788            _add_box_visual(self,"StairHandrail%d"%side,Vector3(5.4,.4,side_z),Vector3(2.5,.06,.06),rail_material,Vector3(0,0,-.322))
       789
       790    func handle_prop(key: String, _prompt: String, line: String) -> void:
       791        if flags.chapter_completed:
       792            return
       793        match key:
       794            "fuse_box":
       795                if flags.power_restored:
       796                    line = "La corriente volvió."
       797                elif flags.fuse_found:
       798                    player_body.stop_thought()
       799                    flags.power_restored = true
       800                    _restore_power()
       801                    _play_first_warning_after_power()
       802                    return
       803                else:
       804                    line = "Falta un fusible. El soporte está vacío."
       805            "fuse_found":
       806                if flags.fuse_found: return
       807                flags.fuse_found = true
       808                spare_fuse_body.queue_free()
       809                line = "Un fusible de repuesto. El filamento está intacto."
       810            "research_note_read":
       811                flags.study_discovered = true
       812                if not flags.first_warning_heard:
       813                    line = "Reconozco la letra de los dos. Con esta luz apenas distingo las cifras."
       814                elif not flags.research_note_read:
       815                    flags.research_note_read = true
       816                    flags.radio_tuning_unlocked = true
       817                    _think("parents")
       818                    hud.show_message(THOUGHTS.parents[1] + "\n«03:17 — 88,7 MHz» · «Otra vez a las 03:17 — 88,7 MHz»", maxf(9.0, player_body.thought_voice.stream.get_length() + 0.5))
       819                    return
       820                else:
       821                    line = "Dos fechas distintas. La misma hora y la misma señal. 03:17 — 88,7 MHz."
       822            "photographs_examined", "brian_photo":
       823                _inspect_photo(key == "photographs_examined")
       824                return
       825            "hidden_button":
       826                if not flags.hidden_button_found or flags.hidden_access_revealed: return
       827                _reveal_hidden_access()
       828                line = "Una nota pegada al panel dice «Ya no podemos apagarla»."
       829            "hidden_access_revealed":
       830                line = "Una junta en la madera. No hay cerradura ni manija."
       831            "chapter_completed":
       832                if not flags.hidden_access_revealed: return
       833                flags.chapter_completed = true
       834                player_body.stop_thought()
       835                _play_ending()
       836                return
       837            "hall_explored":
       838                flags.hall_explored = true
       839        player_body.stop_thought()
       840        hud.show_message(line)
       841
       842    func _reveal_hidden_access() -> void:
       843        flags.hidden_access_revealed=true
       844        if is_instance_valid(hidden_button_body):
       845            hidden_button_body.collision_layer=0
       846            hidden_button_body.collision_mask=0
       847            hidden_button_body.queue_free()
       848            hidden_button_body=null
       849            hidden_button_collision=null
       850        if not is_instance_valid(hidden_panel_body):
       851            hidden_panel_body=null
       852            return
       853        # Keep a stationary barrier until the sliding leaf clears the opening.
       854        var gate := StaticBody3D.new()
       855        gate.position = hidden_panel_body.position
       856        add_child(gate)
       857        hidden_panel_body.get_node("CollisionShape3D").reparent(gate)
       858        var panel_to_move := hidden_panel_body
       859        hidden_panel_body=null
       860        var open_position := panel_to_move.position + Vector3(0, 0, -1.45)
       861        var tween := create_tween()
       862        tween.tween_property(panel_to_move, "position", open_position, 0.85) \
       863            .set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN_OUT)
       864        tween.tween_callback(panel_to_move.queue_free)
       865        tween.tween_callback(gate.queue_free)
       866
       867    func _reveal_hidden_button() -> void:
       868        if flags.hidden_button_found:
       869            return
       870        flags.hidden_button_found=true
       871        if is_instance_valid(family_photographs_collision):
       872            family_photographs_collision.disabled=true
       873        if is_instance_valid(family_photographs_body):
       874            var shifted_position := family_photographs_body.position + Vector3(0, 0, 0.55)
       875            var tween := create_tween()
       876            tween.tween_property(family_photographs_body, "position:z", -.018, .12).as_relative()
       877            tween.tween_property(family_photographs_body, "position", shifted_position + Vector3(0,0,.025), 0.45) \
       878                .set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
       879            tween.tween_property(family_photographs_body, "position", shifted_position, .14)
       880        if is_instance_valid(hidden_button_body):
       881            hidden_button_body.visible=true
       882        if is_instance_valid(hidden_button_collision):
       883            hidden_button_collision.disabled=false
       884
       885    func _open_radio() -> void:
       886        if radio_panel == null:
       887            _build_radio_ui()
       888        radio_open=true
       889        radio_panel.visible=true
       890        add_to_group("modal_interaction")
       891        _update_radio_feedback()
       892
       893    func _close_radio() -> void:
       894        radio_open=false
       895        if radio_panel: radio_panel.visible=false
       896        remove_from_group("modal_interaction")
       897
       898    func _build_radio_ui() -> void:
       899        var layer:=CanvasLayer.new(); layer.layer=20; add_child(layer)
       900        radio_panel=PanelContainer.new(); radio_panel.set_anchors_preset(Control.PRESET_CENTER); radio_panel.position=Vector2(-250,-140); radio_panel.size=Vector2(500,280); radio_panel.visible=false; layer.add_child(radio_panel)
       901        var box:=VBoxContainer.new(); box.add_theme_constant_override("separation",16); radio_panel.add_child(box)
       902        var title:=Label.new(); title.text="RECEPTOR DE ONDA CORTA"; title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; box.add_child(title)
       903        radio_readout=Label.new(); radio_readout.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; radio_readout.add_theme_font_size_override("font_size",28); box.add_child(radio_readout)
       904        radio_meter=ProgressBar.new(); radio_meter.max_value=100; radio_meter.show_percentage=false; box.add_child(radio_meter)
       905        var controls:=Label.new(); controls.text="← / → o A / D: sintonizar\nEnter / Esc: cerrar"; controls.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; box.add_child(controls)
       906
       907    func _update_radio_feedback() -> void:
       908        if not radio_panel: return
       909        hidden_radio.set_frequency(tuned_frequency)
       910        var distance:=absf(tuned_frequency-float(CHAPTER_TRANSMISSION.get("frequency_mhz")))
       911        var strength:=clampf(1.0-distance/0.75,0.0,1.0)
       912        var locked:=distance <= float(CHAPTER_TRANSMISSION.get("tolerance_mhz"))
       913        radio_meter.value=strength*100.0
       914        radio_readout.text="%.1f MHz   •   %s" % [tuned_frequency, "SEÑAL" if locked else ("INTERFERENCIA" if strength>0.15 else "ESTÁTICA")]
       915        if locked and not flags.correct_frequency_found and _transmission_conditions_met():
       916            flags.correct_frequency_found=true
       917            if is_instance_valid(hidden_radio):
       918                hidden_radio.play_transmission(str(CHAPTER_TRANSMISSION.get("subtitles")))
       919            _close_radio()
       920
       921    func _transmission_conditions_met() -> bool:
       922        for flag in CHAPTER_TRANSMISSION.get("required_flags") as PackedStringArray:
       923            if not bool(flags.get(flag, false)):
       924                return false
       925        return true
       926
       927    func _play_ending() -> void:
       928        var player := get_parent().get_node("Player")
       929        player.process_mode = Node.PROCESS_MODE_DISABLED
       930        player.get_node("UI").hide()
       931        var layer := CanvasLayer.new()
       932        layer.name = "ChapterEnding"
       933        layer.layer = 19 # Keep pause controls above the ending.
       934        add_child(layer)
       935        var black := ColorRect.new()
       936        black.color = Color(0, 0, 0, 0)
       937        black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
       938        layer.add_child(black)
       939        var message := Label.new()
       940        message.text = "Desde abajo: «Brian... ¿estás ahí?»\n\nLa radio se enciende a tu espalda.\n\nNO DEBERÍAS HABER VUELTO."
       941        message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
       942        message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
       943        message.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
       944        layer.add_child(message)
       945
       946        var sequence := create_tween()
       947        sequence.tween_interval(3.0)
       948        sequence.tween_property(black, "color:a", 1.0, 2.5)
       949        sequence.tween_interval(2.0)
       950        sequence.tween_callback(message.hide)
       951        sequence.tween_callback(get_parent().get_node("PauseMenu").show_chapter_end)
       952
       953    var reveal: Camera3D
       954    var reveal_tween: Tween
       955
       956    func _restore_power() -> void:
       957        var box := get_node("Fuse box")
       958        var fuse := Node3D.new()
       959        box.add_child(fuse)
       960        _build_fuse(fuse)
       961        fuse.position = Vector3(-.14,.015,-.035)
       962        fuse.rotation.x = PI / 2
       963        var sequence := create_tween()
       964        sequence.tween_property(fuse, "position:x", -.28, .22)
       965        sequence.tween_property(box.get_node("Handle"), "rotation:z", .65, .12)
       966        sequence.tween_method(_light_level, 0.0, .62, .09)
       967        sequence.tween_method(_light_level, .62, .13, .11)
       968        sequence.tween_method(_light_level, .13, 1.0, .38).set_trans(Tween.TRANS_SINE)
       969
       970    func _start_reveal() -> void:
       971        add_to_group("modal_interaction")
       972        var player := get_parent().get_node("Player")
       973        player.get_node("UI/Crosshair").hide()
       974        player.get_node("UI/Prompt").hide()
       975        reveal = Camera3D.new()
       976        reveal.fov = 40
       977        hidden_radio.add_child(reveal)
       978        reveal.position = Vector3(.15,.29,.73)
       979        reveal.look_at(hidden_radio.global_position + Vector3(0,.125,.08))
       980        reveal.make_current()
       981        hidden_radio.animate_start()
       982        reveal_tween = create_tween()
       983        if get_node("/root/Settings").get("camera_motion"):
       984            reveal_tween.tween_property(reveal, "position", Vector3(.12,.257,.60), 2).set_trans(Tween.TRANS_SINE)
       985        else:
       986            reveal_tween.tween_interval(2)
       987        reveal_tween.tween_callback(_finish_reveal)
       988
       989    func _finish_reveal() -> void:
       990        if not is_instance_valid(reveal):
       991            return
       992        reveal_tween.kill()
       993        hidden_radio.finish_start()
       994        var player := get_parent().get_node("Player")
       995        player.get_node("CameraPivot/Camera3D").make_current()
       996        player.get_node("UI/Crosshair").show()
       997        player.get_node("UI/Prompt").show()
       998        reveal.queue_free()
       999        reveal = null
      1000        remove_from_group("modal_interaction")
    tail: no se puede abrir '/tmp/tlf-foundation.HyAwsuDr/before-yardlit.log' para lectura: No existe el archivo o directorio
    ✗ (1) • 0ms

## Activity

    $ ls -l /tmp/tlf-foundation.HyAwsuDr; tail -7 /tmp/tlf-foundation.HyAwsuDr/before-main.log; cat scenes/environment/chair.tscn | head -30; git status --short
    total 8
    drwxrwxr-x 2 lucho lucho 1060 Dec 18 23:56 before-main
    -rw-rw-r-- 1 lucho lucho 7179 Dec 18 23:56 before-main.log
    drwxrwxr-x 3 lucho lucho   60 Dec 18 23:55 data-before
    [capture] high/corridor -> /tmp/tlf-foundation.HyAwsuDr/before-main/high_corridor_off.png  mean=0.175 p05=0.062 p95=0.300  (1280x720)
    [capture] high/corridor -> /tmp/tlf-foundation.HyAwsuDr/before-main/high_corridor_on.png  mean=0.189 p05=0.062 p95=0.322  (1280x720)
    [capture] high/moon -> /tmp/tlf-foundation.HyAwsuDr/before-main/high_moon_off.png  mean=0.154 p05=0.051 p95=0.296  (1280x720)
    [capture] high/moon -> /tmp/tlf-foundation.HyAwsuDr/before-main/high_moon_on.png  mean=0.168 p05=0.052 p95=0.308  (1280x720)
    [capture] high/lamp -> /tmp/tlf-foundation.HyAwsuDr/before-main/high_lamp_off.png  mean=0.242 p05=0.080 p95=0.329  (1280x720)
    [capture] high/lamp -> /tmp/tlf-foundation.HyAwsuDr/before-main/high_lamp_on.png  mean=0.261 p05=0.083 p95=0.423  (1280x720)
    [capture] high/flashlight -> /tmp/tlf-foundation.HyAwsuDr/before-main/high_flashlight_off.png  mean=0.171 p05=0.051 p95=0.308  (1280x720)
    [gd_scene load_steps=12 format=3]
    
    [ext_resource type="Script" path="res://scripts/world/uv_box_auto.gd" id="1_uv"]
    [ext_resource type="Material" path="res://materials/furniture_wood.tres" id="2_wood"]
    [ext_resource type="Material" path="res://materials/fabric.tres" id="3_fabric"]
    
    [sub_resource type="BoxMesh" id="BoxMesh_seat"]
    size = Vector3(0.44, 0.05, 0.44)
    
    [sub_resource type="BoxMesh" id="BoxMesh_back"]
    size = Vector3(0.44, 0.5, 0.05)
    
    [sub_resource type="BoxMesh" id="BoxMesh_leg"]
    size = Vector3(0.05, 0.43, 0.05)
    
    [sub_resource type="BoxMesh" id="BoxMesh_cushion"]
    size = Vector3(0.38, 0.035, 0.38)
    
    [sub_resource type="BoxMesh" id="BoxMesh_backpad"]
    size = Vector3(0.36, 0.38, 0.03)
    
    [sub_resource type="BoxShape3D" id="BoxShape_chair"]
    size = Vector3(0.44, 0.97, 0.44)
    
    [node name="Chair" type="StaticBody3D"]
    script = ExtResource("1_uv")
    
    [node name="Seat" type="MeshInstance3D" parent="."]
    position = Vector3(0, 0.45, 0)
    mesh = SubResource("BoxMesh_seat")
     M README.md
     M docs/CHAPTER1_PROGRESS.md
     M scripts/graphics/graphics.gd
     M scripts/settings.gd
     M scripts/world/storm.gd
    ?? docs/EPISODE_1_ROADMAP.md
    ✓ • 0ms

## Activity

    $ git diff scripts/graphics/graphics.gd scripts/world/storm.gd scripts/settings.gd; du -sh .godot/imported; ls -la /tmp/tlf-foundation.HyAwsuDr; nl -ba scripts/world/chapter_one.gd | sed -n '120,250p'
    diff --git a/scripts/graphics/graphics.gd b/scripts/graphics/graphics.gd
    index 4ba8f29..5cba41c 100644
    --- a/scripts/graphics/graphics.gd
    +++ b/scripts/graphics/graphics.gd
    @@ -5,12 +5,15 @@ extends Node
     ## post-process layers. Scenes register optional features via groups, so this
     ## controller never needs fixed scene paths.
    
    +signal profile_applied
    +
     const QualityProfiles = preload("res://scripts/graphics/quality_profiles.gd")
     const PROBE_GROUP := &"graphics_reflection_probe"
     const POST_FX_GROUP := &"graphics_post_fx"
     const QUALITY_LIGHT_GROUP := &"graphics_quality_light"
    
     var profile: Dictionary = {}
    +var _profile_overrides: Dictionary = {}
    
     func _ready() -> void:
         process_mode = Node.PROCESS_MODE_ALWAYS
    @@ -24,10 +27,17 @@ func _on_settings_changed() -> void:
     func _on_node_added(node: Node) -> void:
         apply_to_node(node)
    
    +## Temporary benchmark values never enter Settings or the saved preferences.
    +## Passing an empty dictionary restores the currently selected preset.
    +func set_profile_overrides(values: Dictionary) -> void:
    +    _profile_overrides = values.duplicate()
    +    apply()
    +
     ## Reapplies everything after a scene changed or a registered feature became
     ## ready. Cheap enough to call from scene _ready() methods.
     func apply() -> void:
         profile = QualityProfiles.get_profile(Settings.quality)
    +    profile.merge(_profile_overrides, true)
         _apply_viewport()
         for node in get_tree().root.find_children("*", "WorldEnvironment", true, false):
             _apply_environment((node as WorldEnvironment).environment)
    @@ -37,6 +47,7 @@ func apply() -> void:
             _apply_post_fx(node)
         for node in get_tree().get_nodes_in_group(QUALITY_LIGHT_GROUP):
             _apply_light(node as Light3D)
    +    profile_applied.emit()
    
     ## Applies this controller's ownership to one node. Also called by feature
     ## scripts when they finish _ready() and join their group.
    diff --git a/scripts/settings.gd b/scripts/settings.gd
    index 8757266..7155537 100644
    --- a/scripts/settings.gd
    +++ b/scripts/settings.gd
    @@ -7,7 +7,8 @@ extends Node
    
     signal changed
    
    -const CONFIG_PATH := "user://settings.cfg"
    +var config_path := "user://settings.cfg"
    +var _temporary_data: DirAccess
     const SECTION := "video"
     const CONFIG_VERSION := 2
     const BRIGHTNESS_MIN := 0.5
    @@ -47,6 +48,20 @@ var vsync: bool = DEFAULT_VSYNC
     var camera_motion := true
     var show_fps: bool = DEFAULT_SHOW_FPS
    
    +func _init() -> void:
    +    # Script entry points (tests, captures and benchmarks) can call setters in
    +    # SceneTree._initialize(), before this autoload's _ready(). Keep their
    +    # scratch files separate even when launched directly from the editor CLI.
    +    var args := OS.get_cmdline_args()
    +    if "-s" not in args and "--script" not in args:
    +        return
    +    _temporary_data = DirAccess.create_temp("tlf-settings-")
    +    if _temporary_data == null:
    +        config_path = ""
    +        push_error("Cannot create temporary settings directory")
    +        return
    +    config_path = _temporary_data.get_current_dir().path_join("settings.cfg")
    +
     func _ready() -> void:
         # F11 must toggle fullscreen even while the pause menu has the tree
         # frozen, so this autoload keeps processing input.
    @@ -147,6 +162,8 @@ func _apply_vsync() -> void:
                 DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
    
     func _save() -> void:
    +    if config_path.is_empty():
    +        return
         var cfg := ConfigFile.new()
         cfg.set_value(SECTION, "version", CONFIG_VERSION)
         cfg.set_value(SECTION, "brightness", brightness)
    @@ -157,11 +174,14 @@ func _save() -> void:
         cfg.set_value(SECTION, "vsync", vsync)
         cfg.set_value(SECTION, "camera_motion", camera_motion)
         cfg.set_value(SECTION, "show_fps", show_fps)
    -    cfg.save(CONFIG_PATH)
    +    if cfg.save(config_path) != OK:
    +        push_error("Could not save settings to " + config_path)
    
     func _load() -> void:
    +    if config_path.is_empty():
    +        return
         var cfg := ConfigFile.new()
    -    if cfg.load(CONFIG_PATH) != OK:
    +    if cfg.load(config_path) != OK:
             return
         var version := int(cfg.get_value(SECTION, "version", 0))
         brightness = clampf(
    diff --git a/scripts/world/storm.gd b/scripts/world/storm.gd
    index 891970f..ceaed3a 100644
    --- a/scripts/world/storm.gd
    +++ b/scripts/world/storm.gd
    @@ -30,6 +30,7 @@ const CREAKS := [
         $"../FrontWindow/Raindrops".material_override,
     ]
    
    +var rain_seed := 317
     var elapsed := 0.0
     var quiet_db := 0.0
     var next_flash := randf_range(6.0, 10.0)
    @@ -43,12 +44,12 @@ func _ready() -> void:
         drops.mesh = QuadMesh.new()
         drops.instance_count = Quality.PROFILES[Quality.HIGH].rain_streaks
         var rng := RandomNumberGenerator.new()
    -    rng.seed = 317
    +    rng.seed = rain_seed
         for i in drops.instance_count:
             var seed_point := Vector3(rng.randf_range(-11, 11), rng.randf(), rng.randf_range(-5, 22))
             drops.set_instance_transform(i, Transform3D(Basis.IDENTITY, seed_point))
         rain.multimesh = drops
    -    Settings.changed.connect(_apply_quality)
    +    Graphics.profile_applied.connect(_apply_quality)
         _apply_quality()
         _mix_rain()
         yard.play()
    @@ -59,6 +60,12 @@ func _ready() -> void:
     func _apply_quality() -> void:
         rain.multimesh.visible_instance_count = Graphics.profile.rain_streaks
    
    +## Lock all three rain shaders before the first frame of a fixed-pose capture.
    +func freeze_weather(seconds: float) -> void:
    +    set_process(false)
    +    elapsed = seconds
    +    _update_lightning(0.0, true)
    +
     func _physics_process(_delta: float) -> void:
         $Steps.advance(player, quiet_db)
    
    29M    .godot/imported
    total 16
    drwx------   5 lucho  lucho    140 Dec 18 23:56 .
    drwxrwxrwt 159 nobody nogroup 6880 Dec 18 23:56 ..
    drwxrwxr-x   2 lucho  lucho   1240 Dec 18 23:56 before-main
    -rw-rw-r--   1 lucho  lucho   8535 Dec 18 23:56 before-main.log
    drwxrwxr-x   2 lucho  lucho     40 Dec 18 23:56 before-mainlit
    -rw-rw-r--   1 lucho  lucho    156 Dec 18 23:56 before-mainlit.log
    drwxrwxr-x   3 lucho  lucho     60 Dec 18 23:55 data-before
       120
       121    func _arrival_guidance() -> void:
       122        await get_tree().create_timer(.8, false).timeout
       123        if not entered_house and not Intro.recap_pending:
       124            player_body.narrate_thought(preload("res://assets/audio/thoughts/return_home.wav"),
       125                    "Nunca pensé que fuera a volver a esta casa.")
       126
       127    func _enter_house() -> void:
       128        entered_house = true
       129        _show_initial_guidance.call_deferred()
       130
       131    func _show_initial_guidance() -> void:
       132        if Intro.recap_pending:
       133            Intro.recap_pending = false
       134            _think("recap")
       135            var recap_stream := THOUGHTS.recap[0] as AudioStream
       136            var wait_time := maxf(2.5, recap_stream.get_length() + 0.7) if recap_stream else 9.0
       137            await get_tree().create_timer(wait_time, false).timeout
       138        else:
       139            await get_tree().create_timer(0.8, false).timeout
       140        if Layout.inside(player_body.position) and not flags.fuse_found and hud.active_message_text.is_empty():
       141            hud.show_message("WASD: moverte · mouse: mirar · F: linterna · E: interactuar.", 4.0)
       142
       143    func _think(key: String) -> void:
       144        var thought: Array = THOUGHTS[key]
       145        player_body.narrate_thought(thought[0], thought[1])
       146
       147    func _objective() -> String:
       148        if not flags.fuse_found: return "fuse"
       149        if not flags.power_restored: return "power"
       150        if not flags.first_warning_heard: return ""
       151        if not flags.study_discovered: return "study"
       152        if not flags.research_note_read: return "notes"
       153        if not flags.correct_frequency_found: return "tune"
       154        if not flags.photographs_examined: return "photo"
       155        if not flags.hidden_access_revealed: return "button"
       156        return "stairs"
       157
       158    func _process(delta: float) -> void:
       159        if flags.chapter_completed or not entered_house or not Layout.inside(player_body.position):
       160            return
       161        if Layout.STUDY.has_point(Vector2(player_body.position.x, player_body.position.z)):
       162            flags.study_discovered = true
       163        var objective := _objective()
       164        if objective != hint_objective:
       165            hint_objective = objective
       166            hint_elapsed = 0.0
       167            hint_level = 0
       168        if photo_view or objective.is_empty() or hint_level >= 2 or is_instance_valid(reveal):
       169            return
       170        if not hud.active_message_text.is_empty() or hidden_radio.voice_player.playing or player_body.thought_voice.playing:
       171            return
       172        hint_elapsed += delta
       173        if hint_elapsed >= 45.0:
       174            var key: String = HINTS[objective][hint_level]
       175            _think("seen" if key == "photo" and saw_photo else key)
       176            hint_elapsed = 0.0
       177            hint_level += 1
       178
       179    func on_first_warning() -> void:
       180        if flags.first_warning_heard or not flags.power_restored:
       181            return
       182        flags.first_warning_heard=true
       183        var lamp:=get_parent().get_node_or_null("CeilingLamp/Light") as OmniLight3D
       184        if lamp:
       185            var tween:=create_tween()
       186            tween.tween_property(lamp,"light_energy",0.15,0.1)
       187            tween.tween_property(lamp,"light_energy",2.7,0.12).set_delay(0.12)
       188            tween.tween_property(lamp,"light_energy",0.0,0.08).set_delay(0.4)
       189            tween.tween_property(lamp,"light_energy",2.7,0.7).set_delay(0.3)
       190
       191    func _play_first_warning_after_power() -> void:
       192        await get_tree().create_timer(1.0, false).timeout
       193        if not is_inside_tree() or not flags.power_restored or flags.first_warning_heard:
       194            return
       195        if is_instance_valid(hidden_radio):
       196            hidden_radio.play_first_warning()
       197            _start_reveal()
       198
       199    func on_hidden_radio_interacted() -> void:
       200        flags.study_discovered = true
       201        if not flags.power_restored:
       202            hud.show_message("El receptor está apagado.")
       203        elif not flags.first_warning_heard:
       204            hud.show_message("Se oye un zumbido.")
       205        elif not flags.research_note_read:
       206            hud.show_message("Hay marcas a lápiz en el dial. ¿Dónde anotaron las frecuencias?")
       207        elif flags.correct_frequency_found:
       208            hud.show_message("La señal se perdió." if flags.photographs_examined else CHAPTER_TRANSMISSION.subtitles)
       209        else:
       210            _open_radio()
       211
       212    func _input(event: InputEvent) -> void:
       213        if photo_view:
       214            if event.is_action_pressed("interact") or event.is_action_pressed("ui_cancel"):
       215                _close_photo(event.is_action_pressed("interact"))
       216                get_viewport().set_input_as_handled()
       217            return
       218        if is_instance_valid(reveal):
       219            if event is InputEventKey and event.pressed and event.keycode in [KEY_SPACE, KEY_ENTER]:
       220                _finish_reveal()
       221                get_viewport().set_input_as_handled()
       222            return
       223        if not radio_open:
       224            return
       225        if event is InputEventKey and event.pressed and not event.echo:
       226            if event.keycode == KEY_LEFT or event.keycode == KEY_A:
       227                tuned_frequency = maxf(87.5, tuned_frequency - 0.1)
       228                _update_radio_feedback()
       229                get_viewport().set_input_as_handled()
       230            elif event.keycode == KEY_RIGHT or event.keycode == KEY_D:
       231                tuned_frequency = minf(90.0, tuned_frequency + 0.1)
       232                _update_radio_feedback()
       233                get_viewport().set_input_as_handled()
       234            elif event.keycode == KEY_ESCAPE or event.keycode == KEY_ENTER:
       235                _close_radio()
       236                get_viewport().set_input_as_handled()
       237
       238    var safeguards := true
       239
       240    func _physics_process(_delta: float) -> void:
       241        if not entered_house and Layout.ENTRY.has_point(Vector2(player_body.position.x, player_body.position.z)):
       242            _enter_house()
       243        if not safeguards:
       244            return
       245        if not Layout.playable(player_body.position):
       246            recoveries += 1
       247            push_warning("Outside house at %s" % player_body.position)
       248            player_body.position = last_safe
       249            player_body.velocity = Vector3.ZERO
       250        elif player_body.is_on_floor():
    ✓ • 0ms

## Activity

    $ grep -n batch scenes/environment/chair.tscn; git show HEAD:scripts/world/chapter_one.gd > /tmp/tlf-foundation.HyAwsuDr/orig.gd; cat /tmp/tlf-foundation.HyAwsuDr/before-mainlit.log | tail -3; rg -n '^func|^var' tests/graphics_check.gd | tail -30; rg -n 'Chair|batch|[Bb]ulb|ChapterOne' tests/graphics_check.gd
    [capture] low/lamp -> /tmp/tlf-foundation.HyAwsuDr/before-mainlit/low_lamp_on.png  mean=0.547 p05=0.222 p95=0.771  (1280x720)
    [capture] low/flashlight -> /tmp/tlf-foundation.HyAwsuDr/before-mainlit/low_flashlight_off.png  mean=0.458 p05=0.226 p95=0.671  (1280x720)
    [capture] low/flashlight -> /tmp/tlf-foundation.HyAwsuDr/before-mainlit/low_flashlight_on.png  mean=0.463 p05=0.228 p95=0.673  (1280x720)
    27:var failures: Array[String] = []
    28:var main: Node3D
    29:var settings: Node
    30:var graphics: Node
    31:var env: Environment
    32:var post_material: ShaderMaterial
    33:var probe: ReflectionProbe
    34:var frames := 0
    35:var checks_done := false
    37:func _initialize() -> void:
    57:func _process(_delta: float) -> bool:
    69:func _run_checks() -> void:
    90:func _check_native_window_follow() -> void:
    114:func _check_project_settings() -> void:
    140:func _check_asset_files() -> void:
    203:func _check_settings_defaults() -> void:
    219:func _check_settings_video_toggles() -> void:
    230:func _check_scene_structure() -> void:
    386:func _check_materials() -> void:
    411:func _check_material_assignments() -> void:
    431:func _tree_uses_material(parent: Node, material_path: String) -> bool:
    450:func _check_quality_profiles() -> void:
    476:func _check_quality_application() -> void:
    522:func _check_environment_switches(enabled: bool, label: String) -> void:
    531:func _check_render_scale_independence() -> void:
    546:func _check_brightness_isolation() -> void:
    561:func _expect(condition: bool, message: String) -> void:
    565:func _finish() -> void:
    274:    _expect(main.get_node_or_null("CeilingLamp/Bulb") != null, "ceiling lamp bulb missing")
    293:    for batch in main.get_node("Window").find_children("BatchedGeometry*", "MeshInstance3D", false, false):
    294:        for surface in batch.mesh.get_surface_count():
    295:            if batch.mesh.surface_get_material(surface) == load("res://materials/glass.tres"):
    297:                _expect(batch.cast_shadow == 0, "window glass casts shadows")
    298:    _expect(glass_found, "missing batched glass")
    343:        _expect(main.has_node("ChapterOne/Hall floor") and not room.has_node("CorridorEndWall"), "exit corridor is incomplete")
    412:    for section in ["Room", "ChapterOne"]:
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        cat > "$work/stage1.py" <<'PY'
        from pathlib import Path
        import re
        world=Path('scripts/world')
        orig=Path(__file__).with_name('orig.gd').read_text().splitlines(True)
        def lines(i,j):return ''.join(orig[i-1:j])
        handles=['power_lights','bulb_materials','hidden_panel_body','family_photographs_body','family_photographs_collision','hidden_button_body','hidden_button_collision','spare_fuse_body','hidden_radio','fuse_box']
        def qualify(s):
            return re.sub(r'(?<![\w."])('+'|'.join(handles)+r')\b',r'house.\1',s)
        builder='''extends RefCounted
        ## One-shot construction. Only the handles below survive assembly.
        ## Keep the original node paths by adding geometry directly to ChapterOne.
        
        '''+lines(5,5)+lines(9,19)+lines(56,57)+'''
        class Handles:
        '''+''.join('\t'+line for line in (lines(75,76)+lines(84,90)).splitlines(True))+'''	var fuse_box: StaticBody3D
        	var installed_fuse: Node3D
        	var switch_handle: MeshInstance3D
        
        var house := Handles.new()
        var chapter: Node3D
        '''+lines(66,68)+lines(91,91)+'''
        func build(parent: Node3D) -> Handles:
        	chapter = parent
        	_build_wings()
        	# Finish static geometry before adding any removable or moving props.
        	var surfaces: Array[MeshInstance3D] = []
        	for mesh in chapter.find_children("*", "MeshInstance3D", true, false):
        		if not mesh.is_queued_for_deletion() and not mesh.is_in_group("no_batch"):
        			surfaces.append(mesh)
        	StaticMeshBatcher.batch_meshes(chapter, surfaces, "BatchedChapterOne")
        	_build_props()
        	return house
        
        func _build_props() -> void:
        '''+qualify(lines(100,114).replace('_add_prop("Fuse box"', 'fuse_box = _add_prop("Fuse box"'))+'''	house.installed_fuse = Node3D.new()
        	house.installed_fuse.visible = false
        	house.fuse_box.add_child(house.installed_fuse)
        	_build_fuse(house.installed_fuse)
        
        '''+qualify(lines(253,337)+'\n'+lines(343,358)+lines(361,392)+'\n'+lines(463,537)+lines(566,789))
        builder=builder.replace('self','chapter').replace('_add_box_visual(prop,"Handle"','house.switch_handle = _add_box_visual(prop,"Handle"')
        builder=re.sub(r'(?<!\.)\badd_child\(',r'chapter.add_child(',builder)
        # Avoid rebuilding and then rebatching a second copy of chair surfaces.
        builder=builder.replace('chair.position = seat', 'chair.set("batch_static_children", false)\n\t\tchair.position = seat')
        (world/'house_builder.gd').write_text(builder.rstrip()+'\n')
        ch=lines(1,8)+'''const HouseBuilder = preload("res://scripts/world/house_builder.gd")
        var house: HouseBuilder.Handles
        var hidden_radio: Radio:
        	get: return house.hidden_radio
        var power_lights: Array[OmniLight3D]:
        	get: return house.power_lights
        
        '''+lines(20,55)+'''const FAMILY_PHOTO = HouseBuilder.FAMILY_PHOTO
        const BRIAN_PHOTO = HouseBuilder.BRIAN_PHOTO
        '''+lines(58,65)+lines(69,74)+lines(79,83)+'\n'+lines(93,94)+'''	house = HouseBuilder.new().build(self)
        	_set_scene_lighting(false)
        '''+lines(115,252)+qualify(lines(396,462))+lines(538,565)+qualify(lines(790,884))+lines(885,956)+'''	var fuse := house.installed_fuse
        	fuse.visible = true
        '''+lines(961,1000).replace('box.get_node("Handle")','house.switch_handle')
        (world/'chapter_one.gd').write_text(ch)
        PY
        cat > "$work/check.sh" <<'SH'
        #!/bin/bash
        set -eu
        work=$(dirname "$0")
        export XDG_DATA_HOME="$work/check-data"
        for suite in chapter_one house reveal arrival ux_regressions graphics storm; do
          log="$work/$1-$suite.log"
          timeout 25 godot --headless --path . --fixed-fps 60 -s "res://tests/${suite}_check.gd" >"$log" 2>&1 || { head -40 "$log"; exit 1; }
          if grep -q 'ERROR:' "$log"; then head -35 "$log"; exit 1; fi
          tail -1 "$log"
        done
        SH
        ls "$work"; tail -2 "$work/before-mainlit.log"; tail -2 "$work/before-yardlit.log"
    before-main
    before-main.log
    before-mainlit
    before-mainlit.log
    before-yard
    before-yard.log
    check.sh
    data-before
    orig.gd
    stage1.py
    [capture] high/chapter_service -> /tmp/tlf-foundation.HyAwsuDr/before-mainlit/high_chapter_service_on.png  mean=0.419 p05=0.219 p95=0.582  (1280x720)
    [capture] done -> /tmp/tlf-foundation.HyAwsuDr/before-mainlit
    tail: no se puede abrir '/tmp/tlf-foundation.HyAwsuDr/before-yardlit.log' para lectura: No existe el archivo o directorio
    ✗ (1) • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        tail -3 "$work/before-yard.log"; grep -n 'chair\|static_batch' "$work/stage1.py"; cat scripts/world/chapter_one.gd | sed -n '422,463p'; git status --short
    [capture] medium/path -> /tmp/tlf-foundation.HyAwsuDr/before-yard/medium_path_on.png  mean=0.135 p05=0.057 p95=0.242  (1280x720)
    [capture] medium/forest -> /tmp/tlf-foundation.HyAwsuDr/before-yard/medium_forest_off.png  mean=0.110 p05=0.052 p95=0.180  (1280x720)
    [capture] medium/forest -> /tmp/tlf-foundation.HyAwsuDr/before-yard/medium_forest_on.png  mean=0.113 p05=0.052 p95=0.190  (1280x720)
    43:# Avoid rebuilding and then rebatching a second copy of chair surfaces.
    44:builder=builder.replace('chair.position = seat', 'chair.set("batch_static_children", false)\n\t\tchair.position = seat')
                light.light_energy = lerpf(minimum, float(scene_light_levels[path]), level)
                light.visible = light.light_energy > 0
        var environment_node := main.get_node_or_null("WorldEnvironment") as WorldEnvironment
        if environment_node and environment_node.environment:
            var env := environment_node.environment
            env.ambient_light_energy = lerpf(.07, .18, level)
            env.ambient_light_color = Color(.72,.83,1).lerp(Color(.3,.36,.49), level)
            env.tonemap_exposure = lerpf(2.6, 1.25, level)
        _set_emission(main.get_node_or_null("CeilingLamp/Bulb"),powered,5.2 * level)
        _set_emission(main.get_node_or_null("CeilingLamp/Filament"),powered,5.2 * level)
        _set_emission(main.get_node_or_null("LightingRig/CorridorBulb"),powered,4.0 * level)
        _set_emission(main.get_node_or_null("Exterior/PorchGlass"), powered, 3.0 * level)
    
    func _set_emission(node: Node, enabled: bool, energy: float) -> void:
        var mesh := node as MeshInstance3D
        if mesh == null or mesh.mesh == null:
            return
        var source := mesh.material_override as StandardMaterial3D
        if source != null:
            if not mesh.has_meta("_chapter_emission_initialized"):
                source=source.duplicate() as StandardMaterial3D
                mesh.material_override=source
                mesh.set_meta("_chapter_emission_initialized", true)
            source.emission_enabled=enabled
            source.emission_energy_multiplier=energy if enabled else 0.0
            return
        # Scene-authored fixtures use per-surface overrides, so duplicate those too
        # instead of leaving an unpowered bulb visibly glowing at game start.
        for surface in mesh.mesh.get_surface_count():
            var surface_material := mesh.get_surface_override_material(surface) as StandardMaterial3D
            if surface_material == null:
                surface_material=mesh.mesh.surface_get_material(surface) as StandardMaterial3D
            if surface_material == null:
                continue
            if not mesh.has_meta("_chapter_emission_initialized"):
                surface_material=surface_material.duplicate() as StandardMaterial3D
                mesh.set_surface_override_material(surface,surface_material)
            surface_material.emission_enabled=enabled
            surface_material.emission_energy_multiplier=energy if enabled else 0.0
        mesh.set_meta("_chapter_emission_initialized", true)
    
    func _add_prop(n: String, p: Vector3, prompt: String, message: String, key: String) -> StaticBody3D:
     M README.md
     M docs/CHAPTER1_PROGRESS.md
     M scripts/graphics/graphics.gd
     M scripts/settings.gd
     M scripts/world/storm.gd
    ?? .github/workflows/game-checks.yml
    ?? docs/EPISODE_1_ROADMAP.md
    ?? tools/benchmark_options.gd
    ?? tools/test.sh
    ✓ • 0ms

## Assistant

The baseline captures are running on the AMD GPU. I’m extracting the house builder first, keeping the existing node paths so the interaction tests and graphics tools can catch any changes to the level.

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        for i in {1..35}; do if grep -sq 'low/yard' "$work/before-yardlit.log"; then break; fi; sleep 1; done
        python3 "$work/stage1.py"; head -79 scripts/world/house_builder.gd; bash "$work/check.sh" stage1
    extends RefCounted
    ## One-shot construction. Only the handles below survive assembly.
    ## Keep the original node paths by adding geometry directly to ChapterOne.
    
    const Layout = preload("res://scripts/world/house_layout.gd")
    const InteractableScript = preload("res://scripts/world/chapter_prop.gd")
    const MAT_FLOOR := preload("res://materials/floor_wood.tres")
    const MAT_WALL := preload("res://materials/plaster_wall.tres")
    const MAT_CEILING := preload("res://materials/ceiling_boards.tres")
    const MAT_WOOD := preload("res://materials/furniture_wood.tres")
    const MAT_OUTDOOR_WOOD := preload("res://materials/outdoor_timber.tres")
    const MAT_METAL := preload("res://materials/painted_metal.tres")
    const MAT_BRASS := preload("res://materials/brass.tres")
    const MAT_PAPER := preload("res://materials/paper.tres")
    const MAT_STONE := preload("res://materials/stone.tres")
    const HIDDEN_RADIO_SCENE = preload("res://scenes/interactables/radio.tscn")
    const FAMILY_PHOTO := preload("res://assets/photos/family_photo_1.png")
    const BRIAN_PHOTO := preload("res://assets/photos/brian_photo_1.png")
    
    class Handles:
        var power_lights: Array[OmniLight3D] = []
        var bulb_materials := {}
        var hidden_panel_body: StaticBody3D
        var family_photographs_body: StaticBody3D
        var family_photographs_collision: CollisionShape3D
        var hidden_button_body: StaticBody3D
        var hidden_button_collision: CollisionShape3D
        var spare_fuse_body: StaticBody3D
        var hidden_radio: Radio
        var fuse_box: StaticBody3D
        var installed_fuse: Node3D
        var switch_handle: MeshInstance3D
    
    var house := Handles.new()
    var chapter: Node3D
    static var _cylinder_cache: Dictionary = {}
    static var _sphere_cache: Dictionary = {}
    static var _box_mesh_cache: Dictionary = {}
    var generated_materials: Dictionary = {}
    
    func build(parent: Node3D) -> Handles:
        chapter = parent
        _build_wings()
        # Finish static geometry before adding any removable or moving props.
        var surfaces: Array[MeshInstance3D] = []
        for mesh in chapter.find_children("*", "MeshInstance3D", true, false):
            if not mesh.is_queued_for_deletion() and not mesh.is_in_group("no_batch"):
                surfaces.append(mesh)
        StaticMeshBatcher.batch_meshes(chapter, surfaces, "BatchedChapterOne")
        _build_props()
        return house
    
    func _build_props() -> void:
        _add_prop("Clock", Vector3(2.65, 1.4, -1.5), "Examinar el reloj", "El reloj está detenido. La casa parece llevar mucho tiempo sin electricidad.", "hall_explored")
        house.family_photographs_body = _add_prop("Family photographs", Vector3(2.88, 1.55, -5.15), "Examinar la foto familiar", "", "photographs_examined")
        _add_prop("Brian photograph", Vector3(2.88, 1.55, -3.65), "Examinar la foto del río", "", "brian_photo")
        house.hidden_button_body = _add_prop("Hidden button", Vector3(2.92, 1.55, -5.15), "Presionar el botón", "", "hidden_button")
        house.spare_fuse_body = _add_prop("Spare fuse", Vector3(-2.68, 0.798, -1.0), "Tomar el fusible", "", "fuse_found")
        house.fuse_box = _add_prop("Fuse box", Vector3(-2.57, 1.5, -6.6), "Revisar la caja de fusibles", "", "fuse_box")
        _add_prop("Research notebook", Layout.DESK + Vector3(-.2,.835,.35), "Leer el cuaderno", "", "research_note_read")
        house.hidden_radio = HIDDEN_RADIO_SCENE.instantiate() as Radio
        house.hidden_radio.name="HiddenShortwaveRadio"
        house.hidden_radio.position=Layout.DESK + Vector3(.65,.83,-.4)
        chapter.add_child(house.hidden_radio)
        house.hidden_panel_body = _add_prop("Hidden panel", Vector3(3.075, 1.05, -6.5), "Examinar el panel", "", "hidden_access_revealed")
        _add_prop("Basement stair", Vector3(7.1, -0.74, -6.5), "Bajar los últimos escalones", "", "chapter_completed")
        _add_prop("Keys", Vector3(2.95, 1.28, 1.25), "Examinar los llaveros", "Las llaves de los dos. Papá nunca salía sin las suyas.", "keys")
        _add_prop("Dinner", Layout.TABLE + Vector3.UP*.865, "Examinar la mesa", "Dos platos. El café está frío. Ni siquiera levantaron la mesa.", "dinner")
        house.installed_fuse = Node3D.new()
        house.installed_fuse.visible = false
        house.fuse_box.add_child(house.installed_fuse)
        _build_fuse(house.installed_fuse)
    
    func _wall(n: String, x: float, z: float, w: float, d: float, bottom := 0.0) -> void:
        _box(n, Vector3(x,(Layout.HEIGHT+bottom)/2,z), Vector3(w,Layout.HEIGHT-bottom,d),MAT_WALL)
        if bottom != 0:
            return
        for trim in [Vector2(.06,.12),Vector2(2.69,.07)]:
            _add_box_visual(chapter,n+"Trim",Vector3(x,trim.x,z),Vector3(w+.04,trim.y,d+.04),MAT_WOOD)
    [chapter1] PASS
    [house] PASS
    [reveal] PASS
    [arrival] PASS
    [ux-regressions] RESULT: PASS
    [graphics] RESULT: PASS (all checks green)
    [storm] PASS
    ✓ • 6.91s

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr; export XDG_DATA_HOME="$work/data-before"
        for view in main mainlit yard yardlit; do
         args=()
         if [[ "$view" == yard* ]]; then args+=(--arrival); fi
         if [[ "$view" == *lit ]]; then args+=(--powered); fi
         timeout 180 godot --path . --resolution 1280x720 --fixed-fps 60 -s res://tools/capture_graphics.gd -- --out="$work/before-$view" --presets=low,medium,high "${args[@]}" > "$work/before-$view.log" 2>&1 || { tail -30 "$work/before-$view.log"; exit 1; }
         head -6 "$work/before-$view.log"; tail -1 "$work/before-$view.log"
        done
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    Vulkan 1.4.354 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics (RADV RENOIR)
    
    [capture] adapter: AMD Radeon Graphics (RADV RENOIR) | renderer: forward_plus
    [capture] low/lamp_desk -> /tmp/tlf-foundation.HyAwsuDr/before-main/low_lamp_desk_off.png  mean=0.246 p05=0.114 p95=0.430  (1280x720)
    [capture] low/lamp_desk -> /tmp/tlf-foundation.HyAwsuDr/before-main/low_lamp_desk_on.png  mean=0.258 p05=0.116 p95=0.464  (1280x720)
    [capture] done -> /tmp/tlf-foundation.HyAwsuDr/before-main
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    Vulkan 1.4.354 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics (RADV RENOIR)
    
    [capture] adapter: AMD Radeon Graphics (RADV RENOIR) | renderer: forward_plus
    [capture] low/lamp_desk -> /tmp/tlf-foundation.HyAwsuDr/before-mainlit/low_lamp_desk_off.png  mean=0.434 p05=0.248 p95=0.627  (1280x720)
    [capture] low/lamp_desk -> /tmp/tlf-foundation.HyAwsuDr/before-mainlit/low_lamp_desk_on.png  mean=0.438 p05=0.249 p95=0.636  (1280x720)
    [capture] done -> /tmp/tlf-foundation.HyAwsuDr/before-mainlit
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    Vulkan 1.4.354 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics (RADV RENOIR)
    
    [capture] adapter: AMD Radeon Graphics (RADV RENOIR) | renderer: forward_plus
    [capture] low/yard -> /tmp/tlf-foundation.HyAwsuDr/before-yard/low_yard_off.png  mean=0.130 p05=0.052 p95=0.189  (1280x720)
    [capture] low/yard -> /tmp/tlf-foundation.HyAwsuDr/before-yard/low_yard_on.png  mean=0.137 p05=0.052 p95=0.208  (1280x720)
    [capture] done -> /tmp/tlf-foundation.HyAwsuDr/before-yard
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    Vulkan 1.4.354 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics (RADV RENOIR)
    
    [capture] adapter: AMD Radeon Graphics (RADV RENOIR) | renderer: forward_plus
    [capture] low/yard -> /tmp/tlf-foundation.HyAwsuDr/before-yardlit/low_yard_off.png  mean=0.136 p05=0.011 p95=0.233  (1280x720)
    [capture] low/yard -> /tmp/tlf-foundation.HyAwsuDr/before-yardlit/low_yard_on.png  mean=0.141 p05=0.013 p95=0.237  (1280x720)
    [capture] done -> /tmp/tlf-foundation.HyAwsuDr/before-yardlit
    ✓ • 1m 21s

## Activity

    $ cat tools/test.sh; cat .github/workflows/game-checks.yml; cat tools/benchmark_options.gd; cat scripts/world/chapter_one.gd | head -200
    #!/usr/bin/env bash
    # Run from any directory. Pass short suite names to select a subset.
    set -euo pipefail
    
    suites=(arrival storm house chapter_one ux_regressions reveal graphics phase1 benchmark foundation intro_voice)
    if [[ ${1:-} == -h || ${1:-} == --help ]]; then
        echo "Usage: tools/test.sh [suite ...]"
        echo "Suites: ${suites[*]}"
        echo "Set GODOT for a custom editor and TEST_LOG_DIR for persistent logs."
        exit 0
    fi
    if (( $# == 0 )); then
        set -- "${suites[@]}"
    fi
    for suite in "$@"; do
        if [[ -z $suite || $suite == *[!a-z0-9_]* || " ${suites[*]} " != *" $suite "* ]]; then
            echo "Unknown test suite '$suite'. Choose from: ${suites[*]}" >&2
            exit 2
        fi
    done
    
    root=$(cd "$(dirname "$0")/.." && pwd)
    godot=${GODOT:-godot}
    for executable in "$godot" timeout; do
        if ! command -v "$executable" >/dev/null; then
            echo "Cannot find $executable on PATH." >&2
            exit 2
        fi
    done
    logs=${TEST_LOG_DIR:-$(mktemp -d "${TMPDIR:-/tmp}/tlf-logs.XXXXXXXX")}
    mkdir -p "$logs"
    echo "Test logs: $logs"
    scratch=$(mktemp -d "${TMPDIR:-/tmp}/tlf-tests.XXXXXXXX")
    trap 'rm -rf -- "$scratch"' EXIT
    export XDG_DATA_HOME="$scratch/data" XDG_CONFIG_HOME="$scratch/config" XDG_CACHE_HOME="$scratch/cache"
    export TMPDIR="$scratch"
    export HOME="$scratch/home"
    mkdir -p "$HOME"
    
    run_check() {
        local name=$1 seconds=$2 status=0
        shift 2
        local log="$logs/$name.log"
        echo "Running $name"
        timeout --kill-after=5 "$seconds" "$godot" --headless --path "$root" "$@" >"$log" 2>&1 || status=$?
        # Some Godot script errors do not set the process exit code.
        if (( status != 0 )) || grep -Eq '(SCRIPT ERROR|ERROR):' "$log"; then
            cat "$log" >&2
            echo "Failed $name (Godot status $status). See $log" >&2
            return 1
        fi
        echo "Passed $name"
    }
    
    run_check import 300 --import
    for suite in "$@"; do
        timing=(--fixed-fps 60)
        # Video and voice clocks in the intro must advance in real time.
        if [[ $suite == intro_voice ]]; then timing=(); fi
        run_check "$suite" 60 "${timing[@]}" -s "res://tests/${suite}_check.gd"
    done
    name: Game checks
    
    on:
      pull_request:
      push:
        branches: [main]
    
    permissions:
      contents: read
    
    jobs:
      godot:
        runs-on: ubuntu-24.04
        timeout-minutes: 15
        steps:
          - uses: actions/checkout@v4
    
          - name: Install Godot 4.8 stable
            working-directory: ${{ runner.temp }}
            run: |
              curl --fail --location --retry 3 --output godot.zip \
                https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip
              unzip -q godot.zip Godot_v4.8-stable_linux.x86_64
              echo '282e94c68452b889e85f8ce42bc08ddc3bab8fce0633c567ddd4856c02e1942a  Godot_v4.8-stable_linux.x86_64' | sha256sum -c -
              echo "GODOT=$RUNNER_TEMP/Godot_v4.8-stable_linux.x86_64" >> "$GITHUB_ENV"
    
          - name: Import and test the game
            run: tools/test.sh
            env:
              TEST_LOG_DIR: ${{ runner.temp }}/game-checks
    
          - name: Upload Godot logs on failure
            if: failure()
            uses: actions/upload-artifact@v4
            with:
              name: game-checks
              path: ${{ runner.temp }}/game-checks/*.log
    extends RefCounted
    ## Validate benchmark arguments before making changes to the rendering device.
    
    const Profiles = preload("res://scripts/graphics/quality_profiles.gd")
    const SettingsScript = preload("res://scripts/settings.gd")
    const LIMITS := {
        "msaa_3d": [0, Viewport.MSAA_MAX - 1],
        "screen_space_aa": [0, Viewport.SCREEN_SPACE_AA_MAX - 1],
        "anisotropic_filtering_level": [0, 4],
        "shadow_filter_quality": [0, RenderingServer.SHADOW_QUALITY_MAX - 1],
        "omni_shadow_mode": [0, 1],
        "ssao_quality": [0, RenderingServer.ENV_SSAO_QUALITY_ULTRA],
        "rain_streaks": [0, Profiles.PROFILES[Profiles.HIGH].rain_streaks],
        "grain_strength": [0.0, 0.1],
        "vignette_strength": [0.0, 0.6],
        "shadow_softness": [0.0, 4.0],
        "volumetric_fog_size": [8, 512],
    }
    
    var out_path := "user://perf_report.json"
    var presets := PackedStringArray(["low", "medium", "high"])
    var size := Vector2i(1280, 720)
    var render_scale := 1.0
    var warmup := 10
    var samples := 60
    var storm_seed := 317
    var live_storm := false
    var overrides := {}
    
    ## Returns an error for invalid input. An empty string means the run can start.
    func parse(args: PackedStringArray) -> String:
        for arg in args:
            if arg == "--live-storm":
                live_storm = true
                continue
            var pair := arg.split("=", true, 1)
            if pair.size() != 2 or pair[1].is_empty():
                return "Expected --option=value, got '%s'" % arg
            var value := pair[1]
            match pair[0]:
                "--out":
                    out_path = value
                "--presets":
                    presets = value.split(",")
                    for preset in presets:
                        if not Profiles.PROFILES.has(preset) or presets.count(preset) > 1:
                            return "Unknown or repeated preset '%s'" % preset
                "--size":
                    var dimensions := value.split("x")
                    if dimensions.size() != 2 or not _integer(dimensions[0], 320, 16384) \
                            or not _integer(dimensions[1], 240, 16384):
                        return "Expected --size=WIDTHxHEIGHT between 320x240 and 16384x16384"
                    size = Vector2i(int(dimensions[0]), int(dimensions[1]))
                "--scale":
                    if not value.is_valid_float() or not float(value) in SettingsScript.RENDER_SCALES:
                        return "Expected --scale=1, 0.75 or 0.5"
                    render_scale = float(value)
                "--warmup", "--samples", "--seed":
                    var maximum := 2147483647 if pair[0] == "--seed" else 1000000
                    if not _integer(value, 1 if pair[0] == "--samples" else 0, maximum):
                        return "Invalid integer or out of range: %s" % arg
                    match pair[0]:
                        "--warmup": warmup = int(value)
                        "--samples": samples = int(value)
                        "--seed": storm_seed = int(value)
                "--no":
                    for key in value.split(","):
                        var error := _override(key, "0")
                        if not error.is_empty():
                            return error
                "--set":
                    var assignment := value.split("=", true, 1)
                    if assignment.size() != 2:
                        return "Expected --set=KEY=VALUE"
                    var error := _override(assignment[0], assignment[1])
                    if not error.is_empty():
                        return error
                _:
                    return "Unknown benchmark option '%s'" % pair[0]
        return ""
    
    func _integer(raw: String, minimum: int, maximum: int) -> bool:
        return raw.is_valid_int() and raw.length() <= 10 and int(raw) >= minimum and int(raw) <= maximum
    
    func _override(key: String, raw: String) -> String:
        if overrides.has(key):
            return "Repeated quality override '%s'" % key
        var default_value: Variant = Profiles.PROFILES[Profiles.MEDIUM].get(key)
        if default_value is bool:
            if raw not in ["true", "false", "1", "0"]:
                return "Expected a boolean for '%s'" % key
            overrides[key] = raw in ["true", "1"]
        elif key in ["positional_shadow_atlas_size", "directional_shadow_size"]:
            if not _integer(raw, 256, 8192) or nearest_po2(int(raw)) != int(raw):
                return "Expected a power of two from 256 to 8192 for '%s'" % key
            overrides[key] = int(raw)
        elif LIMITS.has(key):
            var bounds: Array = LIMITS[key]
            if default_value is int and _integer(raw, bounds[0], bounds[1]):
                overrides[key] = int(raw)
            elif default_value is float and raw.is_valid_float() \
                    and float(raw) >= bounds[0] and float(raw) <= bounds[1]:
                overrides[key] = float(raw)
            else:
                return "Expected a %s in %s for '%s'" % [type_string(typeof(default_value)), bounds, key]
        else:
            return "Unknown or unsupported quality key '%s'" % key
        return ""
    extends Node3D
    ## Chapter one extension. All narrative props use the project's interact(actor)
    ## contract; chapter flags live here so revisits and repeated inspection are safe.
    
    const Layout = preload("res://scripts/world/house_layout.gd")
    var last_safe := Layout.START
    var entered_house := false
    var recoveries := 0
    const HouseBuilder = preload("res://scripts/world/house_builder.gd")
    var house: HouseBuilder.Handles
    var hidden_radio: Radio:
        get: return house.hidden_radio
    var power_lights: Array[OmniLight3D]:
        get: return house.power_lights
    
    const CHAPTER_TRANSMISSION = preload("res://resources/transmissions/chapter_one_call.tres")
    const Intro := preload("res://scripts/menu/intro_cinematic.gd")
    const THOUGHTS := {
        "recap": [preload("res://assets/audio/thoughts/recap.wav"), "Esa mujer no dijo quién era, pero sabía mi nombre. Me pidió que viniera a la casa... que hay algo que tengo que encontrar."],
        "spare": [preload("res://assets/audio/thoughts/spare.wav"), "Ni una luz en toda la casa. Si saltó un fusible, papá siempre dejaba alguno de repuesto."],
        "spare_room": [preload("res://assets/audio/thoughts/spare_room.wav"), "En el cuarto de la entrada había un escritorio... tal vez quedó alguno ahí."],
        "kitchen": [preload("res://assets/audio/thoughts/kitchen.wav"), "Creo que la caja de fusibles estaba en la cocina."],
        "sound": [preload("res://assets/audio/thoughts/sound.wav"), "Esa voz salió de una radio... venía del fondo."],
        "study": [preload("res://assets/audio/thoughts/study.wav"), "Al final del pasillo está el estudio de papá. Debe haber salido de ahí."],
        "notes": [preload("res://assets/audio/thoughts/notes.wav"), "Si estaban buscando algo en esa radio, papá seguro lo dejó anotado."],
        "notebook": [preload("res://assets/audio/thoughts/notebook.wav"), "Sobre el escritorio había un cuaderno abierto... tal vez anotaron algo ahí."],
        "parents": [preload("res://assets/audio/thoughts/parents.wav"), "Esta es la letra de papá. Y estas notas al margen son de mamá... los dos estaban siguiendo la misma señal."],
        "number": [preload("res://assets/audio/thoughts/number.wav"), "¿Por qué anotaron los dos exactamente la misma frecuencia?"],
        "photo": [preload("res://assets/audio/thoughts/photo.wav"), "¿Cómo puede saber que esa foto sigue colgada en el pasillo?"],
        "seen": [preload("res://assets/audio/thoughts/seen.wav"), "Esa foto... la acabo de ver colgada en el pasillo."],
        "frame": [preload("res://assets/audio/thoughts/frame.wav"), "¿Qué podría haber escondido detrás de un marco en el pasillo?"],
        "switch": [preload("res://assets/audio/thoughts/switch.wav"), "Había un botón escondido detrás del marco..."],
        "stairs": [preload("res://assets/audio/thoughts/stairs.wav"), "Nunca supe que hubiera algo detrás de esa pared..."],
        "descend": [preload("res://assets/audio/thoughts/descend.wav"), "Si escondieron esta bajada así, lo que buscaban tiene que estar abajo."],
        "power_hint": [preload("res://assets/audio/thoughts/power_hint.wav"), "Esto debería servir. Solo falta encontrar la caja de fusibles."],
        "frequency_hint": [preload("res://assets/audio/thoughts/frequency_hint.wav"), "Habría que probar en el dial ese ochenta y ocho coma siete que marcaron."],
        "button_hint": [preload("res://assets/audio/thoughts/button_hint.wav"), "Ese botón no está puesto por nada... tendría que probar qué acciona."],
    }
    const HINTS := {
        "fuse": ["spare", "spare_room"],
        "power": ["power_hint", "kitchen"],
        "study": ["sound", "study"],
        "notes": ["notes", "notebook"],
        "tune": ["number", "frequency_hint"],
        "photo": ["photo", "frame"],
        "button": ["switch", "button_hint"],
        "stairs": ["stairs", "descend"],
    }
    var hint_objective := ""
    var hint_elapsed := 0.0
    var hint_level := 0
    const FAMILY_PHOTO = HouseBuilder.FAMILY_PHOTO
    const BRIAN_PHOTO = HouseBuilder.BRIAN_PHOTO
    const PHOTO_VIEW := preload("res://scenes/interactables/photo_view.tscn")
    var photo_view: CanvasLayer
    var can_move_frame := false
    var saw_brian_photo := false
    var saw_photo := false
    @onready var player_body: PlayerController = get_parent().get_node("Player")
    @onready var hud: PlayerHud = player_body.get_node("UI")
    
    var flags := {"first_warning_heard": false,
        "hall_explored": false, "fuse_found": false, "power_restored": false,
        "study_discovered": false, "research_note_read": false,
        "radio_tuning_unlocked": false, "correct_frequency_found": false,
        "photographs_examined": false, "hidden_button_found": false,
        "hidden_access_revealed": false, "chapter_completed": false}
    var radio_open := false
    var tuned_frequency := 87.5
    var radio_panel: PanelContainer
    var radio_readout: Label
    var radio_meter: ProgressBar
    
    func _ready() -> void:
        add_to_group("chapter_progression")
        house = HouseBuilder.new().build(self)
        _set_scene_lighting(false)
        last_safe = player_body.position
        if Layout.inside(player_body.position):
            _enter_house()
        else:
            _arrival_guidance()
    
    func _arrival_guidance() -> void:
        await get_tree().create_timer(.8, false).timeout
        if not entered_house and not Intro.recap_pending:
            player_body.narrate_thought(preload("res://assets/audio/thoughts/return_home.wav"),
                    "Nunca pensé que fuera a volver a esta casa.")
    
    func _enter_house() -> void:
        entered_house = true
        _show_initial_guidance.call_deferred()
    
    func _show_initial_guidance() -> void:
        if Intro.recap_pending:
            Intro.recap_pending = false
            _think("recap")
            var recap_stream := THOUGHTS.recap[0] as AudioStream
            var wait_time := maxf(2.5, recap_stream.get_length() + 0.7) if recap_stream else 9.0
            await get_tree().create_timer(wait_time, false).timeout
        else:
            await get_tree().create_timer(0.8, false).timeout
        if Layout.inside(player_body.position) and not flags.fuse_found and hud.active_message_text.is_empty():
            hud.show_message("WASD: moverte · mouse: mirar · F: linterna · E: interactuar.", 4.0)
    
    func _think(key: String) -> void:
        var thought: Array = THOUGHTS[key]
        player_body.narrate_thought(thought[0], thought[1])
    
    func _objective() -> String:
        if not flags.fuse_found: return "fuse"
        if not flags.power_restored: return "power"
        if not flags.first_warning_heard: return ""
        if not flags.study_discovered: return "study"
        if not flags.research_note_read: return "notes"
        if not flags.correct_frequency_found: return "tune"
        if not flags.photographs_examined: return "photo"
        if not flags.hidden_access_revealed: return "button"
        return "stairs"
    
    func _process(delta: float) -> void:
        if flags.chapter_completed or not entered_house or not Layout.inside(player_body.position):
            return
        if Layout.STUDY.has_point(Vector2(player_body.position.x, player_body.position.z)):
            flags.study_discovered = true
        var objective := _objective()
        if objective != hint_objective:
            hint_objective = objective
            hint_elapsed = 0.0
            hint_level = 0
        if photo_view or objective.is_empty() or hint_level >= 2 or is_instance_valid(reveal):
            return
        if not hud.active_message_text.is_empty() or hidden_radio.voice_player.playing or player_body.thought_voice.playing:
            return
        hint_elapsed += delta
        if hint_elapsed >= 45.0:
            var key: String = HINTS[objective][hint_level]
            _think("seen" if key == "photo" and saw_photo else key)
            hint_elapsed = 0.0
            hint_level += 1
    
    func on_first_warning() -> void:
        if flags.first_warning_heard or not flags.power_restored:
            return
        flags.first_warning_heard=true
        var lamp:=get_parent().get_node_or_null("CeilingLamp/Light") as OmniLight3D
        if lamp:
            var tween:=create_tween()
            tween.tween_property(lamp,"light_energy",0.15,0.1)
            tween.tween_property(lamp,"light_energy",2.7,0.12).set_delay(0.12)
            tween.tween_property(lamp,"light_energy",0.0,0.08).set_delay(0.4)
            tween.tween_property(lamp,"light_energy",2.7,0.7).set_delay(0.3)
    
    func _play_first_warning_after_power() -> void:
        await get_tree().create_timer(1.0, false).timeout
        if not is_inside_tree() or not flags.power_restored or flags.first_warning_heard:
            return
        if is_instance_valid(hidden_radio):
            hidden_radio.play_first_warning()
            _start_reveal()
    
    func on_hidden_radio_interacted() -> void:
        flags.study_discovered = true
        if not flags.power_restored:
            hud.show_message("El receptor está apagado.")
        elif not flags.first_warning_heard:
            hud.show_message("Se oye un zumbido.")
        elif not flags.research_note_read:
            hud.show_message("Hay marcas a lápiz en el dial. ¿Dónde anotaron las frecuencias?")
        elif flags.correct_frequency_found:
            hud.show_message("La señal se perdió." if flags.photographs_examined else CHAPTER_TRANSMISSION.subtitles)
        else:
            _open_radio()
    
    func _input(event: InputEvent) -> void:
        if photo_view:
            if event.is_action_pressed("interact") or event.is_action_pressed("ui_cancel"):
                _close_photo(event.is_action_pressed("interact"))
                get_viewport().set_input_as_handled()
            return
        if is_instance_valid(reveal):
            if event is InputEventKey and event.pressed and event.keycode in [KEY_SPACE, KEY_ENTER]:
                _finish_reveal()
                get_viewport().set_input_as_handled()
            return
        if not radio_open:
            return
        if event is InputEventKey and event.pressed and not event.echo:
            if event.keycode == KEY_LEFT or event.keycode == KEY_A:
                tuned_frequency = maxf(87.5, tuned_frequency - 0.1)
                _update_radio_feedback()
                get_viewport().set_input_as_handled()
            elif event.keycode == KEY_RIGHT or event.keycode == KEY_D:
                tuned_frequency = minf(90.0, tuned_frequency + 0.1)
                _update_radio_feedback()
                get_viewport().set_input_as_handled()
            elif event.keycode == KEY_ESCAPE or event.keycode == KEY_ENTER:
                _close_radio()
                get_viewport().set_input_as_handled()
    
    ✓ • 0ms

## Activity

    $ rg -n 'flags|saw_|can_move|_reveal_hidden|_transmission' scripts/world/chapter_one.gd; cat scripts/world/house_builder.gd | grep -nE 'house\.|chapter\.'|tail -32; cat scenes/interactables/photo_view.tscn; cat tools/benchmark_perf.gd | head -55; ls -l /tmp/tlf-foundation.HyAwsuDr
    3:## contract; chapter flags live here so revisits and repeated inspection are safe.
    56:var can_move_frame := false
    57:var saw_brian_photo := false
    58:var saw_photo := false
    62:var flags := {"first_warning_heard": false,
    103:    if Layout.inside(player_body.position) and not flags.fuse_found and hud.active_message_text.is_empty():
    111:    if not flags.fuse_found: return "fuse"
    112:    if not flags.power_restored: return "power"
    113:    if not flags.first_warning_heard: return ""
    114:    if not flags.study_discovered: return "study"
    115:    if not flags.research_note_read: return "notes"
    116:    if not flags.correct_frequency_found: return "tune"
    117:    if not flags.photographs_examined: return "photo"
    118:    if not flags.hidden_access_revealed: return "button"
    122:    if flags.chapter_completed or not entered_house or not Layout.inside(player_body.position):
    125:        flags.study_discovered = true
    138:        _think("seen" if key == "photo" and saw_photo else key)
    143:    if flags.first_warning_heard or not flags.power_restored:
    145:    flags.first_warning_heard=true
    156:    if not is_inside_tree() or not flags.power_restored or flags.first_warning_heard:
    163:    flags.study_discovered = true
    164:    if not flags.power_restored:
    166:    elif not flags.first_warning_heard:
    168:    elif not flags.research_note_read:
    170:    elif flags.correct_frequency_found:
    171:        hud.show_message("La señal se perdió." if flags.photographs_examined else CHAPTER_TRANSMISSION.subtitles)
    289:    can_move_frame = family and flags.correct_frequency_found and not flags.hidden_button_found
    292:        saw_photo = true
    295:        saw_brian_photo = true
    297:    if saw_photo and saw_brian_photo:
    300:    photo_view.get_node("Action").text = "[E] Mover el marco     [Esc] Volver" if can_move_frame else "[E] Volver"
    306:    if confirm and can_move_frame:
    307:        flags.photographs_examined = true
    308:        _reveal_hidden_button()
    312:    if flags.chapter_completed:
    316:            if flags.power_restored:
    318:            elif flags.fuse_found:
    320:                flags.power_restored = true
    327:            if flags.fuse_found: return
    328:            flags.fuse_found = true
    332:            flags.study_discovered = true
    333:            if not flags.first_warning_heard:
    335:            elif not flags.research_note_read:
    336:                flags.research_note_read = true
    337:                flags.radio_tuning_unlocked = true
    347:            if not flags.hidden_button_found or flags.hidden_access_revealed: return
    348:            _reveal_hidden_access()
    353:            if not flags.hidden_access_revealed: return
    354:            flags.chapter_completed = true
    359:            flags.hall_explored = true
    363:func _reveal_hidden_access() -> void:
    364:    flags.hidden_access_revealed=true
    388:func _reveal_hidden_button() -> void:
    389:    if flags.hidden_button_found:
    391:    flags.hidden_button_found=true
    436:    if locked and not flags.correct_frequency_found and _transmission_conditions_met():
    437:        flags.correct_frequency_found=true
    439:            hidden_radio.play_transmission(str(CHAPTER_TRANSMISSION.get("subtitles")))
    442:func _transmission_conditions_met() -> bool:
    443:    for flag in CHAPTER_TRANSMISSION.get("required_flags") as PackedStringArray:
    444:        if not bool(flags.get(flag, false)):
    57:    house.hidden_button_body = _add_prop("Hidden button", Vector3(2.92, 1.55, -5.15), "Presionar el botón", "", "hidden_button")
    58:    house.spare_fuse_body = _add_prop("Spare fuse", Vector3(-2.68, 0.798, -1.0), "Tomar el fusible", "", "fuse_found")
    59:    house.fuse_box = _add_prop("Fuse box", Vector3(-2.57, 1.5, -6.6), "Revisar la caja de fusibles", "", "fuse_box")
    61:    house.hidden_radio = HIDDEN_RADIO_SCENE.instantiate() as Radio
    62:    house.hidden_radio.name="HiddenShortwaveRadio"
    63:    house.hidden_radio.position=Layout.DESK + Vector3(.65,.83,-.4)
    64:    chapter.add_child(house.hidden_radio)
    65:    house.hidden_panel_body = _add_prop("Hidden panel", Vector3(3.075, 1.05, -6.5), "Examinar el panel", "", "hidden_access_revealed")
    69:    house.installed_fuse = Node3D.new()
    70:    house.installed_fuse.visible = false
    71:    house.fuse_box.add_child(house.installed_fuse)
    72:    _build_fuse(house.installed_fuse)
    135:        chapter.add_child(guard)
    147:        chapter.add_child(chair)
    177:    var collision:=CollisionShape3D.new(); var shape:=BoxShape3D.new(); shape.size=s; collision.shape=shape; body.add_child(collision); chapter.add_child(body)
    191:    chapter.add_child(light)
    192:    house.power_lights.append(light)
    194:    if not house.bulb_materials.has(zone):
    201:        house.bulb_materials[zone] = power_bulb_material
    206:    bulb.material_override=house.bulb_materials[zone]
    208:    chapter.add_child(bulb)
    253:        house.family_photographs_collision=col
    255:        house.hidden_button_collision=col
    257:    chapter.add_child(prop)
    299:    house.switch_handle = _add_box_visual(prop,"Handle",Vector3(-.29,-.1,.125),Vector3(.018,.11,.035),MAT_BRASS,Vector3(0,0,-.14))
    405:    collision.position=Vector3(0,.77,0); collision.shape=shape; table.add_child(collision); chapter.add_child(table)
    409:    var counter := StaticBody3D.new(); counter.name="KitchenCounter"; counter.position=Vector3(-.9,0,-2.84); chapter.add_child(counter)
    450:    var notebook := Node3D.new(); notebook.name="KitchenNotebook"; notebook.position=Layout.TABLE + Vector3(.02,.834,-.03); chapter.add_child(notebook)
    454:    var mug := Node3D.new(); mug.name="KitchenMug"; mug.position=Layout.TABLE + Vector3(.62,.815,-.28); chapter.add_child(mug)
    460:    plate.mesh=plate_mesh; plate.material_override=_mat(Color(.45,.41,.34),.83); chapter.add_child(plate)
    477:    collision.position=Vector3(0,.78,0); collision.shape=shape; desk.add_child(collision); chapter.add_child(desk)
    502:    chapter.add_child(ramp_body)
    [gd_scene format=3]
    
    [node name="PhotoView" type="CanvasLayer"]
    layer = 15
    
    [node name="Shade" type="ColorRect" parent="."]
    anchor_right = 1.0
    anchor_bottom = 1.0
    color = Color(0.018, 0.015, 0.012, 0.91)
    
    [node name="Print" type="TextureRect" parent="."]
    anchor_left = 0.05
    anchor_right = 0.95
    anchor_top = 0.04
    anchor_bottom = 0.78
    expand_mode = 1
    stretch_mode = 5
    
    [node name="Caption" type="Label" parent="."]
    anchor_left = 0.05
    anchor_right = 0.95
    anchor_top = 0.79
    anchor_bottom = 0.91
    horizontal_alignment = 1
    vertical_alignment = 1
    autowrap_mode = 3
    theme_override_font_sizes/font_size = 21
    theme_override_colors/font_color = Color(0.95, 0.9, 0.8, 1)
    
    [node name="Action" type="Label" parent="."]
    anchor_right = 1.0
    anchor_top = 0.91
    anchor_bottom = 0.99
    horizontal_alignment = 1
    vertical_alignment = 1
    theme_override_colors/font_color = Color(0.78, 0.73, 0.65, 1)
    extends SceneTree
    ## Windowed performance capture for arrival and Chapter One.
    ## Run with: godot --path . -s res://tools/benchmark_perf.gd -- --size=1280x720 --presets=low,medium,high
    ## --size selects the measured window resolution (defaults to 1280x720).
    ## --scale selects the 3D render scale (defaults to 1.0; e.g. 0.75 with FSR).
    ## --no=ssao,glow forces those quality-profile keys off for the run.
    ## --set=positional_shadow_atlas_size=1024 overrides profile keys to a value.
    
    const ARRIVAL_SCENE := "res://scenes/main/arrival.tscn"
    const AudioTeardown = preload("res://scripts/audio_teardown.gd")
    const MAIN_SCENE := "res://scenes/main/main.tscn"
    const GRAPHICS_POSES := preload("res://tools/graphics_poses.gd")
    const POSES: Dictionary = GRAPHICS_POSES.POSES
    const WARMUP_FRAMES := 10
    const SAMPLED_FRAMES := 60
    const SAMPLE_KEYS := ["frame_times_ms", "cpu_render_ms", "gpu_render_ms", "draw_calls", "objects", "primitives", "video_mem_bytes"]
    
    var _latest_delta := 0.0
    var _out_path := "user://perf_report.json"
    var _presets: Array[String] = ["low", "medium", "high"]
    var _size := Vector2i(1280, 720)
    var _render_scale := 1.0
    var _disable: Array[String] = []
    var _set: Dictionary = {}
    
    func _initialize() -> void:
        _parse_args()
        if DisplayServer.get_name() == "headless":
            push_error("The performance benchmark requires a windowed rendering device.")
            quit(2)
            return
        call_deferred("_run")
    
    func _process(delta: float) -> bool:
        _latest_delta = delta
        return false
    
    func _parse_args() -> void:
        for arg: String in OS.get_cmdline_user_args():
            var value := arg.get_slice("=", 1)
            if arg.begins_with("--out="):
                _out_path = value
            elif arg.begins_with("--presets="):
                _presets.clear()
                for preset: String in value.split(",", false):
                    if preset in ["low", "medium", "high"]:
                        _presets.append(preset)
                if _presets.is_empty():
                    _presets = ["low", "medium", "high"]
            elif arg.begins_with("--size="):
                var width := int(value.get_slice("x", 0))
                var height := int(value.get_slice("x", 1))
                if width >= 320 and height >= 240:
                    _size = Vector2i(width, height)
            elif arg.begins_with("--scale="):
    total 120
    drwxrwxr-x 2 lucho lucho  1240 Dec 18 23:56 before-main
    -rw-rw-r-- 1 lucho lucho  8535 Dec 18 23:56 before-main.log
    drwxrwxr-x 2 lucho lucho  1240 Dec 18 23:56 before-mainlit
    -rw-rw-r-- 1 lucho lucho  8718 Dec 18 23:56 before-mainlit.log
    drwxrwxr-x 2 lucho lucho   520 Dec 18 23:57 before-yard
    -rw-rw-r-- 1 lucho lucho  3357 Dec 18 23:57 before-yard.log
    drwxrwxr-x 2 lucho lucho   520 Dec 18 23:57 before-yardlit
    -rw-rw-r-- 1 lucho lucho  3432 Dec 18 23:57 before-yardlit.log
    drwxrwxr-x 3 lucho lucho    60 Dec 18 23:57 check-data
    -rw-rw-r-- 1 lucho lucho   408 Dec 18 23:57 check.sh
    drwxrwxr-x 3 lucho lucho    60 Dec 18 23:55 data-before
    -rw-rw-r-- 1 lucho lucho 51471 Dec 18 23:56 orig.gd
    -rw-rw-r-- 1 lucho lucho    86 Dec 18 23:57 stage1-arrival.log
    -rw-rw-r-- 1 lucho lucho    87 Dec 18 23:57 stage1-chapter_one.log
    -rw-rw-r-- 1 lucho lucho   114 Dec 18 23:57 stage1-graphics.log
    -rw-rw-r-- 1 lucho lucho   320 Dec 18 23:57 stage1-house.log
    -rw-rw-r-- 1 lucho lucho    85 Dec 18 23:57 stage1-reveal.log
    -rw-rw-r-- 1 lucho lucho    84 Dec 18 23:57 stage1-storm.log
    -rw-rw-r-- 1 lucho lucho   101 Dec 18 23:57 stage1-ux_regressions.log
    -rw-rw-r-- 1 lucho lucho  3033 Dec 18 23:57 stage1.py
    ✓ • 0ms

## Activity

    • Interacted with `/root/f1`

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        cat > scripts/world/chapter_state.gd <<'GD'
        extends RefCounted
        ## One instance per playthrough. Only successful transitions produce world effects.
        
        # Discoveries survive returning to rooms or inspecting the same prop again.
        var entered_house := false
        var hall_explored := false
        var fuse_found := false
        var first_warning_heard := false
        var study_discovered := false
        var research_note_read := false
        var correct_frequency_found := false
        var saw_family_photo := false
        var saw_river_photo := false
        var hidden_button_found := false
        var hidden_access_revealed := false
        var chapter_completed := false
        
        # The prototype has a single power feed and one delayed event.
        var powered := false
        var warning_pending := false
        
        func enter_house() -> void:
        	entered_house = true
        
        func examine_clock() -> void:
        	hall_explored = true
        
        func take_fuse() -> bool:
        	if fuse_found:
        		return false
        	fuse_found = true
        	return true
        
        func restore_power() -> bool:
        	if not fuse_found or powered:
        		return false
        	powered = true
        	warning_pending = not first_warning_heard
        	return true
        
        func hear_warning() -> bool:
        	if not powered or not warning_pending:
        		return false
        	warning_pending = false
        	first_warning_heard = true
        	return true
        
        func visit_study() -> void:
        	study_discovered = true
        
        func read_notebook() -> bool:
        	visit_study()
        	if not first_warning_heard or research_note_read:
        		return false
        	research_note_read = true
        	return true
        
        func receive_call(transmission: RadioTransmission) -> bool:
        	if correct_frequency_found:
        		return false
        	var current := flags()
        	for key in transmission.required_flags:
        		if not current.get(key, false):
        			return false
        	correct_frequency_found = true
        	return true
        
        func inspect_photo(family: bool) -> void:
        	if family:
        		saw_family_photo = true
        	else:
        		saw_river_photo = true
        
        func can_move_frame() -> bool:
        	return saw_family_photo and correct_frequency_found and not hidden_button_found
        
        func move_frame() -> bool:
        	if not can_move_frame():
        		return false
        	hidden_button_found = true
        	return true
        
        func press_button() -> bool:
        	if not hidden_button_found or hidden_access_revealed:
        		return false
        	hidden_access_revealed = true
        	return true
        
        func finish() -> bool:
        	if not hidden_access_revealed or chapter_completed:
        		return false
        	chapter_completed = true
        	return true
        
        func objective() -> String:
        	if chapter_completed: return ""
        	if not fuse_found: return "fuse"
        	if not powered: return "power"
        	if not first_warning_heard: return ""
        	if not study_discovered: return "study"
        	if not research_note_read: return "notes"
        	if not correct_frequency_found: return "tune"
        	if not hidden_button_found: return "photo"
        	if not hidden_access_revealed: return "button"
        	return "stairs"
        
        ## Legacy names used by the transmission resource and scene probes. In the
        ## current chapter the notebook unlocks tuning and moving the frame finds the button.
        func flags() -> Dictionary:
        	return {
        		"first_warning_heard": first_warning_heard,
        		"hall_explored": hall_explored,
        		"fuse_found": fuse_found,
        		"power_restored": powered,
        		"study_discovered": study_discovered,
        		"research_note_read": research_note_read,
        		"radio_tuning_unlocked": research_note_read,
        		"correct_frequency_found": correct_frequency_found,
        		"photographs_examined": hidden_button_found,
        		"hidden_button_found": hidden_button_found,
        		"hidden_access_revealed": hidden_access_revealed,
        		"chapter_completed": chapter_completed,
        	}
        GD
        cat > "$work/stage2.py" <<'PY'
        from pathlib import Path
        world=Path('scripts/world')
        p=world/'chapter_one.gd'
        s=p.read_text()
        def swap(a,b,v):
            global s
            s=s[:s.index(a)]+v+s[s.index(b,s.index(a)):]
        swap('var flags :=', 'var radio_open','''const ChapterState = preload("res://scripts/world/chapter_state.gd")
        var state := ChapterState.new()
        var flags: Dictionary:
        	get: return state.flags()
        
        ''')
        swap('func _objective()', 'func _process', '')
        swap('func _transmission_conditions_met','func _play_ending','')
        s=s.replace('var entered_house := false','var entered_house: bool:\n\tget: return state.entered_house').replace('entered_house = true','state.enter_house()').replace('var saw_brian_photo := false\nvar saw_photo := false\n','')
        s=s.replace('flags.', 'state.').replace('state.power_restored', 'state.powered').replace('state.photographs_examined','state.hidden_button_found').replace('var objective := _objective()', 'var objective := state.objective()').replace('state.study_discovered = true', 'state.visit_study()')
        s=s.replace('state.first_warning_heard or not state.powered:', 'not state.hear_warning():').replace('\tstate.first_warning_heard=true\n','').replace('not state.powered or state.first_warning_heard:', 'not state.warning_pending:')
        s=s.replace('can_move_frame = family and state.correct_frequency_found and not state.hidden_button_found','state.inspect_photo(family)\n\tcan_move_frame = family and state.can_move_frame()').replace('\t\tsaw_photo = true\n','').replace('\t\tsaw_brian_photo = true\n','').replace('saw_photo','state.saw_family_photo').replace('saw_brian_photo','state.saw_river_photo')
        s=s.replace('if confirm and can_move_frame:\n\t\tstate.hidden_button_found = true', 'if confirm and can_move_frame and state.move_frame():').replace('elif state.fuse_found:', 'elif state.restore_power():').replace('\t\t\t\tstate.powered = true\n','').replace('if state.fuse_found: return\n\t\t\tstate.fuse_found = true','if not state.take_fuse(): return')
        s=s.replace('elif not state.research_note_read:\n\t\t\t\tstate.research_note_read = true\n\t\t\t\tstate.radio_tuning_unlocked = true', 'elif state.read_notebook():')
        s=s.replace('if not state.hidden_button_found or state.hidden_access_revealed: return', 'if not state.press_button(): return').replace('if not state.hidden_access_revealed: return\n\t\t\tstate.chapter_completed = true','if not state.finish(): return').replace('state.hall_explored = true','state.examine_clock()')
        s=s.replace('\tstate.hidden_access_revealed=true\n','').replace('\tif state.hidden_button_found:\n\t\treturn\n\tstate.hidden_button_found=true\n','').replace('if locked and not state.correct_frequency_found and _transmission_conditions_met():\n\t\tstate.correct_frequency_found=true', 'if locked and state.receive_call(CHAPTER_TRANSMISSION):')
        p.write_text(s)
        p=world/'storm.gd'
        s=p.read_text().replace('chapter.flags.chapter_completed','chapter.state.chapter_completed')
        p.write_text(s)
        p=Path('tests/ux_regressions_check.gd')
        s=p.read_text()
        swap('\tfor key in ["power_restored"', '\tchapter.handle_prop("chapter_completed"', '''	# Reach the ending through the same state transitions as the props.
        	var run = chapter.state
        	run.take_fuse()
        	run.restore_power()
        	run.hear_warning()
        	run.read_notebook()
        	run.receive_call(chapter.CHAPTER_TRANSMISSION)
        	run.inspect_photo(true)
        	run.move_frame()
        	run.press_button()
        ''')
        p.write_text(s)
        PY
        python3 "$work/stage2.py"; bash "$work/check.sh" stage2
    [chapter1] PASS
    [house] PASS
    [reveal] PASS
    [arrival] PASS
    [ux-regressions] RESULT: PASS
    [graphics] RESULT: PASS (all checks green)
    [storm] PASS
    ✓ • 7.07s

## Activity

    $ head -200 tools/benchmark_perf.gd; git status --short
    extends SceneTree
    ## Windowed performance capture for the yard and interior, dark and powered.
    ## godot --path . -s res://tools/benchmark_perf.gd -- --size=1280x720 --presets=low,medium,high
    ## --scale=0.75 --set=positional_shadow_atlas_size=1024 --no=ssao,glow
    ## --warmup=30 --samples=600 --seed=317 --out=user://perf_report.json
    ## Use --live-storm for a separate run with advancing rain and lightning.
    
    const Options = preload("res://tools/benchmark_options.gd")
    const AudioTeardown = preload("res://scripts/audio_teardown.gd")
    const GraphicsPoses = preload("res://tools/graphics_poses.gd")
    const SCENES := {
        "arrival": "res://scenes/main/arrival.tscn",
        "main": "res://scenes/main/main.tscn",
    }
    const SAMPLE_KEYS := ["frame_times_ms", "cpu_render_ms", "gpu_render_ms", "draw_calls", "objects", "primitives", "video_mem_bytes"]
    
    var options := Options.new()
    
    ## The window/viewport texture is the final output, not the internal 3D target
    ## when scaling. Read the actual scene buffer on the render thread, then
    ## detach the probe before warm-up so it adds no work to measured frames.
    class SizeProbe extends CompositorEffect:
        var render_size := Vector2i.ZERO
    
        func _render_callback(_type: int, data: RenderData) -> void:
            var buffers := data.get_render_scene_buffers() as RenderSceneBuffersRD
            if buffers:
                set_deferred("render_size", buffers.get_internal_size())
    
    func _initialize() -> void:
        var error := options.parse(OS.get_cmdline_user_args())
        if not error.is_empty():
            push_error(error)
            quit(2)
            return
        if DisplayServer.get_name() == "headless" or RenderingServer.get_rendering_device() == null:
            push_error("The performance benchmark requires a windowed rendering device.")
            quit(2)
            return
        _run.call_deferred()
    
    func _commit() -> String:
        var output := []
        var base := ProjectSettings.globalize_path("res://")
        if OS.execute("git", ["-C", base, "rev-parse", "HEAD"], output) == 0:
            return str(output[0]).strip_edges()
        return OS.get_environment("GITHUB_SHA") if OS.has_environment("GITHUB_SHA") else "unknown"
    
    func _dimensions(size: Vector2i) -> Dictionary:
        return {"width": size.x, "height": size.y}
    
    func _run() -> void:
        await process_frame
        # Settings isolates all -s entry points in a temporary profile.
        var settings := root.get_node("Settings")
        var graphics := root.get_node("Graphics")
        settings.set_fullscreen(false)
        settings.set_window_size(options.size)
        settings.set_render_scale(options.render_scale)
        settings.set_show_fps(false)
        settings.set_vsync(false)
        graphics.set_profile_overrides(options.overrides)
        for i in 3:
            await process_frame
        var viewport_rid := root.get_viewport_rid()
        RenderingServer.viewport_set_measure_render_time(viewport_rid, true)
        var report := {
            "format_version": 2,
            "commit": _commit(),
            "godot": Engine.get_version_info().string,
            "renderer": RenderingServer.get_current_rendering_method(),
            "adapter": RenderingServer.get_video_adapter_name(),
            "requested": {
                "args": OS.get_cmdline_user_args(),
                "resolution": _dimensions(options.size),
                "render_scale": options.render_scale,
                "vsync_mode": DisplayServer.VSYNC_DISABLED,
                "presets": options.presets,
            },
            "resolution": _dimensions(DisplayServer.window_get_size()),
            "viewport_size": _dimensions(Vector2i(root.get_texture().get_size())),
            "render_scale": root.scaling_3d_scale,
            "vsync_mode": DisplayServer.window_get_vsync_mode(),
            "seed": options.storm_seed,
            "live_storm": options.live_storm,
            "profile_overrides": options.overrides,
            "effective_profiles": {},
            "warmup_frames_per_pose": options.warmup,
            "sampled_frames_per_pose": options.samples,
            "scenes": {"arrival": {}, "main": {}},
        }
        var success := await _measure(report, viewport_rid)
        graphics.set_profile_overrides({})
        RenderingServer.viewport_set_measure_render_time(viewport_rid, false)
        if success:
            success = _write_report(report)
        if not await AudioTeardown.drain(self):
            success = false
        quit(0 if success else 1)
    
    func _measure(report: Dictionary, viewport_rid: RID) -> bool:
        for preset in options.presets:
            root.get_node("Settings").set_quality(preset)
            report.effective_profiles[preset] = root.get_node("Graphics").profile.duplicate()
            for location: String in SCENES:
                report.scenes[location][preset] = {}
                for state in ["dark", "powered"]:
                    var result := await _benchmark_variant(location, state, viewport_rid)
                    if result.is_empty():
                        return false
                    report.scenes[location][preset][state] = result
        return true
    
    func _readback(scene: Node) -> Dictionary:
        var env: Environment = scene.get_node("WorldEnvironment").environment
        var probe := scene.get_node("LightingRig/ReflectionProbe") as ReflectionProbe
        return {
            "positional_shadow_atlas_size": root.positional_shadow_atlas_size,
            "msaa_3d": root.msaa_3d,
            "screen_space_aa": root.screen_space_aa,
            "anisotropic_filtering_level": root.anisotropic_filtering_level,
            "glow": env.glow_enabled,
            "ssao": env.ssao_enabled,
            "volumetric_fog": env.volumetric_fog_enabled,
            "reflection_probe": probe.visible,
            "reflection_probe_shadows": probe.enable_shadows,
            "rain_streaks": scene.get_node("Storm/Rain").multimesh.visible_instance_count,
        }
    
    func _benchmark_variant(location: String, state: String, viewport_rid: RID) -> Dictionary:
        seed(options.storm_seed)
        var started_usec := Time.get_ticks_usec()
        var packed := load(SCENES[location]) as PackedScene
        if packed == null:
            push_error("Failed to load benchmark scene: " + location)
            return {}
        var scene := packed.instantiate() as Node3D
        var storm := scene.get_node("Storm")
        storm.rain_seed = options.storm_seed
        root.add_child(scene)
        var load_ms := float(Time.get_ticks_usec() - started_usec) / 1000.0
        var player := scene.get_node("Player") as CharacterBody3D
        var camera := player.get_node("CameraPivot/Camera3D") as Camera3D
        var flashlight := camera.get_node("Flashlight") as SpotLight3D
        var chapter := scene.get_node("ChapterOne")
        # Keep controls, camera motion, recovery, hints and HUD out of fixed views.
        player.process_mode = Node.PROCESS_MODE_DISABLED
        player.get_node("UI").hide()
        chapter.process_mode = Node.PROCESS_MODE_DISABLED
        chapter._set_scene_lighting(state == "powered")
        if not options.live_storm:
            storm.freeze_weather(0.0)
        var probe := SizeProbe.new()
        camera.compositor = Compositor.new()
        camera.compositor.compositor_effects = [probe]
        for i in 12:
            await process_frame
            if probe.render_size != Vector2i.ZERO:
                break
        camera.compositor = null
        if probe.render_size == Vector2i.ZERO:
            push_error("Could not read back the 3D render size")
            scene.queue_free()
            return {}
        var applied := _readback(scene)
        var profile: Dictionary = root.get_node("Graphics").profile
        for key in applied:
            if applied[key] != profile[key]:
                push_error("Expected %s=%s, measured %s" % [key, profile[key], applied[key]])
                scene.queue_free()
                return {}
        var window_size := DisplayServer.window_get_size()
        var pose_results: Array[Dictionary] = []
        var aggregate_samples := _new_samples()
        var poses: Dictionary = GraphicsPoses.ARRIVAL_POSES if location == "arrival" else GraphicsPoses.POSES
        for pose_name: String in poses:
            _place_camera(player, camera, flashlight, poses[pose_name])
            for warmup in options.warmup:
                await process_frame
            var samples := _new_samples()
            # Measure wall time. Engine deltas can be smoothed or capped.
            var previous := Time.get_ticks_usec()
            for frame in options.samples:
                await process_frame
                var now := Time.get_ticks_usec()
                _record_sample(samples, viewport_rid, now - previous)
                previous = now
            if DisplayServer.window_get_size() != window_size:
                push_error("Window size changed during measurement")
                scene.queue_free()
                return {}
            for key: String in SAMPLE_KEYS:
                aggregate_samples[key].append_array(samples[key])
            var pose_result := _summarize(samples)
            pose_result["pose"] = pose_name
            pose_results.append(pose_result)
            print("[benchmark] %s/%s/%s/%s: %.1f FPS, p99 %.2f ms" % [
                    location, state, pose_name, root.get_node("Settings").quality,
                    pose_result.mean_fps, pose_result.p99_frame_time_ms])
        var result := {
     M README.md
     M docs/CHAPTER1_PROGRESS.md
     M scripts/graphics/graphics.gd
     M scripts/settings.gd
     M scripts/world/chapter_one.gd
     M scripts/world/storm.gd
     M tests/ux_regressions_check.gd
     M tools/benchmark_perf.gd
    ?? .github/workflows/game-checks.yml
    ?? docs/EPISODE_1_ROADMAP.md
    ?? scripts/world/chapter_state.gd
    ?? scripts/world/house_builder.gd
    ?? tests/route_check.gd
    ?? tests/route_check.gd.uid
    ?? tools/benchmark_options.gd
    ?? tools/test.sh
    ✓ • 0ms

## Activity

    • Completed `/root/route`

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr; export XDG_DATA_HOME="$work/graphics-data"; timeout 240 godot --path . -s res://tools/benchmark_perf.gd -- --out="$work/smoke.json" --presets=medium --warmup=3 --samples=5 --set=positional_shadow_atlas_size=1024 --no=glow --scale=0.75 >"$work/smoke.log" 2>&1; result=$?; tail -35 "$work/smoke.log"; exit $result
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    Vulkan 1.4.354 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics (RADV RENOIR)
    
    [benchmark] arrival/dark/yard/medium: 116.0 FPS, p99 9.14 ms
    [benchmark] arrival/dark/house/medium: 183.2 FPS, p99 6.91 ms
    [benchmark] arrival/dark/path/medium: 156.9 FPS, p99 8.17 ms
    [benchmark] arrival/dark/forest/medium: 185.2 FPS, p99 6.43 ms
    [benchmark] arrival/powered/yard/medium: 138.4 FPS, p99 7.95 ms
    [benchmark] arrival/powered/house/medium: 128.8 FPS, p99 9.00 ms
    [benchmark] arrival/powered/path/medium: 144.4 FPS, p99 8.36 ms
    [benchmark] arrival/powered/forest/medium: 142.3 FPS, p99 8.24 ms
    [benchmark] main/dark/lamp_desk/medium: 173.3 FPS, p99 8.70 ms
    [benchmark] main/dark/window/medium: 189.7 FPS, p99 6.24 ms
    [benchmark] main/dark/corridor/medium: 187.7 FPS, p99 6.11 ms
    [benchmark] main/dark/moon/medium: 172.0 FPS, p99 6.89 ms
    [benchmark] main/dark/lamp/medium: 191.4 FPS, p99 6.52 ms
    [benchmark] main/dark/flashlight/medium: 167.7 FPS, p99 7.61 ms
    [benchmark] main/dark/chapter_hall/medium: 197.2 FPS, p99 5.92 ms
    [benchmark] main/dark/chapter_kitchen/medium: 192.9 FPS, p99 6.79 ms
    [benchmark] main/dark/chapter_study/medium: 204.1 FPS, p99 6.05 ms
    [benchmark] main/dark/chapter_service/medium: 213.4 FPS, p99 6.03 ms
    [benchmark] main/powered/lamp_desk/medium: 133.2 FPS, p99 9.71 ms
    [benchmark] main/powered/window/medium: 127.7 FPS, p99 9.42 ms
    [benchmark] main/powered/corridor/medium: 123.8 FPS, p99 9.40 ms
    [benchmark] main/powered/moon/medium: 120.0 FPS, p99 8.84 ms
    [benchmark] main/powered/lamp/medium: 123.4 FPS, p99 8.93 ms
    [benchmark] main/powered/flashlight/medium: 126.6 FPS, p99 9.01 ms
    [benchmark] main/powered/chapter_hall/medium: 136.7 FPS, p99 8.31 ms
    [benchmark] main/powered/chapter_kitchen/medium: 125.3 FPS, p99 9.18 ms
    [benchmark] main/powered/chapter_study/medium: 144.0 FPS, p99 8.57 ms
    [benchmark] main/powered/chapter_service/medium: 138.0 FPS, p99 8.22 ms
    [benchmark] report -> /tmp/tlf-foundation.HyAwsuDr/smoke.json
    ✓ • 3.19s

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        tail -8 "$work/smoke.log"; cat tests/route_check.gd; rg -n '^(func |var |const |@onready)' scripts/world/chapter_one.gd
    [benchmark] main/powered/moon/medium: 120.0 FPS, p99 8.84 ms
    [benchmark] main/powered/lamp/medium: 123.4 FPS, p99 8.93 ms
    [benchmark] main/powered/flashlight/medium: 126.6 FPS, p99 9.01 ms
    [benchmark] main/powered/chapter_hall/medium: 136.7 FPS, p99 8.31 ms
    [benchmark] main/powered/chapter_kitchen/medium: 125.3 FPS, p99 9.18 ms
    [benchmark] main/powered/chapter_study/medium: 144.0 FPS, p99 8.57 ms
    [benchmark] main/powered/chapter_service/medium: 138.0 FPS, p99 8.22 ms
    [benchmark] report -> /tmp/tlf-foundation.HyAwsuDr/smoke.json
    extends SceneTree
    ## Walk the direct route twice using player controls, once with Master muted.
    ## Run with --headless --fixed-fps 60 -s res://tests/route_check.gd
    
    const AudioTeardown = preload("res://scripts/audio_teardown.gd")
    const Layout = preload("res://scripts/world/house_layout.gd")
    var player: CharacterBody3D
    var chapter: Node
    
    func _initialize() -> void:
        _run.call_deferred()
    
    func _run() -> void:
        var master := AudioServer.get_bus_index("Master")
        var was_muted := AudioServer.is_bus_mute(master)
        for muted in [false, true]:
            AudioServer.set_bus_mute(master, muted)
            change_scene_to_file("res://scenes/main/arrival.tscn")
            await scene_changed
            player = current_scene.get_node("Player")
            chapter = current_scene.get_node("ChapterOne")
            await physics_frame
            var start := Engine.get_physics_frames()
            await _play()
            print("[route] muted=%s frames=%s recoveries=%s" % [
                muted, Engine.get_physics_frames() - start, chapter.recoveries])
            paused = false
            if not await AudioTeardown.drain(self, current_scene):
                quit(1)
                return
        AudioServer.set_bus_mute(master, was_muted)
        print("[route] PASS")
        quit()
    
    func _play() -> void:
        await _walk(Layout.DOOR, 3.7)
        await _use(current_scene.get_node("FrontDoor"))
        await create_timer(.6).timeout
        await _walk(Layout.DOOR, .1)
        await _walk(-1.35, .1)
        await _use(chapter.get_node("Spare fuse"))
        _caption("repuesto")
    
        # Walk around the table and back through the same kitchen doorway.
        await _walk(Layout.DOOR, .1)
        await _walk(Layout.DOOR, -4.9)
        await _walk(.6, -4.9)
        await _walk(.6, -6.9)
        await _walk(-1.8, -6.9)
        await _use(chapter.get_node("Fuse box"))
        await create_timer(1.3).timeout
        _caption("No deberías haber vuelto")
        await create_timer(2.9).timeout
        await _walk(.6, -6.9)
        await _walk(.6, -4.9)
        await _walk(Layout.DOOR, -4.9)
    
        await _walk(Layout.DOOR, -9.2)
        await _walk(.55, -9.2)
        await _use(chapter.get_node("Research notebook"))
        _caption("papá")
        _caption("mamá")
        _caption("88,7")
        await _use(chapter.get_node("HiddenShortwaveRadio"))
        for step in 12:
            _check(chapter.radio_open, "Tuner closed before 88.7 MHz")
            _press(KEY_D)
            await physics_frame
        _check(not chapter.radio_open, "Tuner stayed open at 88.7 MHz")
        _caption("marco")
    
        await _walk(Layout.DOOR, -9.2)
        await _walk(Layout.DOOR, -5.15)
        await _use(chapter.get_node("Family photographs"))
        _check(chapter.photo_view.get_node("Action").text.contains("Mover"), "Missing frame action")
        _press(KEY_E)
        await create_timer(.8).timeout
        await _use(chapter.get_node("Hidden button"))
        _caption("apagarla")
        await _walk(Layout.DOOR, -6.5)
        await _walk(6.35, -6.5)
        await _use(chapter.get_node("Basement stair"))
        var ending := chapter.get_node("ChapterEnding")
        var labels := ending.find_children("*", "Label", true, false)
        _check(labels.any(func(label): return label.is_visible_in_tree() and label.text.contains(
                "NO DEBERÍAS HABER VUELTO")), "Missing warning at the foot of the stairs")
        await create_timer(8).timeout
        _check(paused and current_scene.get_node("PauseMenu").chapter_finished, "Missing ending")
        _check(chapter.recoveries == 0, "Player left the level")
    
    func _walk(x: float, z: float) -> void:
        var goal := Vector3(x, 0, z)
        _look(goal + Vector3.UP * player.camera_height)
        # Release W just before the waypoint and let normal friction stop the body.
        var brake: float = player.walk_speed * player.walk_speed / (2 * player.deceleration)
        Input.action_press("move_forward")
        for frame in 360:
            await physics_frame
            if (goal - player.position).slide(Vector3.UP).length() <= brake:
                break
        Input.action_release("move_forward")
        await create_timer(.3).timeout
        _check((goal - player.position).slide(Vector3.UP).length() < .1, "Blocked walking to %s" % goal)
    
    func _look(target: Vector3) -> void:
        # Headless Godot cannot capture the pointer. Feed the same mouse deltas
        # through the camera's pitch limiter and independent player yaw.
        var pivot := player.camera_pivot as Node3D
        var direction := pivot.global_position.direction_to(target)
        var yaw := atan2(-direction.x, -direction.z)
        var offset := Vector2(angle_difference(yaw, player.rotation.y), pivot.rotation.x - asin(direction.y))
        pivot.apply_look(offset / pivot.mouse_sensitivity)
    
    func _use(target: Node3D) -> void:
        var shape := target.get_node("CollisionShape3D") as CollisionShape3D
        _look(shape.global_position)
        # Wait for physics to refresh the ray and the player to update the HUD.
        for frame in 4:
            await physics_frame
        _check(player.interaction_ray.get_collider() == target, "Cannot aim at %s" % target.name)
        _check(not player.hud.prompt_label.text.is_empty(), "Missing prompt for %s" % target.name)
        _press(KEY_E)
        await physics_frame
    
    func _press(code: Key) -> void:
        var event := InputEventKey.new()
        event.keycode = code
        event.physical_keycode = code
        event.pressed = true
        root.push_input(event)
        event.pressed = false
        root.push_input(event)
    
    func _caption(fragment: String) -> void:
        var label := player.hud.message_label as Label
        _check(label.visible and label.text.contains(fragment), "Missing caption %s" % fragment)
    
    func _check(condition: bool, message: String) -> void:
        if not condition:
            push_error("[route] %s at %s" % [message, player.position])
            quit(1)
    5:const Layout = preload("res://scripts/world/house_layout.gd")
    6:var last_safe := Layout.START
    7:var entered_house: bool:
    9:var recoveries := 0
    10:const HouseBuilder = preload("res://scripts/world/house_builder.gd")
    11:var house: HouseBuilder.Handles
    12:var hidden_radio: Radio:
    14:var power_lights: Array[OmniLight3D]:
    17:const CHAPTER_TRANSMISSION = preload("res://resources/transmissions/chapter_one_call.tres")
    18:const Intro := preload("res://scripts/menu/intro_cinematic.gd")
    19:const THOUGHTS := {
    40:const HINTS := {
    50:var hint_objective := ""
    51:var hint_elapsed := 0.0
    52:var hint_level := 0
    53:const FAMILY_PHOTO = HouseBuilder.FAMILY_PHOTO
    54:const BRIAN_PHOTO = HouseBuilder.BRIAN_PHOTO
    55:const PHOTO_VIEW := preload("res://scenes/interactables/photo_view.tscn")
    56:var photo_view: CanvasLayer
    57:var can_move_frame := false
    58:@onready var player_body: PlayerController = get_parent().get_node("Player")
    59:@onready var hud: PlayerHud = player_body.get_node("UI")
    61:const ChapterState = preload("res://scripts/world/chapter_state.gd")
    62:var state := ChapterState.new()
    63:var flags: Dictionary:
    66:var radio_open := false
    67:var tuned_frequency := 87.5
    68:var radio_panel: PanelContainer
    69:var radio_readout: Label
    70:var radio_meter: ProgressBar
    72:func _ready() -> void:
    82:func _arrival_guidance() -> void:
    88:func _enter_house() -> void:
    92:func _show_initial_guidance() -> void:
    104:func _think(key: String) -> void:
    108:func _process(delta: float) -> void:
    129:func on_first_warning() -> void:
    140:func _play_first_warning_after_power() -> void:
    148:func on_hidden_radio_interacted() -> void:
    161:func _input(event: InputEvent) -> void:
    187:var safeguards := true
    189:func _physics_process(_delta: float) -> void:
    202:func _set_scene_lighting(powered: bool) -> void:
    205:func _light_level(level: float) -> void:
    241:func _set_emission(node: Node, enabled: bool, energy: float) -> void:
    269:func _inspect_photo(family: bool) -> void:
    287:func _close_photo(confirm: bool) -> void:
    295:func handle_prop(key: String, _prompt: String, line: String) -> void:
    342:func _reveal_hidden_access() -> void:
    366:func _reveal_hidden_button() -> void:
    381:func _open_radio() -> void:
    389:func _close_radio() -> void:
    394:func _build_radio_ui() -> void:
    403:func _update_radio_feedback() -> void:
    416:func _play_ending() -> void:
    442:var reveal: Camera3D
    443:var reveal_tween: Tween
    445:func _restore_power() -> void:
    457:func _start_reveal() -> void:
    476:func _finish_reveal() -> void:
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        python3 - <<'PY'
        import json
        s=json.load(open('/tmp/tlf-foundation.HyAwsuDr/smoke.json'))
        print(s['scenes']['main']['medium']['dark']['render_size'],s['scenes']['main']['medium']['dark']['readback'])
        PY
        nl -ba scripts/world/chapter_one.gd | sed -n '70,165p;268,487p'
    {'height': 540, 'width': 960} {'anisotropic_filtering_level': 2, 'glow': False, 'msaa_3d': 0, 'positional_shadow_atlas_size': 1024, 'rain_streaks': 5200, 'reflection_probe': True, 'reflection_probe_shadows': False, 'screen_space_aa': 2, 'ssao': True, 'volumetric_fog': False}
        70    var radio_meter: ProgressBar
        71
        72    func _ready() -> void:
        73        add_to_group("chapter_progression")
        74        house = HouseBuilder.new().build(self)
        75        _set_scene_lighting(false)
        76        last_safe = player_body.position
        77        if Layout.inside(player_body.position):
        78            _enter_house()
        79        else:
        80            _arrival_guidance()
        81
        82    func _arrival_guidance() -> void:
        83        await get_tree().create_timer(.8, false).timeout
        84        if not entered_house and not Intro.recap_pending:
        85            player_body.narrate_thought(preload("res://assets/audio/thoughts/return_home.wav"),
        86                    "Nunca pensé que fuera a volver a esta casa.")
        87
        88    func _enter_house() -> void:
        89        state.enter_house()
        90        _show_initial_guidance.call_deferred()
        91
        92    func _show_initial_guidance() -> void:
        93        if Intro.recap_pending:
        94            Intro.recap_pending = false
        95            _think("recap")
        96            var recap_stream := THOUGHTS.recap[0] as AudioStream
        97            var wait_time := maxf(2.5, recap_stream.get_length() + 0.7) if recap_stream else 9.0
        98            await get_tree().create_timer(wait_time, false).timeout
        99        else:
       100            await get_tree().create_timer(0.8, false).timeout
       101        if Layout.inside(player_body.position) and not state.fuse_found and hud.active_message_text.is_empty():
       102            hud.show_message("WASD: moverte · mouse: mirar · F: linterna · E: interactuar.", 4.0)
       103
       104    func _think(key: String) -> void:
       105        var thought: Array = THOUGHTS[key]
       106        player_body.narrate_thought(thought[0], thought[1])
       107
       108    func _process(delta: float) -> void:
       109        if state.chapter_completed or not entered_house or not Layout.inside(player_body.position):
       110            return
       111        if Layout.STUDY.has_point(Vector2(player_body.position.x, player_body.position.z)):
       112            state.visit_study()
       113        var objective := state.objective()
       114        if objective != hint_objective:
       115            hint_objective = objective
       116            hint_elapsed = 0.0
       117            hint_level = 0
       118        if photo_view or objective.is_empty() or hint_level >= 2 or is_instance_valid(reveal):
       119            return
       120        if not hud.active_message_text.is_empty() or hidden_radio.voice_player.playing or player_body.thought_voice.playing:
       121            return
       122        hint_elapsed += delta
       123        if hint_elapsed >= 45.0:
       124            var key: String = HINTS[objective][hint_level]
       125            _think("seen" if key == "photo" and state.saw_family_photo else key)
       126            hint_elapsed = 0.0
       127            hint_level += 1
       128
       129    func on_first_warning() -> void:
       130        if not state.hear_warning():
       131            return
       132        var lamp:=get_parent().get_node_or_null("CeilingLamp/Light") as OmniLight3D
       133        if lamp:
       134            var tween:=create_tween()
       135            tween.tween_property(lamp,"light_energy",0.15,0.1)
       136            tween.tween_property(lamp,"light_energy",2.7,0.12).set_delay(0.12)
       137            tween.tween_property(lamp,"light_energy",0.0,0.08).set_delay(0.4)
       138            tween.tween_property(lamp,"light_energy",2.7,0.7).set_delay(0.3)
       139
       140    func _play_first_warning_after_power() -> void:
       141        await get_tree().create_timer(1.0, false).timeout
       142        if not is_inside_tree() or not state.warning_pending:
       143            return
       144        if is_instance_valid(hidden_radio):
       145            hidden_radio.play_first_warning()
       146            _start_reveal()
       147
       148    func on_hidden_radio_interacted() -> void:
       149        state.visit_study()
       150        if not state.powered:
       151            hud.show_message("El receptor está apagado.")
       152        elif not state.first_warning_heard:
       153            hud.show_message("Se oye un zumbido.")
       154        elif not state.research_note_read:
       155            hud.show_message("Hay marcas a lápiz en el dial. ¿Dónde anotaron las frecuencias?")
       156        elif state.correct_frequency_found:
       157            hud.show_message("La señal se perdió." if state.hidden_button_found else CHAPTER_TRANSMISSION.subtitles)
       158        else:
       159            _open_radio()
       160
       161    func _input(event: InputEvent) -> void:
       162        if photo_view:
       163            if event.is_action_pressed("interact") or event.is_action_pressed("ui_cancel"):
       164                _close_photo(event.is_action_pressed("interact"))
       165                get_viewport().set_input_as_handled()
       268
       269    func _inspect_photo(family: bool) -> void:
       270        player_body.stop_thought()
       271        add_to_group("modal_interaction")
       272        photo_view = PHOTO_VIEW.instantiate()
       273        add_child(photo_view)
       274        photo_view.get_node("Print").texture = FAMILY_PHOTO if family else BRIAN_PHOTO
       275        state.inspect_photo(family)
       276        can_move_frame = family and state.can_move_frame()
       277        var caption := ""
       278        if family:
       279            caption = "Mamá, papá y yo. ¿Quién dibujó a alguien más a mi lado?"
       280        else:
       281            caption = "Ese día en el río estaba solo. Me acuerdo de este banco."
       282        if state.saw_family_photo and state.saw_river_photo:
       283            caption = "La misma tinta azul en las dos fotos. Siempre a mi lado."
       284        photo_view.get_node("Caption").text = caption
       285        photo_view.get_node("Action").text = "[E] Mover el marco     [Esc] Volver" if can_move_frame else "[E] Volver"
       286
       287    func _close_photo(confirm: bool) -> void:
       288        photo_view.queue_free()
       289        photo_view = null
       290        remove_from_group("modal_interaction")
       291        if confirm and can_move_frame and state.move_frame():
       292            _reveal_hidden_button()
       293            hud.show_message("Hay una marca en la pared, justo donde estaba el marco.")
       294
       295    func handle_prop(key: String, _prompt: String, line: String) -> void:
       296        if state.chapter_completed:
       297            return
       298        match key:
       299            "fuse_box":
       300                if state.powered:
       301                    line = "La corriente volvió."
       302                elif state.restore_power():
       303                    player_body.stop_thought()
       304                    _restore_power()
       305                    _play_first_warning_after_power()
       306                    return
       307                else:
       308                    line = "Falta un fusible. El soporte está vacío."
       309            "fuse_found":
       310                if not state.take_fuse(): return
       311                house.spare_fuse_body.queue_free()
       312                line = "Un fusible de repuesto. El filamento está intacto."
       313            "research_note_read":
       314                state.visit_study()
       315                if not state.first_warning_heard:
       316                    line = "Reconozco la letra de los dos. Con esta luz apenas distingo las cifras."
       317                elif state.read_notebook():
       318                    _think("parents")
       319                    hud.show_message(THOUGHTS.parents[1] + "\n«03:17 — 88,7 MHz» · «Otra vez a las 03:17 — 88,7 MHz»", maxf(9.0, player_body.thought_voice.stream.get_length() + 0.5))
       320                    return
       321                else:
       322                    line = "Dos fechas distintas. La misma hora y la misma señal. 03:17 — 88,7 MHz."
       323            "photographs_examined", "brian_photo":
       324                _inspect_photo(key == "photographs_examined")
       325                return
       326            "hidden_button":
       327                if not state.press_button(): return
       328                _reveal_hidden_access()
       329                line = "Una nota pegada al panel dice «Ya no podemos apagarla»."
       330            "hidden_access_revealed":
       331                line = "Una junta en la madera. No hay cerradura ni manija."
       332            "chapter_completed":
       333                if not state.finish(): return
       334                player_body.stop_thought()
       335                _play_ending()
       336                return
       337            "hall_explored":
       338                state.examine_clock()
       339        player_body.stop_thought()
       340        hud.show_message(line)
       341
       342    func _reveal_hidden_access() -> void:
       343        if is_instance_valid(house.hidden_button_body):
       344            house.hidden_button_body.collision_layer=0
       345            house.hidden_button_body.collision_mask=0
       346            house.hidden_button_body.queue_free()
       347            house.hidden_button_body=null
       348            house.hidden_button_collision=null
       349        if not is_instance_valid(house.hidden_panel_body):
       350            house.hidden_panel_body=null
       351            return
       352        # Keep a stationary barrier until the sliding leaf clears the opening.
       353        var gate := StaticBody3D.new()
       354        gate.position = house.hidden_panel_body.position
       355        add_child(gate)
       356        house.hidden_panel_body.get_node("CollisionShape3D").reparent(gate)
       357        var panel_to_move := house.hidden_panel_body
       358        house.hidden_panel_body=null
       359        var open_position := panel_to_move.position + Vector3(0, 0, -1.45)
       360        var tween := create_tween()
       361        tween.tween_property(panel_to_move, "position", open_position, 0.85) \
       362            .set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN_OUT)
       363        tween.tween_callback(panel_to_move.queue_free)
       364        tween.tween_callback(gate.queue_free)
       365
       366    func _reveal_hidden_button() -> void:
       367        if is_instance_valid(house.family_photographs_collision):
       368            house.family_photographs_collision.disabled=true
       369        if is_instance_valid(house.family_photographs_body):
       370            var shifted_position := house.family_photographs_body.position + Vector3(0, 0, 0.55)
       371            var tween := create_tween()
       372            tween.tween_property(house.family_photographs_body, "position:z", -.018, .12).as_relative()
       373            tween.tween_property(house.family_photographs_body, "position", shifted_position + Vector3(0,0,.025), 0.45) \
       374                .set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
       375            tween.tween_property(house.family_photographs_body, "position", shifted_position, .14)
       376        if is_instance_valid(house.hidden_button_body):
       377            house.hidden_button_body.visible=true
       378        if is_instance_valid(house.hidden_button_collision):
       379            house.hidden_button_collision.disabled=false
       380
       381    func _open_radio() -> void:
       382        if radio_panel == null:
       383            _build_radio_ui()
       384        radio_open=true
       385        radio_panel.visible=true
       386        add_to_group("modal_interaction")
       387        _update_radio_feedback()
       388
       389    func _close_radio() -> void:
       390        radio_open=false
       391        if radio_panel: radio_panel.visible=false
       392        remove_from_group("modal_interaction")
       393
       394    func _build_radio_ui() -> void:
       395        var layer:=CanvasLayer.new(); layer.layer=20; add_child(layer)
       396        radio_panel=PanelContainer.new(); radio_panel.set_anchors_preset(Control.PRESET_CENTER); radio_panel.position=Vector2(-250,-140); radio_panel.size=Vector2(500,280); radio_panel.visible=false; layer.add_child(radio_panel)
       397        var box:=VBoxContainer.new(); box.add_theme_constant_override("separation",16); radio_panel.add_child(box)
       398        var title:=Label.new(); title.text="RECEPTOR DE ONDA CORTA"; title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; box.add_child(title)
       399        radio_readout=Label.new(); radio_readout.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; radio_readout.add_theme_font_size_override("font_size",28); box.add_child(radio_readout)
       400        radio_meter=ProgressBar.new(); radio_meter.max_value=100; radio_meter.show_percentage=false; box.add_child(radio_meter)
       401        var controls:=Label.new(); controls.text="← / → o A / D: sintonizar\nEnter / Esc: cerrar"; controls.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; box.add_child(controls)
       402
       403    func _update_radio_feedback() -> void:
       404        if not radio_panel: return
       405        hidden_radio.set_frequency(tuned_frequency)
       406        var distance:=absf(tuned_frequency-float(CHAPTER_TRANSMISSION.get("frequency_mhz")))
       407        var strength:=clampf(1.0-distance/0.75,0.0,1.0)
       408        var locked:=distance <= float(CHAPTER_TRANSMISSION.get("tolerance_mhz"))
       409        radio_meter.value=strength*100.0
       410        radio_readout.text="%.1f MHz   •   %s" % [tuned_frequency, "SEÑAL" if locked else ("INTERFERENCIA" if strength>0.15 else "ESTÁTICA")]
       411        if locked and state.receive_call(CHAPTER_TRANSMISSION):
       412            if is_instance_valid(hidden_radio):
       413                hidden_radio.play_transmission(str(CHAPTER_TRANSMISSION.get("subtitles")))
       414            _close_radio()
       415
       416    func _play_ending() -> void:
       417        var player := get_parent().get_node("Player")
       418        player.process_mode = Node.PROCESS_MODE_DISABLED
       419        player.get_node("UI").hide()
       420        var layer := CanvasLayer.new()
       421        layer.name = "ChapterEnding"
       422        layer.layer = 19 # Keep pause controls above the ending.
       423        add_child(layer)
       424        var black := ColorRect.new()
       425        black.color = Color(0, 0, 0, 0)
       426        black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
       427        layer.add_child(black)
       428        var message := Label.new()
       429        message.text = "Desde abajo: «Brian... ¿estás ahí?»\n\nLa radio se enciende a tu espalda.\n\nNO DEBERÍAS HABER VUELTO."
       430        message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
       431        message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
       432        message.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
       433        layer.add_child(message)
       434
       435        var sequence := create_tween()
       436        sequence.tween_interval(3.0)
       437        sequence.tween_property(black, "color:a", 1.0, 2.5)
       438        sequence.tween_interval(2.0)
       439        sequence.tween_callback(message.hide)
       440        sequence.tween_callback(get_parent().get_node("PauseMenu").show_chapter_end)
       441
       442    var reveal: Camera3D
       443    var reveal_tween: Tween
       444
       445    func _restore_power() -> void:
       446        var fuse := house.installed_fuse
       447        fuse.visible = true
       448        fuse.position = Vector3(-.14,.015,-.035)
       449        fuse.rotation.x = PI / 2
       450        var sequence := create_tween()
       451        sequence.tween_property(fuse, "position:x", -.28, .22)
       452        sequence.tween_property(house.switch_handle, "rotation:z", .65, .12)
       453        sequence.tween_method(_light_level, 0.0, .62, .09)
       454        sequence.tween_method(_light_level, .62, .13, .11)
       455        sequence.tween_method(_light_level, .13, 1.0, .38).set_trans(Tween.TRANS_SINE)
       456
       457    func _start_reveal() -> void:
       458        add_to_group("modal_interaction")
       459        var player := get_parent().get_node("Player")
       460        player.get_node("UI/Crosshair").hide()
       461        player.get_node("UI/Prompt").hide()
       462        reveal = Camera3D.new()
       463        reveal.fov = 40
       464        hidden_radio.add_child(reveal)
       465        reveal.position = Vector3(.15,.29,.73)
       466        reveal.look_at(hidden_radio.global_position + Vector3(0,.125,.08))
       467        reveal.make_current()
       468        hidden_radio.animate_start()
       469        reveal_tween = create_tween()
       470        if get_node("/root/Settings").get("camera_motion"):
       471            reveal_tween.tween_property(reveal, "position", Vector3(.12,.257,.60), 2).set_trans(Tween.TRANS_SINE)
       472        else:
       473            reveal_tween.tween_interval(2)
       474        reveal_tween.tween_callback(_finish_reveal)
       475
       476    func _finish_reveal() -> void:
       477        if not is_instance_valid(reveal):
       478            return
       479        reveal_tween.kill()
       480        hidden_radio.finish_start()
       481        var player := get_parent().get_node("Player")
       482        player.get_node("CameraPivot/Camera3D").make_current()
       483        player.get_node("UI/Crosshair").show()
       484        player.get_node("UI/Prompt").show()
       485        reveal.queue_free()
       486        reveal = null
       487        remove_from_group("modal_interaction")
    ✓ • 0ms

## Activity

    • Interacted with `/root/f2`

## Assistant

The house builder and per-run state are separated. Seven regression suites passed after each extraction. The GPU smoke test also confirmed the benchmark fix at 75% scale, with a 960×540 render target, a 1024 shadow atlas, and glow disabled.

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        tail -10 "$work"/stage3-chapter_one.log; nl -ba scripts/world/chapter_one.gd | head -215; cat tools/benchmark_perf.gd | tail -92
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [chapter1] PASS
         1    extends Node3D
         2    ## Chapter one extension. All narrative props use the project's interact(actor)
         3    ## contract; chapter flags live here so revisits and repeated inspection are safe.
         4
         5    const Layout = preload("res://scripts/world/house_layout.gd")
         6    var last_safe := Layout.START
         7    var entered_house: bool:
         8        get: return state.entered_house
         9    var recoveries := 0
        10    const HouseBuilder = preload("res://scripts/world/house_builder.gd")
        11    var house: HouseBuilder.Handles
        12    var hidden_radio: Radio:
        13        get: return house.hidden_radio
        14    var power_lights: Array[OmniLight3D]:
        15        get: return house.power_lights
        16
        17    const CHAPTER_TRANSMISSION = preload("res://resources/transmissions/chapter_one_call.tres")
        18    const ChapterHints = preload("res://scripts/world/chapter_hints.gd")
        19    const FuseBoard = preload("res://scripts/world/fuse_board.gd")
        20    var hints: ChapterHints
        21    var board: FuseBoard
        22    var hint_elapsed: float:
        23        get: return hints.hint_elapsed
        24        set(value): hints.hint_elapsed = value
        25    var hint_level: int:
        26        get: return hints.hint_level
        27    var hint_objective: String:
        28        get: return hints.hint_objective
        29
        30    const FAMILY_PHOTO = HouseBuilder.FAMILY_PHOTO
        31    const BRIAN_PHOTO = HouseBuilder.BRIAN_PHOTO
        32    const PHOTO_VIEW := preload("res://scenes/interactables/photo_view.tscn")
        33    var photo_view: CanvasLayer
        34    var can_move_frame := false
        35    @onready var player_body: PlayerController = get_parent().get_node("Player")
        36    @onready var hud: PlayerHud = player_body.get_node("UI")
        37
        38    const ChapterState = preload("res://scripts/world/chapter_state.gd")
        39    var state := ChapterState.new()
        40    var flags: Dictionary:
        41        get: return state.flags()
        42
        43    var radio_open := false
        44    var tuned_frequency := 87.5
        45    var radio_panel: PanelContainer
        46    var radio_readout: Label
        47    var radio_meter: ProgressBar
        48
        49    func _ready() -> void:
        50        add_to_group("chapter_progression")
        51        house = HouseBuilder.new().build(self)
        52        board = FuseBoard.new(house, get_parent())
        53        add_child(board)
        54        board.warning_due.connect(_play_first_warning_after_power)
        55        hints = ChapterHints.new(player_body, state, hidden_radio)
        56        add_child(hints)
        57        _set_scene_lighting(false)
        58        last_safe = player_body.position
        59        if Layout.inside(player_body.position):
        60            _enter_house()
        61        else:
        62            hints.arrival_guidance()
        63
        64    func _enter_house() -> void:
        65        state.enter_house()
        66        hints.show_initial_guidance.call_deferred()
        67
        68    func _process(delta: float) -> void:
        69        if state.chapter_completed or not entered_house or not Layout.inside(player_body.position):
        70            return
        71        if Layout.STUDY.has_point(Vector2(player_body.position.x, player_body.position.z)):
        72            state.visit_study()
        73        hints.advance(delta)
        74
        75    func on_first_warning() -> void:
        76        if state.hear_warning():
        77            board.flicker()
        78
        79    func _play_first_warning_after_power() -> void:
        80        if not is_inside_tree() or not state.warning_pending:
        81            return
        82        if is_instance_valid(hidden_radio):
        83            hidden_radio.play_first_warning()
        84            _start_reveal()
        85
        86    func on_hidden_radio_interacted() -> void:
        87        state.visit_study()
        88        if not state.powered:
        89            hud.show_message("El receptor está apagado.")
        90        elif not state.first_warning_heard:
        91            hud.show_message("Se oye un zumbido.")
        92        elif not state.research_note_read:
        93            hud.show_message("Hay marcas a lápiz en el dial. ¿Dónde anotaron las frecuencias?")
        94        elif state.correct_frequency_found:
        95            hud.show_message("La señal se perdió." if state.hidden_button_found else CHAPTER_TRANSMISSION.subtitles)
        96        else:
        97            _open_radio()
        98
        99    func _input(event: InputEvent) -> void:
       100        if photo_view:
       101            if event.is_action_pressed("interact") or event.is_action_pressed("ui_cancel"):
       102                _close_photo(event.is_action_pressed("interact"))
       103                get_viewport().set_input_as_handled()
       104            return
       105        if is_instance_valid(reveal):
       106            if event is InputEventKey and event.pressed and event.keycode in [KEY_SPACE, KEY_ENTER]:
       107                _finish_reveal()
       108                get_viewport().set_input_as_handled()
       109            return
       110        if not radio_open:
       111            return
       112        if event is InputEventKey and event.pressed and not event.echo:
       113            if event.keycode == KEY_LEFT or event.keycode == KEY_A:
       114                tuned_frequency = maxf(87.5, tuned_frequency - 0.1)
       115                _update_radio_feedback()
       116                get_viewport().set_input_as_handled()
       117            elif event.keycode == KEY_RIGHT or event.keycode == KEY_D:
       118                tuned_frequency = minf(90.0, tuned_frequency + 0.1)
       119                _update_radio_feedback()
       120                get_viewport().set_input_as_handled()
       121            elif event.keycode == KEY_ESCAPE or event.keycode == KEY_ENTER:
       122                _close_radio()
       123                get_viewport().set_input_as_handled()
       124
       125    var safeguards := true
       126
       127    func _physics_process(_delta: float) -> void:
       128        if not entered_house and Layout.ENTRY.has_point(Vector2(player_body.position.x, player_body.position.z)):
       129            _enter_house()
       130        if not safeguards:
       131            return
       132        if not Layout.playable(player_body.position):
       133            recoveries += 1
       134            push_warning("Outside house at %s" % player_body.position)
       135            player_body.position = last_safe
       136            player_body.velocity = Vector3.ZERO
       137        elif player_body.is_on_floor():
       138            last_safe = player_body.position
       139
       140    func _set_scene_lighting(powered: bool) -> void:
       141        board.set_lighting(powered)
       142
       143    func _inspect_photo(family: bool) -> void:
       144        player_body.stop_thought()
       145        add_to_group("modal_interaction")
       146        photo_view = PHOTO_VIEW.instantiate()
       147        add_child(photo_view)
       148        photo_view.get_node("Print").texture = FAMILY_PHOTO if family else BRIAN_PHOTO
       149        state.inspect_photo(family)
       150        can_move_frame = family and state.can_move_frame()
       151        var caption := ""
       152        if family:
       153            caption = "Mamá, papá y yo. ¿Quién dibujó a alguien más a mi lado?"
       154        else:
       155            caption = "Ese día en el río estaba solo. Me acuerdo de este banco."
       156        if state.saw_family_photo and state.saw_river_photo:
       157            caption = "La misma tinta azul en las dos fotos. Siempre a mi lado."
       158        photo_view.get_node("Caption").text = caption
       159        photo_view.get_node("Action").text = "[E] Mover el marco     [Esc] Volver" if can_move_frame else "[E] Volver"
       160
       161    func _close_photo(confirm: bool) -> void:
       162        photo_view.queue_free()
       163        photo_view = null
       164        remove_from_group("modal_interaction")
       165        if confirm and can_move_frame and state.move_frame():
       166            _reveal_hidden_button()
       167            hud.show_message("Hay una marca en la pared, justo donde estaba el marco.")
       168
       169    func handle_prop(key: String, _prompt: String, line: String) -> void:
       170        if state.chapter_completed:
       171            return
       172        match key:
       173            "fuse_box":
       174                board.interact(state, player_body)
       175                return
       176            "fuse_found":
       177                if not state.take_fuse(): return
       178                house.spare_fuse_body.queue_free()
       179                line = "Un fusible de repuesto. El filamento está intacto."
       180            "research_note_read":
       181                state.visit_study()
       182                if not state.first_warning_heard:
       183                    line = "Reconozco la letra de los dos. Con esta luz apenas distingo las cifras."
       184                elif state.read_notebook():
       185                    hints.read_research()
       186                    return
       187                else:
       188                    line = "Dos fechas distintas. La misma hora y la misma señal. 03:17 — 88,7 MHz."
       189            "photographs_examined", "brian_photo":
       190                _inspect_photo(key == "photographs_examined")
       191                return
       192            "hidden_button":
       193                if not state.press_button(): return
       194                _reveal_hidden_access()
       195                line = "Una nota pegada al panel dice «Ya no podemos apagarla»."
       196            "hidden_access_revealed":
       197                line = "Una junta en la madera. No hay cerradura ni manija."
       198            "chapter_completed":
       199                if not state.finish(): return
       200                player_body.stop_thought()
       201                _play_ending()
       202                return
       203            "hall_explored":
       204                state.examine_clock()
       205        player_body.stop_thought()
       206        hud.show_message(line)
       207
       208    func _reveal_hidden_access() -> void:
       209        if is_instance_valid(house.hidden_button_body):
       210            house.hidden_button_body.collision_layer=0
       211            house.hidden_button_body.collision_mask=0
       212            house.hidden_button_body.queue_free()
       213            house.hidden_button_body=null
       214            house.hidden_button_collision=null
       215        if not is_instance_valid(house.hidden_panel_body):
            var pose_result := _summarize(samples)
            pose_result["pose"] = pose_name
            pose_results.append(pose_result)
            print("[benchmark] %s/%s/%s/%s: %.1f FPS, p99 %.2f ms" % [
                    location, state, pose_name, root.get_node("Settings").quality,
                    pose_result.mean_fps, pose_result.p99_frame_time_ms])
        var result := {
            "load_ms": load_ms,
            "render_size": _dimensions(probe.render_size),
            "readback": applied,
            "poses": pose_results,
            "aggregate": _summarize(aggregate_samples),
        }
        scene.queue_free()
        await process_frame
        return result
    
    func _place_camera(player: CharacterBody3D, camera: Camera3D, flashlight: SpotLight3D, pose: Dictionary) -> void:
        var position: Vector3 = pose["position"]
        var target: Vector3 = pose["target"]
        player.global_position = position
        player.velocity = Vector3.ZERO
        var flat_target := Vector3(target.x, position.y, target.z)
        if flat_target.distance_to(position) > 0.01:
            player.look_at(flat_target, Vector3.UP)
        camera.look_at(target, Vector3.UP)
        if flashlight != null:
            flashlight.call("set_enabled", bool(pose["flashlight"]))
    
    func _new_samples() -> Dictionary:
        var samples := {}
        for key: String in SAMPLE_KEYS:
            samples[key] = []
        return samples
    
    func _record_sample(samples: Dictionary, viewport_rid: RID, elapsed_us: int) -> void:
        samples["frame_times_ms"].append(elapsed_us / 1000.0)
        samples["cpu_render_ms"].append(RenderingServer.viewport_get_measured_render_time_cpu(viewport_rid))
        samples["gpu_render_ms"].append(RenderingServer.viewport_get_measured_render_time_gpu(viewport_rid))
        samples["draw_calls"].append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
        samples["objects"].append(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
        samples["primitives"].append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
        samples["video_mem_bytes"].append(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED))
    
    func _summarize(samples: Dictionary) -> Dictionary:
        var frame_times: Array = samples["frame_times_ms"].duplicate()
        frame_times.sort()
        var mean_frame_time := _mean(frame_times)
        return {
            "sample_count": frame_times.size(),
            "mean_fps": 1000.0 / mean_frame_time if mean_frame_time > 0.0 else 0.0,
            "mean_frame_time_ms": mean_frame_time,
            "p95_frame_time_ms": _percentile(frame_times, 0.95),
            "p99_frame_time_ms": _percentile(frame_times, 0.99),
            "mean_cpu_render_ms": _mean(samples["cpu_render_ms"]),
            "mean_gpu_render_ms": _mean(samples["gpu_render_ms"]),
            "mean_draw_calls": _mean(samples["draw_calls"]),
            "mean_objects": _mean(samples["objects"]),
            "mean_primitives": _mean(samples["primitives"]),
            "mean_video_mem_bytes": _mean(samples["video_mem_bytes"]),
        }
    
    func _mean(values: Array) -> float:
        if values.is_empty():
            return 0.0
        var total := 0.0
        for value in values:
            total += float(value)
        return total / float(values.size())
    
    func _percentile(sorted_values: Array, fraction: float) -> float:
        if sorted_values.is_empty():
            return 0.0
        var index := clampi(int(ceil(float(sorted_values.size()) * fraction)) - 1, 0, sorted_values.size() - 1)
        return float(sorted_values[index])
    
    func _write_report(report: Dictionary) -> bool:
        var absolute_out := ProjectSettings.globalize_path(options.out_path)
        DirAccess.make_dir_recursive_absolute(absolute_out.get_base_dir())
        var file := FileAccess.open(options.out_path, FileAccess.WRITE)
        if file == null:
            push_error("Cannot write performance report: " + options.out_path)
            return false
        file.store_string(JSON.stringify(report, "\t"))
        file.flush()
        var success := file.get_error() == OK
        file.close()
        if success:
            print("[benchmark] report -> ", absolute_out)
        else:
            push_error("Could not finish writing " + absolute_out)
        return success
    ✓ • 539ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        cp scripts/world/chapter_one.gd "$work/stage2.gd"
        cat > "$work/stage3.py" <<'PY'
        from pathlib import Path
        world=Path('scripts/world')
        orig=Path(__file__).with_name('stage2.gd').read_text().splitlines(True)
        def lines(i,j):return ''.join(orig[i-1:j])
        hints='''extends Node
        ## Pause-aware narration and escalating hints scoped to this run.
        const Layout = preload("res://scripts/world/house_layout.gd")
        const ChapterState = preload("res://scripts/world/chapter_state.gd")
        '''+lines(18,52)+'''
        var player_body: PlayerController
        var hud: PlayerHud
        var state: ChapterState
        var hidden_radio: Radio
        
        func _init(player: PlayerController, run: ChapterState, radio: Radio) -> void:
        	player_body = player
        	hud = player.get_node("UI")
        	state = run
        	hidden_radio = radio
        
        '''+lines(82,87).replace('_arrival_guidance','arrival_guidance').replace('not entered_house','not state.entered_house')+lines(92,107).replace('_show_initial_guidance','show_initial_guidance')+'''func read_research() -> void:
        	_think("parents")
        	hud.show_message(THOUGHTS.parents[1] + "\\n«03:17 — 88,7 MHz» · «Otra vez a las 03:17 — 88,7 MHz»",
        			maxf(9.0, player_body.thought_voice.stream.get_length() + 0.5))
        
        func advance(delta: float) -> void:
        '''+lines(113,128).replace('photo_view or objective.is_empty() or hint_level >= 2 or is_instance_valid(reveal)','objective.is_empty() or hint_level >= 2 or get_tree().has_group("modal_interaction")')
        (world/'chapter_hints.gd').write_text(hints.rstrip()+'\n')
        board='''extends Node
        ## The current single-feed fuse box owns its feedback, relay and light ramp.
        const HouseBuilder = preload("res://scripts/world/house_builder.gd")
        const ChapterState = preload("res://scripts/world/chapter_state.gd")
        
        signal warning_due
        
        var house: HouseBuilder.Handles
        var main: Node
        
        func _init(handles: HouseBuilder.Handles, level: Node) -> void:
        	house = handles
        	main = level
        
        func interact(state: ChapterState, player: PlayerController) -> void:
        	player.stop_thought()
        	if state.powered:
        		player.hud.show_message("La corriente volvió.")
        	elif state.restore_power():
        		_restore_power()
        		var delay := create_tween()
        		delay.tween_interval(1.0)
        		delay.tween_callback(warning_due.emit)
        	else:
        		player.hud.show_message("Falta un fusible. El soporte está vacío.")
        
        func flicker() -> void:
        '''+lines(132,139).replace('get_parent().','main.')+lines(445,456)+lines(202,268).replace('_set_scene_lighting','set_lighting').replace('in power_lights:', 'in house.power_lights:').replace('\tvar main := get_parent()\n\tif main == null:\n\t\treturn\n','')
        (world/'fuse_board.gd').write_text(board.rstrip()+'\n')
        ch=lines(1,17)+'''const ChapterHints = preload("res://scripts/world/chapter_hints.gd")
        const FuseBoard = preload("res://scripts/world/fuse_board.gd")
        var hints: ChapterHints
        var board: FuseBoard
        var hint_elapsed: float:
        	get: return hints.hint_elapsed
        	set(value): hints.hint_elapsed = value
        var hint_level: int:
        	get: return hints.hint_level
        var hint_objective: String:
        	get: return hints.hint_objective
        
        '''+lines(53,74)+'''	board = FuseBoard.new(house, get_parent())
        	add_child(board)
        	board.warning_due.connect(_play_first_warning_after_power)
        	hints = ChapterHints.new(player_body, state, hidden_radio)
        	add_child(hints)
        '''+lines(75,81).replace('_arrival_guidance()', 'hints.arrival_guidance()')+lines(88,91).replace('_show_initial_guidance','hints.show_initial_guidance')+lines(108,112)+'''	hints.advance(delta)
        
        func on_first_warning() -> void:
        	if state.hear_warning():
        		board.flicker()
        
        '''+lines(140,140)+lines(142,202)+'''	board.set_lighting(powered)
        
        '''+lines(269,299)+'''			board.interact(state, player_body)
        			return
        '''+lines(309,444)+lines(457,487)
        ch=''.join(('\t\t\t\thints.read_research()\n' if '_think("parents")' in l else l) for l in ch.splitlines(True) if 'THOUGHTS.parents' not in l)
        (world/'chapter_one.gd').write_text(ch)
        PY
        python3 "$work/stage3.py"
        bash "$work/check.sh" stage3
    [chapter1] PASS
    [house] PASS
    [reveal] PASS
    [arrival] PASS
    [ux-regressions] RESULT: PASS
    [graphics] RESULT: PASS (all checks green)
    [storm] PASS
    ✓ • 11.13s

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        cp scripts/world/chapter_one.gd "$work/stage3.gd"; nl -ba scripts/world/chapter_one.gd | tail -103; cat scripts/world/fuse_board.gd | head -52; cat tests/benchmark_check.gd
       239            tween.tween_property(house.family_photographs_body, "position", shifted_position + Vector3(0,0,.025), 0.45) \
       240                .set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
       241            tween.tween_property(house.family_photographs_body, "position", shifted_position, .14)
       242        if is_instance_valid(house.hidden_button_body):
       243            house.hidden_button_body.visible=true
       244        if is_instance_valid(house.hidden_button_collision):
       245            house.hidden_button_collision.disabled=false
       246
       247    func _open_radio() -> void:
       248        if radio_panel == null:
       249            _build_radio_ui()
       250        radio_open=true
       251        radio_panel.visible=true
       252        add_to_group("modal_interaction")
       253        _update_radio_feedback()
       254
       255    func _close_radio() -> void:
       256        radio_open=false
       257        if radio_panel: radio_panel.visible=false
       258        remove_from_group("modal_interaction")
       259
       260    func _build_radio_ui() -> void:
       261        var layer:=CanvasLayer.new(); layer.layer=20; add_child(layer)
       262        radio_panel=PanelContainer.new(); radio_panel.set_anchors_preset(Control.PRESET_CENTER); radio_panel.position=Vector2(-250,-140); radio_panel.size=Vector2(500,280); radio_panel.visible=false; layer.add_child(radio_panel)
       263        var box:=VBoxContainer.new(); box.add_theme_constant_override("separation",16); radio_panel.add_child(box)
       264        var title:=Label.new(); title.text="RECEPTOR DE ONDA CORTA"; title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; box.add_child(title)
       265        radio_readout=Label.new(); radio_readout.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; radio_readout.add_theme_font_size_override("font_size",28); box.add_child(radio_readout)
       266        radio_meter=ProgressBar.new(); radio_meter.max_value=100; radio_meter.show_percentage=false; box.add_child(radio_meter)
       267        var controls:=Label.new(); controls.text="← / → o A / D: sintonizar\nEnter / Esc: cerrar"; controls.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; box.add_child(controls)
       268
       269    func _update_radio_feedback() -> void:
       270        if not radio_panel: return
       271        hidden_radio.set_frequency(tuned_frequency)
       272        var distance:=absf(tuned_frequency-float(CHAPTER_TRANSMISSION.get("frequency_mhz")))
       273        var strength:=clampf(1.0-distance/0.75,0.0,1.0)
       274        var locked:=distance <= float(CHAPTER_TRANSMISSION.get("tolerance_mhz"))
       275        radio_meter.value=strength*100.0
       276        radio_readout.text="%.1f MHz   •   %s" % [tuned_frequency, "SEÑAL" if locked else ("INTERFERENCIA" if strength>0.15 else "ESTÁTICA")]
       277        if locked and state.receive_call(CHAPTER_TRANSMISSION):
       278            if is_instance_valid(hidden_radio):
       279                hidden_radio.play_transmission(str(CHAPTER_TRANSMISSION.get("subtitles")))
       280            _close_radio()
       281
       282    func _play_ending() -> void:
       283        var player := get_parent().get_node("Player")
       284        player.process_mode = Node.PROCESS_MODE_DISABLED
       285        player.get_node("UI").hide()
       286        var layer := CanvasLayer.new()
       287        layer.name = "ChapterEnding"
       288        layer.layer = 19 # Keep pause controls above the ending.
       289        add_child(layer)
       290        var black := ColorRect.new()
       291        black.color = Color(0, 0, 0, 0)
       292        black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
       293        layer.add_child(black)
       294        var message := Label.new()
       295        message.text = "Desde abajo: «Brian... ¿estás ahí?»\n\nLa radio se enciende a tu espalda.\n\nNO DEBERÍAS HABER VUELTO."
       296        message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
       297        message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
       298        message.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
       299        layer.add_child(message)
       300
       301        var sequence := create_tween()
       302        sequence.tween_interval(3.0)
       303        sequence.tween_property(black, "color:a", 1.0, 2.5)
       304        sequence.tween_interval(2.0)
       305        sequence.tween_callback(message.hide)
       306        sequence.tween_callback(get_parent().get_node("PauseMenu").show_chapter_end)
       307
       308    var reveal: Camera3D
       309    var reveal_tween: Tween
       310
       311    func _start_reveal() -> void:
       312        add_to_group("modal_interaction")
       313        var player := get_parent().get_node("Player")
       314        player.get_node("UI/Crosshair").hide()
       315        player.get_node("UI/Prompt").hide()
       316        reveal = Camera3D.new()
       317        reveal.fov = 40
       318        hidden_radio.add_child(reveal)
       319        reveal.position = Vector3(.15,.29,.73)
       320        reveal.look_at(hidden_radio.global_position + Vector3(0,.125,.08))
       321        reveal.make_current()
       322        hidden_radio.animate_start()
       323        reveal_tween = create_tween()
       324        if get_node("/root/Settings").get("camera_motion"):
       325            reveal_tween.tween_property(reveal, "position", Vector3(.12,.257,.60), 2).set_trans(Tween.TRANS_SINE)
       326        else:
       327            reveal_tween.tween_interval(2)
       328        reveal_tween.tween_callback(_finish_reveal)
       329
       330    func _finish_reveal() -> void:
       331        if not is_instance_valid(reveal):
       332            return
       333        reveal_tween.kill()
       334        hidden_radio.finish_start()
       335        var player := get_parent().get_node("Player")
       336        player.get_node("CameraPivot/Camera3D").make_current()
       337        player.get_node("UI/Crosshair").show()
       338        player.get_node("UI/Prompt").show()
       339        reveal.queue_free()
       340        reveal = null
       341        remove_from_group("modal_interaction")
    extends Node
    ## The current single-feed fuse box owns its feedback, relay and light ramp.
    const HouseBuilder = preload("res://scripts/world/house_builder.gd")
    const ChapterState = preload("res://scripts/world/chapter_state.gd")
    
    signal warning_due
    
    var house: HouseBuilder.Handles
    var main: Node
    
    func _init(handles: HouseBuilder.Handles, level: Node) -> void:
        house = handles
        main = level
    
    func interact(state: ChapterState, player: PlayerController) -> void:
        player.stop_thought()
        if state.powered:
            player.hud.show_message("La corriente volvió.")
        elif state.restore_power():
            _restore_power()
            var delay := create_tween()
            delay.tween_interval(1.0)
            delay.tween_callback(warning_due.emit)
        else:
            player.hud.show_message("Falta un fusible. El soporte está vacío.")
    
    func flicker() -> void:
        var lamp:=main.get_node_or_null("CeilingLamp/Light") as OmniLight3D
        if lamp:
            var tween:=create_tween()
            tween.tween_property(lamp,"light_energy",0.15,0.1)
            tween.tween_property(lamp,"light_energy",2.7,0.12).set_delay(0.12)
            tween.tween_property(lamp,"light_energy",0.0,0.08).set_delay(0.4)
            tween.tween_property(lamp,"light_energy",2.7,0.7).set_delay(0.3)
    
    func _restore_power() -> void:
        var fuse := house.installed_fuse
        fuse.visible = true
        fuse.position = Vector3(-.14,.015,-.035)
        fuse.rotation.x = PI / 2
        var sequence := create_tween()
        sequence.tween_property(fuse, "position:x", -.28, .22)
        sequence.tween_property(house.switch_handle, "rotation:z", .65, .12)
        sequence.tween_method(_light_level, 0.0, .62, .09)
        sequence.tween_method(_light_level, .62, .13, .11)
        sequence.tween_method(_light_level, .13, 1.0, .38).set_trans(Tween.TRANS_SINE)
    
    func set_lighting(powered: bool) -> void:
        _light_level(1.0 if powered else 0.0)
    
    func _light_level(level: float) -> void:
        var levels := {"kitchen": level, "hall": smoothstep(.25, 1, level), "other": smoothstep(.65, 1, level)}
    extends "res://tools/benchmark_perf.gd"
    ## Exercise the actual parser and renderer settings without timing a dummy GPU.
    
    var failures: Array[String] = []
    
    func _initialize() -> void:
        _check_benchmark.call_deferred()
    
    func _check(ok: bool, message: String) -> void:
        if not ok:
            failures.append(message)
    
    func _check_arguments() -> void:
        var args := PackedStringArray(["--presets=medium", "--set=positional_shadow_atlas_size=1024", "--no=glow"])
        _check(options.parse(args).is_empty(), "Rejected valid overrides")
        _check(options.presets == PackedStringArray(["medium"]), "Incorrect presets")
        _check(options.overrides == {"positional_shadow_atlas_size": 1024, "glow": false},
                "Lost the override after the second '='")
        var custom := Options.new()
        var error := custom.parse(["--out=user://a=b.json", "--scale=0.75", "--size=960x540",
                "--warmup=30", "--samples=600", "--seed=42", "--live-storm",
                "--set=grain_strength=0.003", "--set=shadows=true", "--no=ssao,glow"])
        _check(error.is_empty(), error)
        _check(custom.out_path == "user://a=b.json" and custom.render_scale == 0.75 and
                custom.size == Vector2i(960, 540), "Invalid output configuration")
        _check(custom.warmup == 30 and custom.samples == 600 and custom.storm_seed == 42 and
                custom.live_storm, "Lost timing or weather arguments")
        _check(custom.overrides == {"grain_strength": 0.003, "shadows": true, "ssao": false,
                "glow": false}, "Incorrect override types")
        for arg in ["--set=glow", "--set=glow=yes", "--set=ssao_quality=999", "--set=label=1",
                "--set=shadow_softness=-1", "--set=msaa_3d=1.5", "--set=grain_strength=NaN",
                "--set=positional_shadow_atlas_size=999", "--set=rain_streaks=7601",
                "--no=glow,typo", "--no=ssao,ssao", "--samples=0", "--warmup=-1", "--seed=x",
                "--presets=low,high,wrong", "--size=1280x720h", "--scale=0.8", "--typo=1"]:
            _check(not Options.new().parse([arg]).is_empty(), "Silently accepted " + arg)
        _check(not Options.new().parse(["--set=glow=true", "--no=glow"]).is_empty(),
                "Accepted conflicting overrides")
    
    func _check_benchmark() -> void:
        _check_arguments()
        var settings := root.get_node("Settings")
        var graphics := root.get_node("Graphics")
        settings.set_quality("medium")
        graphics.set_profile_overrides(options.overrides)
        var scene := (load(SCENES.main) as PackedScene).instantiate()
        root.add_child(scene)
        var storm := scene.get_node("Storm")
        storm.freeze_weather(2.5)
        await process_frame
        await process_frame
        _check(storm.elapsed == 2.5 and not storm.lightning.visible, "Fixed weather drifted")
        _check(graphics.profile.positional_shadow_atlas_size == 1024 and not graphics.profile.glow,
                "Overrides lost from profile")
        var applied := _readback(scene)
        _check(applied.positional_shadow_atlas_size == 1024 and not applied.glow,
                "Viewport or newly added environment missed the override")
        var timings := _new_samples()
        for i in range(600, 0, -1):
            timings.frame_times_ms.append(float(i))
        var summary := _summarize(timings)
        _check(summary.sample_count == 600 and summary.p95_frame_time_ms == 570.0 and
                summary.p99_frame_time_ms == 594.0, "Incorrect percentile for a release run")
        settings.set_quality("high")
        applied = _readback(scene)
        _check(applied.positional_shadow_atlas_size == 1024 and not applied.glow and applied.volumetric_fog,
                "Preset change lost overrides or retained old preset values")
        settings.set_quality("medium")
        graphics.set_profile_overrides({"reflection_probe": false, "shadows": false,
                "rain_streaks": 100, "grain_strength": 0.0, "vignette_strength": 0.0})
        var overlay := scene.get_node("PostFX/Overlay") as ColorRect
        var moon := scene.get_node("LightingRig/Moonlight") as DirectionalLight3D
        applied = _readback(scene)
        _check(not applied.reflection_probe and not moon.shadow_enabled and not overlay.visible and
                applied.rain_streaks == 100, "Existing scene ignored temporary graphics settings")
        graphics.set_profile_overrides({})
        settings.reload()
        applied = _readback(scene)
        _check(applied.positional_shadow_atlas_size == 2048 and applied.glow and applied.reflection_probe
                and moon.shadow_enabled and overlay.visible and applied.rain_streaks == 5200,
                "Ordinary Medium settings changed after the run")
        if not await AudioTeardown.drain(self, scene):
            failures.append("Audio did not finish")
        for failure in failures:
            push_error(failure)
        if failures.is_empty():
            print("[benchmark] PASS")
        quit(0 if failures.is_empty() else 1)
    ✓ • 0ms

## Activity

    • Completed `/root/f2`

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        head -25 "$work/stage4-chapter_one.log"; cat scripts/world/chapter_one.gd; tail -54 scripts/world/chapter_sequences.gd; git status --short
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [chapter1] PASS
    extends Node3D
    ## Coordinate prop interactions, progression and the connected level.
    
    const Layout = preload("res://scripts/world/house_layout.gd")
    const HouseBuilder = preload("res://scripts/world/house_builder.gd")
    const ChapterHints = preload("res://scripts/world/chapter_hints.gd")
    const FuseBoard = preload("res://scripts/world/fuse_board.gd")
    const ChapterState = preload("res://scripts/world/chapter_state.gd")
    const Interactions = preload("res://scripts/player/interaction_controller.gd")
    const Sequences = preload("res://scripts/world/chapter_sequences.gd")
    const RadioTuner = preload("res://scripts/interactables/radio_tuner.gd")
    const CHAPTER_TRANSMISSION = preload("res://resources/transmissions/chapter_one_call.tres")
    const FAMILY_PHOTO = HouseBuilder.FAMILY_PHOTO
    const BRIAN_PHOTO = HouseBuilder.BRIAN_PHOTO
    const PHOTO_VIEW := preload("res://scenes/interactables/photo_view.tscn")
    
    var interactions: Interactions
    var sequences: Sequences
    var tuner: RadioTuner
    var photo_view: CanvasLayer
    var house: HouseBuilder.Handles
    var hints: ChapterHints
    var board: FuseBoard
    var state := ChapterState.new()
    var last_safe := Layout.START
    var recoveries := 0
    var safeguards := true
    @onready var player_body: PlayerController = get_parent().get_node("Player")
    @onready var hud: PlayerHud = player_body.get_node("UI")
    
    # Compatibility views for existing chapter checks and capture tools.
    var entered_house: bool:
        get: return state.entered_house
    var flags: Dictionary:
        get: return state.flags()
    var hidden_radio: Radio:
        get: return house.hidden_radio
    var power_lights: Array[OmniLight3D]:
        get: return house.power_lights
    var hint_elapsed: float:
        get: return hints.hint_elapsed
        set(value): hints.hint_elapsed = value
    var hint_level: int:
        get: return hints.hint_level
    var hint_objective: String:
        get: return hints.hint_objective
    var radio_open: bool:
        get: return tuner.visible
    var tuned_frequency: float:
        get: return tuner.frequency
        set(value): tuner.frequency = value
    var reveal: Camera3D:
        get: return sequences.reveal
    
    func _ready() -> void:
        add_to_group("chapter_progression")
        house = HouseBuilder.new().build(self)
        interactions = Interactions.new(player_body)
        add_child(interactions)
        sequences = Sequences.new(house, interactions)
        add_child(sequences)
        tuner = RadioTuner.new()
        hidden_radio.add_child(tuner)
        tuner.locked.connect(_receive_call)
        tuner.dismissed.connect(_close_radio)
        board = FuseBoard.new(house, get_parent())
        add_child(board)
        board.warning_due.connect(_play_first_warning_after_power)
        hints = ChapterHints.new(player_body, state, hidden_radio)
        add_child(hints)
        _set_scene_lighting(false)
        last_safe = player_body.position
        if Layout.inside(player_body.position):
            _enter_house()
        else:
            hints.arrival_guidance()
    
    func _enter_house() -> void:
        state.enter_house()
        hints.show_initial_guidance.call_deferred()
    
    func _process(delta: float) -> void:
        if state.chapter_completed or not entered_house or not Layout.inside(player_body.position):
            return
        if Layout.STUDY.has_point(Vector2(player_body.position.x, player_body.position.z)):
            state.visit_study()
        hints.advance(delta)
    
    func on_first_warning() -> void:
        if state.hear_warning():
            board.flicker()
    
    func _play_first_warning_after_power() -> void:
        if interactions.active:
            await interactions.closed
        if not is_inside_tree() or not state.warning_pending:
            return
        if is_instance_valid(hidden_radio):
            hidden_radio.play_first_warning()
            sequences.start_reveal()
    
    func on_hidden_radio_interacted() -> void:
        if interactions.active or state.chapter_completed:
            return
        state.visit_study()
        if not state.powered:
            hud.show_message("El receptor está apagado.")
        elif not state.first_warning_heard:
            hud.show_message("Se oye un zumbido.")
        elif not state.research_note_read:
            hud.show_message("Hay marcas a lápiz en el dial. ¿Dónde anotaron las frecuencias?")
        elif state.correct_frequency_found:
            hud.show_message("La señal se perdió." if state.hidden_button_found else CHAPTER_TRANSMISSION.subtitles)
        elif interactions.open(tuner.handle_input):
            tuner.open(hidden_radio, CHAPTER_TRANSMISSION)
    
    func _close_radio() -> void:
        tuner.hide()
        interactions.close()
    
    func _update_radio_feedback() -> void:
        tuner.refresh()
    
    func _receive_call() -> void:
        if state.receive_call(CHAPTER_TRANSMISSION):
            hidden_radio.play_transmission(CHAPTER_TRANSMISSION.subtitles)
            _close_radio()
    
    func _physics_process(_delta: float) -> void:
        if not entered_house and Layout.ENTRY.has_point(Vector2(player_body.position.x, player_body.position.z)):
            _enter_house()
        if not safeguards:
            return
        if not Layout.playable(player_body.position):
            recoveries += 1
            push_warning("Outside house at %s" % player_body.position)
            player_body.position = last_safe
            player_body.velocity = Vector3.ZERO
        elif player_body.is_on_floor():
            last_safe = player_body.position
    
    func _set_scene_lighting(powered: bool) -> void:
        board.set_lighting(powered)
    
    func _inspect_photo(family: bool) -> void:
        player_body.stop_thought()
        state.inspect_photo(family)
        photo_view = PHOTO_VIEW.instantiate()
        add_child(photo_view)
        photo_view.display(FAMILY_PHOTO if family else BRIAN_PHOTO, family,
                state.saw_family_photo and state.saw_river_photo, family and state.can_move_frame())
        photo_view.dismissed.connect(_close_photo)
        interactions.open(photo_view.handle_input)
    
    func _close_photo(move_frame: bool) -> void:
        photo_view = null
        interactions.close()
        if move_frame and state.move_frame():
            sequences.reveal_hidden_button()
            hud.show_message("Hay una marca en la pared, justo donde estaba el marco.")
    
    func _reveal_hidden_access() -> void:
        sequences.reveal_hidden_access()
    
    func handle_prop(key: String, _prompt: String, line: String) -> void:
        if state.chapter_completed or interactions.active:
            return
        match key:
            "fuse_box":
                board.interact(state, player_body)
                return
            "fuse_found":
                if not state.take_fuse(): return
                house.spare_fuse_body.queue_free()
                line = "Un fusible de repuesto. El filamento está intacto."
            "research_note_read":
                state.visit_study()
                if not state.first_warning_heard:
                    line = "Reconozco la letra de los dos. Con esta luz apenas distingo las cifras."
                elif state.read_notebook():
                    hints.read_research()
                    return
                else:
                    line = "Dos fechas distintas. La misma hora y la misma señal. 03:17 — 88,7 MHz."
            "photographs_examined", "brian_photo":
                _inspect_photo(key == "photographs_examined")
                return
            "hidden_button":
                if not state.press_button(): return
                _reveal_hidden_access()
                line = "Una nota pegada al panel dice «Ya no podemos apagarla»."
            "hidden_access_revealed":
                line = "Una junta en la madera. No hay cerradura ni manija."
            "chapter_completed":
                if not state.finish(): return
                player_body.stop_thought()
                sequences.play_ending()
                return
            "hall_explored":
                state.examine_clock()
        player_body.stop_thought()
        hud.show_message(line)
        player.get_node("UI").hide()
        var layer := CanvasLayer.new()
        layer.name = "ChapterEnding"
        layer.layer = 19 # Keep pause controls above the ending.
        get_parent().add_child(layer)
        var black := ColorRect.new()
        black.color = Color(0, 0, 0, 0)
        black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        layer.add_child(black)
        var message := Label.new()
        message.text = "Desde abajo: «Brian... ¿estás ahí?»\n\nLa radio se enciende a tu espalda.\n\nNO DEBERÍAS HABER VUELTO."
        message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        message.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        layer.add_child(message)
    
        var sequence := create_tween()
        sequence.tween_interval(3.0)
        sequence.tween_property(black, "color:a", 1.0, 2.5)
        sequence.tween_interval(2.0)
        sequence.tween_callback(message.hide)
        sequence.tween_callback(player.get_parent().get_node("PauseMenu").show_chapter_end)
    
    func start_reveal() -> void:
        if not interactions.open(_handle_reveal_input):
            return
        reveal = Camera3D.new()
        reveal.fov = 40
        house.hidden_radio.add_child(reveal)
        reveal.position = Vector3(.15,.29,.73)
        reveal.look_at(house.hidden_radio.global_position + Vector3(0,.125,.08))
        reveal.make_current()
        house.hidden_radio.animate_start()
        reveal_tween = create_tween()
        if get_node("/root/Settings").get("camera_motion"):
            reveal_tween.tween_property(reveal, "position", Vector3(.12,.257,.60), 2).set_trans(Tween.TRANS_SINE)
        else:
            reveal_tween.tween_interval(2)
        reveal_tween.tween_callback(_finish_reveal)
    
    func _handle_reveal_input(event: InputEvent) -> bool:
        if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_SPACE, KEY_ENTER]:
            _finish_reveal()
            return true
        return false
    
    func _finish_reveal() -> void:
        if not is_instance_valid(reveal):
            return
        reveal_tween.kill()
        house.hidden_radio.finish_start()
        reveal.queue_free()
        reveal = null
        interactions.close()
     M README.md
     M docs/CHAPTER1_PROGRESS.md
     M scenes/interactables/photo_view.tscn
     M scripts/graphics/graphics.gd
     M scripts/settings.gd
     M scripts/world/chapter_one.gd
     M scripts/world/storm.gd
     M tests/phase1_check.gd
     M tests/ux_regressions_check.gd
     M tools/benchmark_perf.gd
    ?? .github/workflows/game-checks.yml
    ?? docs/EPISODE_1_ROADMAP.md
    ?? scripts/interactables/photo_view.gd
    ?? scripts/interactables/radio_tuner.gd
    ?? scripts/player/interaction_controller.gd
    ?? scripts/world/chapter_hints.gd
    ?? scripts/world/chapter_hints.gd.uid
    ?? scripts/world/chapter_sequences.gd
    ?? scripts/world/chapter_state.gd
    ?? scripts/world/chapter_state.gd.uid
    ?? scripts/world/fuse_board.gd
    ?? scripts/world/fuse_board.gd.uid
    ?? scripts/world/house_builder.gd
    ?? scripts/world/house_builder.gd.uid
    ?? tests/benchmark_check.gd
    ?? tests/benchmark_check.gd.uid
    ?? tests/route_check.gd
    ?? tests/route_check.gd.uid
    ?? tools/benchmark_options.gd
    ?? tools/benchmark_options.gd.uid
    ?? tools/test.sh
    ✓ • 571ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        cat > scripts/player/interaction_controller.gd <<'GD'
        extends Node
        ## Exclusive close-ups. The player, camera, flashlight and footsteps use the
        ## modal_interaction group as the shared movement and interaction lock.
        signal closed
        
        var player: PlayerController
        var active := false
        var _handler: Callable
        var _camera: Camera3D
        var _focus: Control
        var _cursor: Input.MouseMode
        var _crosshair_visible: bool
        var _prompt_visible: bool
        
        func _init(actor: PlayerController) -> void:
        	player = actor
        	set_process_input(false)
        
        func open(handler: Callable) -> bool:
        	if active:
        		return false
        	active = true
        	_handler = handler
        	_camera = get_viewport().get_camera_3d()
        	_focus = get_viewport().gui_get_focus_owner()
        	_cursor = Input.mouse_mode
        	_crosshair_visible = player.hud.get_node("Crosshair").visible
        	_prompt_visible = player.hud.prompt_label.visible
        	get_viewport().gui_release_focus()
        	player.velocity = Vector3.ZERO
        	player.hud.get_node("Crosshair").hide()
        	player.hud.prompt_label.hide()
        	add_to_group("modal_interaction")
        	set_process_input(true)
        	return true
        
        func close() -> void:
        	if not active:
        		return
        	active = false
        	set_process_input(false)
        	_handler = Callable()
        	remove_from_group("modal_interaction")
        	player.hud.get_node("Crosshair").visible = _crosshair_visible
        	player.hud.prompt_label.visible = _prompt_visible
        	if is_instance_valid(_camera) and _camera.is_inside_tree():
        		_camera.make_current()
        	Input.mouse_mode = _cursor
        	if is_instance_valid(_focus) and _focus.is_visible_in_tree():
        		_focus.grab_focus()
        	closed.emit()
        
        func _input(event: InputEvent) -> void:
        	if _handler.call(event):
        		get_viewport().set_input_as_handled()
        GD
        cat > scripts/interactables/photo_view.gd <<'GD'
        extends CanvasLayer
        ## The chapter commits a move only when the family frame is confirmed.
        signal dismissed(move_frame: bool)
        
        var can_move_frame := false
        
        func display(texture: Texture2D, family: bool, compared: bool, movable: bool) -> void:
        	$Print.texture = texture
        	can_move_frame = movable
        	if compared:
        		$Caption.text = "La misma tinta azul en las dos fotos. Siempre a mi lado."
        	elif family:
        		$Caption.text = "Mamá, papá y yo. ¿Quién dibujó a alguien más a mi lado?"
        	else:
        		$Caption.text = "Ese día en el río estaba solo. Me acuerdo de este banco."
        	$Action.text = "[E] Mover el marco     [Esc] Volver" if movable else "[E] Volver"
        
        func handle_input(event: InputEvent) -> bool:
        	var confirm := event.is_action_pressed("interact")
        	if not confirm and not event.is_action_pressed("ui_cancel"):
        		return false
        	hide()
        	queue_free()
        	dismissed.emit(confirm and can_move_frame)
        	return true
        GD
        cat > scripts/interactables/radio_tuner.gd <<'GD'
        extends CanvasLayer
        ## Tuning, needle and readout are local to the receiver. Progression decides
        ## whether a lock should start a transmission.
        signal locked
        signal dismissed
        
        var frequency := 87.5
        var radio: Radio
        var station: RadioTransmission
        var readout := Label.new()
        var meter := ProgressBar.new()
        
        func _ready() -> void:
        	layer = 20
        	hide()
        	var panel := PanelContainer.new()
        	add_child(panel)
        	panel.set_anchors_preset(Control.PRESET_CENTER)
        	panel.position = Vector2(-250, -140)
        	panel.size = Vector2(500, 280)
        	var box := VBoxContainer.new()
        	box.add_theme_constant_override("separation", 16)
        	panel.add_child(box)
        	var title := Label.new()
        	title.text = "RECEPTOR DE ONDA CORTA"
        	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        	box.add_child(title)
        	readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        	readout.add_theme_font_size_override("font_size", 28)
        	box.add_child(readout)
        	meter.show_percentage = false
        	box.add_child(meter)
        	var instructions := Label.new()
        	instructions.text = "← / → o A / D: sintonizar\nEnter / Esc: cerrar"
        	instructions.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        	box.add_child(instructions)
        
        func open(receiver: Radio, transmission: RadioTransmission) -> void:
        	radio = receiver
        	station = transmission
        	show()
        	refresh()
        
        func handle_input(event: InputEvent) -> bool:
        	if not event is InputEventKey or not event.pressed or event.echo:
        		return false
        	match event.keycode:
        		KEY_LEFT, KEY_A:
        			frequency = maxf(87.5, frequency - 0.1)
        		KEY_RIGHT, KEY_D:
        			frequency = minf(90.0, frequency + 0.1)
        		KEY_ESCAPE, KEY_ENTER:
        			dismissed.emit()
        			return true
        		_:
        			return false
        	refresh()
        	return true
        
        func refresh() -> void:
        	if not visible:
        		return
        	radio.set_frequency(frequency)
        	var distance := absf(frequency - station.frequency_mhz)
        	var strength := clampf(1.0 - distance / 0.75, 0.0, 1.0)
        	var in_range := distance <= station.tolerance_mhz
        	meter.value = strength * 100.0
        	var reception := "INTERFERENCIA" if strength > 0.15 else "ESTÁTICA"
        	readout.text = "%.1f MHz   •   %s" % [frequency, "SEÑAL" if in_range else reception]
        	if in_range:
        		locked.emit()
        GD
        cat > "$work/stage4.py" <<'PY'
        from pathlib import Path
        world=Path('scripts/world')
        orig=Path(__file__).with_name('stage3.gd').read_text().splitlines(True)
        def lines(i,j):return ''.join(orig[i-1:j])
        p=Path('scenes/interactables/photo_view.tscn')
        s=p.read_text().replace('[node name="PhotoView"', '''[ext_resource type="Script" path="res://scripts/interactables/photo_view.gd" id="1_photo"]
        
        [node name="PhotoView"''').replace('layer = 15','layer = 15\nscript = ExtResource("1_photo")')
        p.write_text(s)
        seq='''extends Node
        ## World animations run on the chapter clock and pause with the scene.
        const HouseBuilder = preload("res://scripts/world/house_builder.gd")
        const Interactions = preload("res://scripts/player/interaction_controller.gd")
        
        var house: HouseBuilder.Handles
        var interactions: Interactions
        var reveal: Camera3D
        var reveal_tween: Tween
        
        func _init(handles: HouseBuilder.Handles, controller: Interactions) -> void:
        	house = handles
        	interactions = controller
        
        '''+lines(208,246).replace('func _reveal_', 'func reveal_')+'''func play_ending() -> void:
        	var player := interactions.player
        '''+lines(284,306).replace('add_child(layer)','get_parent().add_child(layer)').replace('get_parent().get_node("PauseMenu")','player.get_parent().get_node("PauseMenu")')+'''
        func start_reveal() -> void:
        	if not interactions.open(_handle_reveal_input):
        		return
        '''+lines(316,329).replace('hidden_radio','house.hidden_radio')+'''func _handle_reveal_input(event: InputEvent) -> bool:
        	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_SPACE, KEY_ENTER]:
        		_finish_reveal()
        		return true
        	return false
        
        '''+lines(330,334).replace('hidden_radio','house.hidden_radio')+lines(339,340)+'''	interactions.close()
        '''
        (world/'chapter_sequences.gd').write_text(seq)
        ch='''extends Node3D
        ## Coordinate prop interactions, progression and the connected level.
        '''+lines(4,5)+lines(10,10)+lines(18,19)+lines(38,38)+'''const Interactions = preload("res://scripts/player/interaction_controller.gd")
        const Sequences = preload("res://scripts/world/chapter_sequences.gd")
        const RadioTuner = preload("res://scripts/interactables/radio_tuner.gd")
        '''+lines(17,17)+lines(30,32)+'''
        var interactions: Interactions
        var sequences: Sequences
        var tuner: RadioTuner
        var photo_view: CanvasLayer
        '''+lines(11,11)+lines(20,21)+lines(39,39)+lines(6,6)+lines(9,9)+lines(125,125)+lines(35,37)+'''# Compatibility views for existing chapter checks and capture tools.
        '''+lines(7,8)+lines(40,41)+lines(12,15)+lines(22,28)+'''var radio_open: bool:
        	get: return tuner.visible
        var tuned_frequency: float:
        	get: return tuner.frequency
        	set(value): tuner.frequency = value
        var reveal: Camera3D:
        	get: return sequences.reveal
        
        '''+lines(49,51)+'''	interactions = Interactions.new(player_body)
        	add_child(interactions)
        	sequences = Sequences.new(house, interactions)
        	add_child(sequences)
        	tuner = RadioTuner.new()
        	hidden_radio.add_child(tuner)
        	tuner.locked.connect(_receive_call)
        	tuner.dismissed.connect(_close_radio)
        '''+lines(52,79)+'''	if interactions.active:
        		await interactions.closed
        '''+lines(80,86).replace('_start_reveal()', 'sequences.start_reveal()')+'''	if interactions.active or state.chapter_completed:
        		return
        '''+lines(87,98).replace('\telse:\n\t\t_open_radio()','\telif interactions.open(tuner.handle_input):\n\t\ttuner.open(hidden_radio, CHAPTER_TRANSMISSION)')+'''func _close_radio() -> void:
        	tuner.hide()
        	interactions.close()
        
        func _update_radio_feedback() -> void:
        	tuner.refresh()
        
        func _receive_call() -> void:
        	if state.receive_call(CHAPTER_TRANSMISSION):
        		hidden_radio.play_transmission(CHAPTER_TRANSMISSION.subtitles)
        		_close_radio()
        
        '''+lines(127,142)+'''func _inspect_photo(family: bool) -> void:
        	player_body.stop_thought()
        	state.inspect_photo(family)
        	photo_view = PHOTO_VIEW.instantiate()
        	add_child(photo_view)
        	photo_view.display(FAMILY_PHOTO if family else BRIAN_PHOTO, family,
        			state.saw_family_photo and state.saw_river_photo, family and state.can_move_frame())
        	photo_view.dismissed.connect(_close_photo)
        	interactions.open(photo_view.handle_input)
        
        func _close_photo(move_frame: bool) -> void:
        	photo_view = null
        	interactions.close()
        	if move_frame and state.move_frame():
        		sequences.reveal_hidden_button()
        '''+lines(167,168)+'''func _reveal_hidden_access() -> void:
        	sequences.reveal_hidden_access()
        
        '''+lines(169,206).replace('if state.chapter_completed:', 'if state.chapter_completed or interactions.active:').replace('_play_ending()', 'sequences.play_ending()')
        (world/'chapter_one.gd').write_text(ch)
        PY
        python3 "$work/stage4.py"; bash "$work/check.sh" stage4
    [chapter1] PASS
    [house] PASS
    [reveal] PASS
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    SCRIPT ERROR: Attempt to call function 'null::null (Callable)' on a null instance.
              at: _input (res://scripts/player/interaction_controller.gd:54)
              GDScript backtrace (most recent call first):
                  [0] _input (res://scripts/player/interaction_controller.gd:54)
                  [1] _use_door (res://tests/arrival_check.gd:50)
                  [2] _run (res://tests/arrival_check.gd:90)
                  [3] _walk (res://tests/arrival_check.gd:39)
                  [4] _frames (res://tests/arrival_check.gd:29)
    SCRIPT ERROR: Attempt to call function 'null::null (Callable)' on a null instance.
              at: _input (res://scripts/player/interaction_controller.gd:54)
              GDScript backtrace (most recent call first):
                  [0] _input (res://scripts/player/interaction_controller.gd:54)
                  [1] _use_door (res://tests/arrival_check.gd:52)
                  [2] _run (res://tests/arrival_check.gd:90)
                  [3] _walk (res://tests/arrival_check.gd:39)
                  [4] _frames (res://tests/arrival_check.gd:29)
    SCRIPT ERROR: Attempt to call function 'null::null (Callable)' on a null instance.
              at: _input (res://scripts/player/interaction_controller.gd:54)
              GDScript backtrace (most recent call first):
                  [0] _input (res://scripts/player/interaction_controller.gd:54)
                  [1] _use_door (res://tests/arrival_check.gd:50)
                  [2] _run (res://tests/arrival_check.gd:94)
                  [3] _walk (res://tests/arrival_check.gd:39)
                  [4] _frames (res://tests/arrival_check.gd:29)
    SCRIPT ERROR: Attempt to call function 'null::null (Callable)' on a null instance.
              at: _input (res://scripts/player/interaction_controller.gd:54)
              GDScript backtrace (most recent call first):
                  [0] _input (res://scripts/player/interaction_controller.gd:54)
                  [1] _use_door (res://tests/arrival_check.gd:52)
                  [2] _run (res://tests/arrival_check.gd:94)
                  [3] _walk (res://tests/arrival_check.gd:39)
                  [4] _frames (res://tests/arrival_check.gd:29)
    SCRIPT ERROR: Attempt to call function 'null::null (Callable)' on a null instance.
    ✗ (1) • 8.50s

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        cat tools/test.sh; cat tests/phase1_check.gd | head -132; grep -i -nE 'error|warning' "$work"/before-*.log; git diff --stat
    #!/usr/bin/env bash
    # Run from any directory. Pass short suite names to select a subset.
    set -euo pipefail
    
    suites=(arrival storm house chapter_one ux_regressions reveal graphics phase1 route benchmark foundation intro_voice)
    if [[ ${1:-} == -h || ${1:-} == --help ]]; then
        echo "Usage: tools/test.sh [suite ...]"
        echo "Suites: ${suites[*]}"
        echo "Set GODOT for a custom editor and TEST_LOG_DIR for persistent logs."
        exit 0
    fi
    if (( $# == 0 )); then
        set -- "${suites[@]}"
    fi
    for suite in "$@"; do
        if [[ -z $suite || $suite == *[!a-z0-9_]* || " ${suites[*]} " != *" $suite "* ]]; then
            echo "Unknown test suite '$suite'. Choose from: ${suites[*]}" >&2
            exit 2
        fi
    done
    
    root=$(cd "$(dirname "$0")/.." && pwd)
    godot=${GODOT:-godot}
    for executable in "$godot" timeout; do
        if ! command -v "$executable" >/dev/null; then
            echo "Cannot find $executable on PATH." >&2
            exit 2
        fi
    done
    logs=${TEST_LOG_DIR:-$(mktemp -d "${TMPDIR:-/tmp}/tlf-logs.XXXXXXXX")}
    mkdir -p "$logs"
    echo "Test logs: $logs"
    scratch=$(mktemp -d "${TMPDIR:-/tmp}/tlf-tests.XXXXXXXX")
    trap 'rm -rf -- "$scratch"' EXIT
    export XDG_DATA_HOME="$scratch/data" XDG_CONFIG_HOME="$scratch/config" XDG_CACHE_HOME="$scratch/cache"
    export TMPDIR="$scratch"
    export HOME="$scratch/home"
    mkdir -p "$HOME"
    
    run_check() {
        local name=$1 seconds=$2 status=0
        shift 2
        local log="$logs/$name.log"
        echo "Running $name"
        timeout --kill-after=5 "$seconds" "$godot" --headless --path "$root" "$@" >"$log" 2>&1 || status=$?
        # Some Godot script errors do not set the process exit code.
        local failure='ERROR:'
        if [[ $name == import ]]; then
            # The editor also logs socket errors in sandboxes that block its
            # language server. Check project diagnostics during import.
            failure='SCRIPT ERROR:|ERROR:.*(res://|[Ss]cript|[Ff]ailed to|[Ii]mport|[Pp]arse)'
        fi
        if (( status != 0 )) || grep -Eq "$failure" "$log"; then
            tail -100 "$log" >&2
            echo "Failed $name (Godot status $status). See $log" >&2
            return 1
        fi
        echo "Passed $name"
    }
    
    run_check import 300 --import
    for suite in "$@"; do
        timing=(--fixed-fps 60)
        # Video and voice clocks in the intro must advance in real time.
        if [[ $suite == intro_voice ]]; then timing=(); fi
        run_check "$suite" 60 "${timing[@]}" -s "res://tests/${suite}_check.gd"
    done
    extends SceneTree
    ## Menu, persistence and controls carried forward from the original prototype.
    ## Intro and arrival now precede Main. The radio is in the study and its first
    ## warning follows the fuse repair. Graphics and chapter tests cover those
    ## preset and story transitions separately.
    
    const AudioTeardown = preload("res://scripts/audio_teardown.gd")
    const MENU := "res://scenes/menu/main_menu.tscn"
    const ARRIVAL := "res://scenes/main/arrival.tscn"
    const ACTIONS := [
        "move_forward", "move_backward", "move_left", "move_right",
        "run", "interact", "flashlight", "ui_cancel", "fullscreen", "toggle_fps",
    ]
    
    var settings: Node
    var failures: Array[String] = []
    
    func _initialize() -> void:
        settings = root.get_node("Settings")
        # Captures call reset before _ready too. Never create a legacy fixture in
        # the real profile even if isolation regresses.
        if settings.config_path.is_empty() or settings.config_path == "user://settings.cfg" \
                or FileAccess.file_exists(settings.config_path):
            push_error("Tests require a fresh settings path before autoload startup")
            quit(1)
            return
        var old := ConfigFile.new()
        old.set_value("video", "version", 1)
        old.set_value("video", "brightness", 1.25)
        old.set_value("video", "window_size", Vector2i(1600, 900))
        old.set_value("video", "internal_size", Vector2i(426, 240))
        _check(old.save(settings.config_path) == OK, "Could not create migration fixture")
        _run.call_deferred()
    
    func _run() -> void:
        _check_migration()
        _check_menu()
        await process_frame
        var scene := (load(ARRIVAL) as PackedScene).instantiate()
        root.add_child(scene)
        await physics_frame
        await physics_frame
        await _check_controls(scene)
        if not await AudioTeardown.drain(self, scene):
            failures.append("Audio mixer did not advance")
        for detail in failures:
            push_error(detail)
        if failures.is_empty():
            print("[phase1] PASS")
        quit(int(not failures.is_empty()))
    
    func _check_migration() -> void:
        _check(settings.brightness == 1.25 and settings.window_size == Vector2i(1600, 900),
                "Migration lost display preferences")
        _check(settings.render_scale == 1.0 and settings.quality == "medium",
                "Migration did not select native 3D and Medium")
        var saved := ConfigFile.new()
        _check(saved.load(settings.config_path) == OK and saved.get_value("video", "version") == 2
                and not saved.has_section_key("video", "internal_size"), "Migration was not persisted")
        settings.set_render_scale(0.33)
        settings.set_quality("ultra")
        settings.set_brightness(8.0)
        _check(settings.render_scale == 1.0 and settings.quality == "medium"
                and settings.brightness == 1.5, "Invalid video settings not sanitized")
        settings.reset_to_defaults()
    
    func _check_menu() -> void:
        _check(ProjectSettings.get_setting("application/run/main_scene") == MENU, "Wrong boot scene")
        var menu := (load(MENU) as PackedScene).instantiate()
        root.add_child(menu)
        _check(menu.menu_panel.visible and not menu.config_panel.visible
                and menu.play_button.has_focus(), "Initial menu visibility and focus")
        menu.settings_button.pressed.emit()
        _check(menu.config_panel.visible and menu.quality_option.has_focus(),
                "Opening configuration did not transfer focus")
        menu.brightness_slider.value = 1.3
        menu.quality_option.item_selected.emit(2)
        menu.render_scale_option.item_selected.emit(1)
        menu.window_size_option.item_selected.emit(0)
        menu.fullscreen_toggle.button_pressed = true
        # Discard the in-memory values without invoking setters to test a real reload.
        settings.brightness = 1.0
        settings.quality = "low"
        settings.render_scale = 1.0
        settings.window_size = Vector2i(1280, 720)
        settings.fullscreen = false
        settings.reload()
        _check(is_equal_approx(settings.brightness, 1.3) and menu.brightness_value.text == "1.30"
                and settings.quality == "high" and settings.render_scale == 0.75
                and settings.window_size == Vector2i(960, 540) and settings.fullscreen,
                "Configuration controls did not persist display preferences")
        _check(root.scaling_3d_scale == 0.75 and root.content_scale_size == Vector2i(1280, 720),
                "3D scale changed the UI reference size")
        menu.back_button.pressed.emit()
        _check(menu.menu_panel.visible and menu.settings_button.has_focus(), "Returning to settings button")
        settings.reset_to_defaults()
        menu.queue_free()
    
    func _check_controls(scene: Node) -> void:
        for action in ACTIONS:
            _check(InputMap.has_action(action) and not InputMap.action_get_events(action).is_empty(),
                    "Missing binding for " + action)
        var player := scene.get_node("Player") as CharacterBody3D
        var walk := await _distance(player, false)
        var sprint := await _distance(player, true)
        _check(walk > 1.0 and sprint > walk * 1.3, "Unexpected walk/sprint distances")
        var flash := player.get_node("CameraPivot/Camera3D/Flashlight")
        _tap(KEY_F)
        _check(not flash.visible, "F did not turn off flashlight")
        _tap(KEY_F)
        _check(flash.visible, "F did not restore flashlight")
        _tap(KEY_ESCAPE)
        var pause := scene.get_node("PauseMenu")
        _check(paused and pause.continue_button.has_focus(), "Esc did not pause")
        _tap(KEY_F11)
        _tap(KEY_F3)
        _check(settings.fullscreen and settings.show_fps and player.hud.fps_label.visible,
                "Display hotkeys stopped while paused")
        _tap(KEY_F11)
        _tap(KEY_F3)
        pause.continue_button.pressed.emit()
        _check(not paused and not settings.fullscreen and not settings.show_fps,
                "Resume or display hotkey restoration failed")
    
        var radio := scene.get_node("ChapterOne/HiddenShortwaveRadio") as Radio
        player.position = Vector3(.65, 0, -9.25)
        player.velocity = Vector3.ZERO
        var ray := player.interaction_ray as RayCast3D
        ray.look_at(radio.get_node("CollisionShape3D").global_position)
        await physics_frame
        await physics_frame
        _check(ray.get_collider() == radio and player.hud.prompt_label.text == "[E] " + radio.interaction_text,
     README.md                            |    7 +
     docs/CHAPTER1_PROGRESS.md            |    2 +
     scenes/interactables/photo_view.tscn |    3 +
     scripts/graphics/graphics.gd         |   11 +
     scripts/settings.gd                  |   26 +-
     scripts/world/chapter_one.gd         | 1028 ++++-----------------------------
     scripts/world/storm.gd               |   13 +-
     tests/phase1_check.gd                | 1048 ++++++----------------------------
     tests/ux_regressions_check.gd        |   12 +-
     tools/benchmark_perf.gd              |  359 ++++++------
     10 files changed, 514 insertions(+), 1995 deletions(-)
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        head "$work/stage4b-arrival.log"; head -11 "$work/smoke.json"; date -u; git diff --check
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [arrival] PASS
    {
        "adapter": "AMD Radeon Graphics (RADV RENOIR)",
        "commit": "8a0d033cdf8f40fd25b6e06f39840dc3dc05c7f9",
        "effective_profiles": {
            "medium": {
                "anisotropic_filtering_level": 2,
                "directional_shadow_size": 2048,
                "glow": false,
                "grain_strength": 0.009,
                "label": "Media",
                "msaa_3d": 0,
    Sat Dec 19 03:00:57 UTC 2026
    ✓ • 619ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        sed -i '/player = actor/a\
        \nfunc _ready() -> void:' scripts/player/interaction_controller.gd
        head -23 scripts/player/interaction_controller.gd
        bash "$work/check.sh" stage4b && XDG_DATA_HOME="$work/data" godot --headless --path . --fixed-fps 60 -s res://tests/route_check.gd
    extends Node
    ## Exclusive close-ups. The player, camera, flashlight and footsteps use the
    ## modal_interaction group as the shared movement and interaction lock.
    signal closed
    
    var player: PlayerController
    var active := false
    var _handler: Callable
    var _camera: Camera3D
    var _focus: Control
    var _cursor: Input.MouseMode
    var _crosshair_visible: bool
    var _prompt_visible: bool
    
    func _init(actor: PlayerController) -> void:
        player = actor
    
    func _ready() -> void:
        set_process_input(false)
    
    func open(handler: Callable) -> bool:
        if active:
            return false
    [chapter1] PASS
    [house] PASS
    [reveal] PASS
    [arrival] PASS
    [ux-regressions] RESULT: PASS
    [graphics] RESULT: PASS (all checks green)
    [storm] PASS
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [route] muted=false frames=2309 recoveries=0
    [route] muted=true frames=2309 recoveries=0
    [route] PASS
    ✓ • 12.86s

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        ls /tmp/tlf-f1-validation.vX7BGlGy; which compare || true; python3 -c 'from PIL import Image; import numpy'
    checksums
    interrupt.log
    logs
    out
    profile
    project.godot
    startup.log
    tests
    tools
    /usr/bin/compare
    Traceback (most recent call last):
      File "<string>", line 1, in <module>
        from PIL import Image; import numpy
                               ^^^^^^^^^^^^
    ModuleNotFoundError: No module named 'numpy'
    ✗ (1) • 54ms

## Activity

    • Completed `/root/f1`

## Assistant

The new interaction controller initially received door input before a close-up was active. The arrival test caught it, and the fix passed all seven regression suites. The scripted route also reached the ending with sound on and muted, matching the original run’s 2,309 physics frames and zero recoveries.

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        tail -4 "$work/after-main.log"; cat scripts/world/chapter_sequences.gd | head -59; cat tests/phase1_check.gd | tail -52; git show HEAD:tests/phase1_check.gd | grep -E '^func '; cat scripts/world/chapter_hints.gd | tail -80; cat /tmp/tlf-f1-validation.vX7BGlGy/checksums; ls -al tools/test.sh
    [capture] low/chapter_service -> /tmp/tlf-foundation.HyAwsuDr/after-main/low_chapter_service_on.png  mean=0.226 p05=0.174 p95=0.312  (1280x720)
    [capture] medium/lamp_desk -> /tmp/tlf-foundation.HyAwsuDr/after-main/medium_lamp_desk_off.png  mean=0.177 p05=0.058 p95=0.305  (1280x720)
    [capture] medium/lamp_desk -> /tmp/tlf-foundation.HyAwsuDr/after-main/medium_lamp_desk_on.png  mean=0.197 p05=0.060 p95=0.336  (1280x720)
    [capture] medium/window -> /tmp/tlf-foundation.HyAwsuDr/after-main/medium_window_off.png  mean=0.175 p05=0.056 p95=0.309  (1280x720)
    extends Node
    ## World animations run on the chapter clock and pause with the scene.
    const HouseBuilder = preload("res://scripts/world/house_builder.gd")
    const Interactions = preload("res://scripts/player/interaction_controller.gd")
    
    var house: HouseBuilder.Handles
    var interactions: Interactions
    var reveal: Camera3D
    var reveal_tween: Tween
    
    func _init(handles: HouseBuilder.Handles, controller: Interactions) -> void:
        house = handles
        interactions = controller
    
    func reveal_hidden_access() -> void:
        if is_instance_valid(house.hidden_button_body):
            house.hidden_button_body.collision_layer=0
            house.hidden_button_body.collision_mask=0
            house.hidden_button_body.queue_free()
            house.hidden_button_body=null
            house.hidden_button_collision=null
        if not is_instance_valid(house.hidden_panel_body):
            house.hidden_panel_body=null
            return
        # Keep a stationary barrier until the sliding leaf clears the opening.
        var gate := StaticBody3D.new()
        gate.position = house.hidden_panel_body.position
        add_child(gate)
        house.hidden_panel_body.get_node("CollisionShape3D").reparent(gate)
        var panel_to_move := house.hidden_panel_body
        house.hidden_panel_body=null
        var open_position := panel_to_move.position + Vector3(0, 0, -1.45)
        var tween := create_tween()
        tween.tween_property(panel_to_move, "position", open_position, 0.85) \
            .set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN_OUT)
        tween.tween_callback(panel_to_move.queue_free)
        tween.tween_callback(gate.queue_free)
    
    func reveal_hidden_button() -> void:
        if is_instance_valid(house.family_photographs_collision):
            house.family_photographs_collision.disabled=true
        if is_instance_valid(house.family_photographs_body):
            var shifted_position := house.family_photographs_body.position + Vector3(0, 0, 0.55)
            var tween := create_tween()
            tween.tween_property(house.family_photographs_body, "position:z", -.018, .12).as_relative()
            tween.tween_property(house.family_photographs_body, "position", shifted_position + Vector3(0,0,.025), 0.45) \
                .set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
            tween.tween_property(house.family_photographs_body, "position", shifted_position, .14)
        if is_instance_valid(house.hidden_button_body):
            house.hidden_button_body.visible=true
        if is_instance_valid(house.hidden_button_collision):
            house.hidden_button_collision.disabled=false
    
    func play_ending() -> void:
        var player := interactions.player
        player.process_mode = Node.PROCESS_MODE_DISABLED
        player.get_node("UI").hide()
        var layer := CanvasLayer.new()
        layer.name = "ChapterEnding"
        _tap(KEY_F11)
        _tap(KEY_F3)
        pause.continue_button.pressed.emit()
        _check(not paused and not settings.fullscreen and not settings.show_fps,
                "Resume or display hotkey restoration failed")
    
        var radio := scene.get_node("ChapterOne/HiddenShortwaveRadio") as Radio
        player.position = Vector3(.65, 0, -9.25)
        player.velocity = Vector3.ZERO
        var ray := player.interaction_ray as RayCast3D
        ray.look_at(radio.get_node("CollisionShape3D").global_position)
        await physics_frame
        await physics_frame
        _check(ray.get_collider() == radio and player.hud.prompt_label.text == "[E] " + radio.interaction_text,
                "Missing in-range prompt for the study radio")
        _key(KEY_E, true)
        _key(KEY_E, true, true)
        for frame in 65:
            await physics_frame
        _key(KEY_E, false)
        _check(radio.activation_count == 1 and player.hud.active_message_text.contains("apagado"),
                "Held interaction must examine the unpowered radio only once")
    
    func _distance(player: CharacterBody3D, sprint: bool) -> float:
        var start := player.position
        if sprint:
            Input.action_press("run")
        Input.action_press("move_forward")
        for frame in 60:
            await physics_frame
        Input.action_release("move_forward")
        Input.action_release("run")
        var distance := start.distance_to(player.position)
        for frame in 30:
            await physics_frame
        return distance
    
    func _key(code: Key, down: bool, echo := false) -> void:
        var event := InputEventKey.new()
        event.keycode = code
        event.physical_keycode = code
        event.pressed = down
        event.echo = echo
        root.push_input(event)
    
    func _tap(code: Key) -> void:
        _key(code, true)
        _key(code, false)
    
    func _check(ok: bool, detail: String) -> void:
        if not ok:
            failures.append(detail)
    func _initialize() -> void:
    func _process(_delta: float) -> bool:
    func _start_menu_check() -> void:
    func _verify_menu() -> void:
    func _verify_settings() -> void:
    func _post_fx_material() -> ShaderMaterial:
    func _world_environment() -> WorldEnvironment:
    func _start_player_scene_check() -> void:
    func _verify_player_scene() -> void:
    func _start_radio_scene_check() -> void:
    func _verify_radio_scene() -> void:
    func _run_setup() -> void:
    func _setup_radio_interaction() -> void:
    func _hud() -> PlayerHud:
    func _assert_prompt_in_range() -> void:
    func _assert_radio_message() -> void:
    func _assert_pause_open() -> void:
    func _assert_pause_closed() -> void:
    func _hold(action: StringName, pressed: bool) -> void:
    func _press_key(code: Key) -> void:
    func _release_key(code: Key) -> void:
    func _tap_key(code: Key) -> void:
    func _find_by_type(node: Node, type_name: String) -> Variant:
    func _finish() -> void:
        "parents": [preload("res://assets/audio/thoughts/parents.wav"), "Esta es la letra de papá. Y estas notas al margen son de mamá... los dos estaban siguiendo la misma señal."],
        "number": [preload("res://assets/audio/thoughts/number.wav"), "¿Por qué anotaron los dos exactamente la misma frecuencia?"],
        "photo": [preload("res://assets/audio/thoughts/photo.wav"), "¿Cómo puede saber que esa foto sigue colgada en el pasillo?"],
        "seen": [preload("res://assets/audio/thoughts/seen.wav"), "Esa foto... la acabo de ver colgada en el pasillo."],
        "frame": [preload("res://assets/audio/thoughts/frame.wav"), "¿Qué podría haber escondido detrás de un marco en el pasillo?"],
        "switch": [preload("res://assets/audio/thoughts/switch.wav"), "Había un botón escondido detrás del marco..."],
        "stairs": [preload("res://assets/audio/thoughts/stairs.wav"), "Nunca supe que hubiera algo detrás de esa pared..."],
        "descend": [preload("res://assets/audio/thoughts/descend.wav"), "Si escondieron esta bajada así, lo que buscaban tiene que estar abajo."],
        "power_hint": [preload("res://assets/audio/thoughts/power_hint.wav"), "Esto debería servir. Solo falta encontrar la caja de fusibles."],
        "frequency_hint": [preload("res://assets/audio/thoughts/frequency_hint.wav"), "Habría que probar en el dial ese ochenta y ocho coma siete que marcaron."],
        "button_hint": [preload("res://assets/audio/thoughts/button_hint.wav"), "Ese botón no está puesto por nada... tendría que probar qué acciona."],
    }
    const HINTS := {
        "fuse": ["spare", "spare_room"],
        "power": ["power_hint", "kitchen"],
        "study": ["sound", "study"],
        "notes": ["notes", "notebook"],
        "tune": ["number", "frequency_hint"],
        "photo": ["photo", "frame"],
        "button": ["switch", "button_hint"],
        "stairs": ["stairs", "descend"],
    }
    var hint_objective := ""
    var hint_elapsed := 0.0
    var hint_level := 0
    
    var player_body: PlayerController
    var hud: PlayerHud
    var state: ChapterState
    var hidden_radio: Radio
    
    func _init(player: PlayerController, run: ChapterState, radio: Radio) -> void:
        player_body = player
        hud = player.get_node("UI")
        state = run
        hidden_radio = radio
    
    func arrival_guidance() -> void:
        await get_tree().create_timer(.8, false).timeout
        if not state.entered_house and not Intro.recap_pending:
            player_body.narrate_thought(preload("res://assets/audio/thoughts/return_home.wav"),
                    "Nunca pensé que fuera a volver a esta casa.")
    
    func show_initial_guidance() -> void:
        if Intro.recap_pending:
            Intro.recap_pending = false
            _think("recap")
            var recap_stream := THOUGHTS.recap[0] as AudioStream
            var wait_time := maxf(2.5, recap_stream.get_length() + 0.7) if recap_stream else 9.0
            await get_tree().create_timer(wait_time, false).timeout
        else:
            await get_tree().create_timer(0.8, false).timeout
        if Layout.inside(player_body.position) and not state.fuse_found and hud.active_message_text.is_empty():
            hud.show_message("WASD: moverte · mouse: mirar · F: linterna · E: interactuar.", 4.0)
    
    func _think(key: String) -> void:
        var thought: Array = THOUGHTS[key]
        player_body.narrate_thought(thought[0], thought[1])
    
    func read_research() -> void:
        _think("parents")
        hud.show_message(THOUGHTS.parents[1] + "\n«03:17 — 88,7 MHz» · «Otra vez a las 03:17 — 88,7 MHz»",
                maxf(9.0, player_body.thought_voice.stream.get_length() + 0.5))
    
    func advance(delta: float) -> void:
        var objective := state.objective()
        if objective != hint_objective:
            hint_objective = objective
            hint_elapsed = 0.0
            hint_level = 0
        if objective.is_empty() or hint_level >= 2 or get_tree().has_group("modal_interaction"):
            return
        if not hud.active_message_text.is_empty() or hidden_radio.voice_player.playing or player_body.thought_voice.playing:
            return
        hint_elapsed += delta
        if hint_elapsed >= 45.0:
            var key: String = HINTS[objective][hint_level]
            _think("seen" if key == "photo" and state.saw_family_photo else key)
            hint_elapsed = 0.0
            hint_level += 1
    95217e3865f89f61c374911de44bf1f20eea365ad04dbdac359a7b58abe35fea  /tmp/tlf-f1-validation.vX7BGlGy/profile/godot/app_userdata/The Last Frequency - Prototype/settings.cfg
    cf742a04b2676030587644127b93e6ba04174324080e95b80678a29dbc9a3d85  /tmp/tlf-f1-validation.vX7BGlGy/profile/godot/app_userdata/The Last Frequency - Prototype/checkpoint.cfg
    -rwxrwxr-x 1 lucho lucho 2399 Dec 18 23:59 tools/test.sh
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        cat > tests/foundation_check.gd <<'GD'
        extends SceneTree
        ## Check per-run discoveries, close-up ownership and restart in one process.
        const AudioTeardown = preload("res://scripts/audio_teardown.gd")
        const ChapterState = preload("res://scripts/world/chapter_state.gd")
        const Call = preload("res://resources/transmissions/chapter_one_call.tres")
        var failures: Array[String] = []
        
        func _initialize() -> void:
        	_run.call_deferred()
        
        func _check(ok: bool, detail: String) -> void:
        	if not ok:
        		failures.append(detail)
        
        func _press(code: Key) -> void:
        	var key := InputEventKey.new()
        	key.keycode = code
        	key.physical_keycode = code
        	key.pressed = true
        	root.push_input(key)
        	key.pressed = false
        	root.push_input(key)
        
        func _check_state() -> void:
        	var state := ChapterState.new()
        	_check(state.objective() == "fuse" and not state.restore_power(), "Initial objective")
        	_check(not state.read_notebook() and not state.receive_call(Call), "Early study visit")
        	_check(not state.move_frame() and not state.press_button() and not state.finish(), "Premature access")
        	_check(state.take_fuse() and not state.take_fuse() and state.objective() == "power", "Duplicate fuse")
        	_check(state.restore_power() and state.warning_pending and state.objective().is_empty(), "Warning queued")
        	_check(not state.restore_power() and state.hear_warning() and not state.warning_pending, "Power repeated")
        	_check(not state.hear_warning() and state.objective() == "notes", "Early study not remembered")
        	_check(state.read_notebook() and state.objective() == "tune", "Tuning gate")
        	_check(state.receive_call(Call) and not state.receive_call(Call), "Call repeated")
        	state.inspect_photo(false)
        	_check(not state.move_frame(), "Wrong photo moved")
        	state.inspect_photo(true)
        	_check(state.move_frame() and not state.move_frame() and state.objective() == "button", "Frame repeated")
        	_check(state.press_button() and not state.press_button() and state.objective() == "stairs", "Panel repeated")
        	_check(state.finish() and not state.finish() and state.objective().is_empty(), "Completion repeated")
        
        func _run() -> void:
        	_check_state()
        	change_scene_to_file("res://scenes/main/main.tscn")
        	await scene_changed
        	await physics_frame
        	var chapter := current_scene.get_node("ChapterOne")
        	var player := current_scene.get_node("Player") as PlayerController
        	var crosshair := player.hud.get_node("Crosshair") as Control
        	var camera := player.camera
        	var focus := Button.new()
        	player.hud.add_child(focus)
        	focus.grab_focus()
        	var cursor := Input.mouse_mode
        	chapter.get_node("Spare fuse").interact(player)
        	chapter.get_node("Fuse box").interact(player)
        	# The first warning must wait for an existing inspection to release control.
        	chapter.get_node("Family photographs").interact(player)
        	var position := player.position
        	Input.action_press("move_forward")
        	await create_timer(1.25).timeout
        	Input.action_release("move_forward")
        	_check(player.position.is_equal_approx(position) and not player.interaction_ray.enabled,
        			"Movement during inspection")
        	_check(not crosshair.visible and not player.hud.prompt_label.visible and not focus.has_focus(),
        			"Gameplay UI obscured close-up")
        	_check(chapter.state.warning_pending and chapter.reveal == null, "Warning overlapped photo")
        	_press(KEY_ESCAPE)
        	_check(not paused and chapter.photo_view == null and chapter.reveal.current,
        			"Closing photo did not transfer control to reveal")
        	_press(KEY_SPACE)
        	await physics_frame
        	_check(camera.current and not has_group("modal_interaction") and focus.has_focus(),
        			"Reveal did not restore camera or focus")
        	_check(Input.mouse_mode == cursor and crosshair.visible and player.hud.prompt_label.visible,
        			"Cursor or prompts changed")
        	chapter.get_node("Research notebook").interact(player)
        	chapter.hidden_radio.interact(player)
        	player.stop_thought()
        	chapter.hidden_radio.voice_player.stop()
        	player.hud._on_message_timeout(player.hud.active_message_id)
        	chapter._process(50.0)
        	_check(chapter.radio_open and chapter.hint_level == 0, "Tuner did not suspend hints")
        	_press(KEY_D)
        	_press(KEY_ESCAPE)
        	_check(not chapter.radio_open and not paused and focus.has_focus(), "Esc also opened pause")
        	chapter.hidden_radio.interact(player)
        	_check(is_equal_approx(chapter.tuned_frequency, 87.6), "Dial was reset on re-open")
        	var previous: ChapterState = chapter.state
        	# Unload with a modal still active, then start a second playthrough.
        	change_scene_to_file("res://scenes/main/arrival.tscn")
        	await scene_changed
        	await physics_frame
        	chapter = current_scene.get_node("ChapterOne")
        	_check(chapter.state != previous and previous.research_note_read, "Reused previous run")
        	_check(not chapter.entered_house and not chapter.state.warning_pending and not chapter.flags.power_restored,
        			"New game inherited progress")
        	_check(not has_group("modal_interaction") and not chapter.radio_open and chapter.photo_view == null
        			and is_equal_approx(chapter.tuned_frequency, 87.5), "New game inherited close-up")
        	_check(chapter.has_node("Spare fuse") and chapter.house.switch_handle.is_inside_tree()
        			and not chapter.house.installed_fuse.visible and not chapter.house.hidden_button_body.visible,
        			"Missing or incorrectly batched moving parts")
        	if not await AudioTeardown.drain(self, current_scene):
        		failures.append("Audio did not drain")
        	for failure in failures:
        		push_error(failure)
        	if failures.is_empty():
        		print("[foundation] PASS")
        	quit(int(not failures.is_empty()))
        GD
        XDG_DATA_HOME="$work/check-data" timeout 15 godot --headless --path . --fixed-fps 60 -s res://tests/foundation_check.gd; ls "$work" | grep after; git status --short
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    SCRIPT ERROR: Compile Error: Identifier not found: Settings
              at: GDScript::reload (res://scripts/player/hud.gd:26)
    SCRIPT ERROR: Compile Error: Failed to compile depended scripts.
              at: GDScript::reload (res://scripts/player/player_controller.gd:0)
    SCRIPT ERROR: Compile Error: Failed to compile depended scripts.
              at: GDScript::reload (res://tests/foundation_check.gd:0)
    ERROR: Failed to load script "res://tests/foundation_check.gd" with error "Compilation failed".
       at: load (modules/gdscript/gdscript_resource_format.cpp:50)
    SCRIPT ERROR: Trying to assign value of type 'CanvasLayer' to a variable of type 'hud.gd'.
              at: @implicit_ready (res://scripts/world/chapter_one.gd:29)
              GDScript backtrace (most recent call first):
                  [0] @implicit_ready (res://scripts/world/chapter_one.gd:29)
    SCRIPT ERROR: Trying to assign value of type 'CanvasLayer' to a variable of type 'hud.gd'.
              at: _init (res://scripts/world/chapter_hints.gd:48)
              GDScript backtrace (most recent call first):
                  [0] _init (res://scripts/world/chapter_hints.gd:48)
                  [1] _ready (res://scripts/world/chapter_one.gd:69)
    SCRIPT ERROR: Trying to assign value of type 'CanvasLayer' to a variable of type 'hud.gd'.
              at: PlayerController.@implicit_ready (res://scripts/player/player_controller.gd:27)
              GDScript backtrace (most recent call first):
                  [0] @implicit_ready (res://scripts/player/player_controller.gd:27)
    SCRIPT ERROR: Cannot call method 'get_node' on a null value.
              at: _run (res://tests/foundation_check.gd:49)
              GDScript backtrace (most recent call first):
                  [0] _run (res://tests/foundation_check.gd:49)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid access to property or key 'fuse_found' on a base object of type 'Nil'.
              at: show_initial_guidance (res://scripts/world/chapter_hints.gd:67)
              GDScript backtrace (most recent call first):
                  [0] show_initial_guidance (res://scripts/world/chapter_hints.gd:67)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'pla
    ... command output truncated for persistence ...
    e (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    SCRIPT ERROR: Invalid call. Nonexistent function 'objective' in base 'Nil'.
              at: advance (res://scripts/world/chapter_hints.gd:80)
              GDScript backtrace (most recent call first):
                  [0] advance (res://scripts/world/chapter_hints.gd:80)
                  [1] _process (res://scripts/world/chapter_one.gd:87)
    SCRIPT ERROR: Invalid access to property or key 'playing' on a base object of type 'Nil'.
              at: _process (res://scripts/world/storm.gd:74)
              GDScript backtrace (most recent call first):
                  [0] _process (res://scripts/world/storm.gd:74)
    after-main
    after-main.log
    data-after
     M README.md
     M docs/CHAPTER1_PROGRESS.md
     M scenes/interactables/photo_view.tscn
     M scripts/graphics/graphics.gd
     M scripts/settings.gd
     M scripts/world/chapter_one.gd
     M scripts/world/storm.gd
     M tests/phase1_check.gd
     M tests/ux_regressions_check.gd
     M tools/benchmark_perf.gd
    ?? .github/workflows/game-checks.yml
    ?? docs/EPISODE_1_ROADMAP.md
    ?? scripts/interactables/photo_view.gd
    ?? scripts/interactables/photo_view.gd.uid
    ?? scripts/interactables/radio_tuner.gd
    ?? scripts/interactables/radio_tuner.gd.uid
    ?? scripts/player/interaction_controller.gd
    ?? scripts/player/interaction_controller.gd.uid
    ?? scripts/world/chapter_hints.gd
    ?? scripts/world/chapter_hints.gd.uid
    ?? scripts/world/chapter_sequences.gd
    ?? scripts/world/chapter_sequences.gd.uid
    ?? scripts/world/chapter_state.gd
    ?? scripts/world/chapter_state.gd.uid
    ?? scripts/world/fuse_board.gd
    ?? scripts/world/fuse_board.gd.uid
    ?? scripts/world/house_builder.gd
    ?? scripts/world/house_builder.gd.uid
    ?? tests/benchmark_check.gd
    ?? tests/benchmark_check.gd.uid
    ?? tests/foundation_check.gd
    ?? tests/route_check.gd
    ?? tests/route_check.gd.uid
    ?? tools/benchmark_options.gd
    ?? tools/benchmark_options.gd.uid
    ?? tools/test.sh
    ✓ • 14.94s

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        sed -i 's/as PlayerController/as CharacterBody3D/; s/var camera := player.camera/var camera := player.camera as Camera3D/' tests/foundation_check.gd
        XDG_DATA_HOME="$work/check-data" timeout 4 godot --headless --path . --fixed-fps 60 -s res://tests/foundation_check.gd >"$work/foundation.log" 2>&1; head -24 "$work/foundation.log"; ls "$work" | grep after
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [foundation] PASS
    after-main
    after-main.log
    data-after
    ✓ • 709ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        tail -6 "$work/after-main.log"; date -u; ls -lad "$work"/after*; cat /tmp/tlf-f1-validation.vX7BGlGy/logs/import.log | grep -E '(ERROR:|WARNING:)' | head; git diff --check; sha256sum "$(which godot)"
    [capture] high/lamp -> /tmp/tlf-foundation.HyAwsuDr/after-main/high_lamp_off.png  mean=0.242 p05=0.080 p95=0.329  (1280x720)
    [capture] high/lamp -> /tmp/tlf-foundation.HyAwsuDr/after-main/high_lamp_on.png  mean=0.261 p05=0.083 p95=0.423  (1280x720)
    [capture] high/flashlight -> /tmp/tlf-foundation.HyAwsuDr/after-main/high_flashlight_off.png  mean=0.171 p05=0.051 p95=0.308  (1280x720)
    [capture] high/flashlight -> /tmp/tlf-foundation.HyAwsuDr/after-main/high_flashlight_on.png  mean=0.188 p05=0.051 p95=0.328  (1280x720)
    [capture] high/chapter_hall -> /tmp/tlf-foundation.HyAwsuDr/after-main/high_chapter_hall_off.png  mean=0.181 p05=0.062 p95=0.281  (1280x720)
    [capture] high/chapter_hall -> /tmp/tlf-foundation.HyAwsuDr/after-main/high_chapter_hall_on.png  mean=0.197 p05=0.066 p95=0.309  (1280x720)
    Sat Dec 19 03:03:24 UTC 2026
    drwxrwxr-x 2 lucho lucho 1120 Dec 19 00:03 /tmp/tlf-foundation.HyAwsuDr/after-main
    -rw-rw-r-- 1 lucho lucho 7545 Dec 19 00:03 /tmp/tlf-foundation.HyAwsuDr/after-main.log
    ERROR: Condition "_sock == -1" is true. Returning: FAILED
    ERROR: Condition "p_image.is_null()" is true.
    ERROR: Condition "err != OK" is true. Returning: ERR_CANT_CREATE
    ERROR: Condition "p_image.is_null()" is true.
    ERROR: Condition "_sock == -1" is true. Returning: FAILED
    ERROR: Condition "err != OK" is true. Returning: ERR_CANT_CREATE
    282e94c68452b889e85f8ce42bc08ddc3bab8fce0633c567ddd4856c02e1942a  /home/lucho/.local/bin/godot
    ✓ • 55ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        git show HEAD:tests/phase1_check.gd | grep -E 'failures.append' | head -120; tail -18 "$work/runner-output"; grep -A2 ERROR: "$work/runner/import.log" | head -20; git status --short
            failures.append("main.tscn failed to load (missing resource or parse error)")
                    failures.append("Player (CharacterBody3D) never appeared in main scene")
                        failures.append("Movement too small while holding W: %0.3f m (expected >= %0.1f m)" % [walk_dist, MIN_WALK_DIST])
                        failures.append("Sprint not faster than walk: sprint=%0.3f m walk=%0.3f m (expected ratio >= %0.1f)" % [sprint_dist, walk_dist, SPRINT_RATIO])
                        failures.append("Flashlight did not toggle on F press (visible=%s)" % str(flashlight.visible))
                        failures.append("Radio re-triggered while E held: %s activations (expected %d)" % [
                        failures.append("F11 did not toggle fullscreen while paused")
            failures.append("main_menu.tscn failed to load (missing resource or parse error)")
            failures.append("main_scene is '%s' (expected the menu '%s')" % [boot, MENU_SCENE])
            failures.append("Settings autoload missing while checking the menu")
            failures.append("main_menu.tscn is missing menu or configuration controls")
            failures.append("Main menu panel hidden at boot")
            failures.append("Configuration panel visible at boot")
            failures.append("Play button label wrong (got '%s')" % play.text)
            failures.append("Settings button label wrong (got '%s')" % settings_btn.text)
            failures.append("Back button label wrong (got '%s')" % back.text)
            failures.append("Brightness slider range wrong (%s..%s)" % [str(slider.min_value), str(slider.max_value)])
            failures.append("Window resolution options %d (expected %d)" % [win_opt.item_count, window_sizes.size()])
            failures.append("3D resolution options %d (expected %d)" % [render_opt.item_count, render_scales.size()])
            failures.append("Quality options %d (expected %d)" % [quality_opt.item_count, quality_ids.size()])
            failures.append("Default window resolution not preselected (got index %d)" % win_opt.selected)
            failures.append("Default render scale not native (index %d text '%s')" % [
            failures.append("Default quality not 'Media' (index %d text '%s')" % [
            failures.append("Jugar button is not wired")
            failures.append("Configuración button is not wired")
            failures.append("Volver button is not wired")
            failures.append("Brightness slider is not wired")
            failures.append("Window resolution option is not wired")
            failures.append("Quality option is not wired")
            failures.append("3D resolution option is not wired")
            failures.append("Fullscreen toggle is not wired")
            failures.append("Fullscreen toggle not synced to the default (windowed)")
            failures.append("GAME_SCENE is '%s' (expected '%s')" % [str(menu_constants.get("GAME_SCENE", "")), MAIN_SCENE])
            failures.append("Configuración button did not open the configuration screen")
            failures.append("Brightness slider did not update Settings (got %s)" % str(settings.get("brightness")))
            failures.append("Brightness value label wrong (got '%s')" % value_label.text)
            failures.append("No WorldEnvironment to receive menu brightness")
            failures.append("Menu brightness not applied to world (got %s)" % str(env.environment.adjustment_brightness))
            failures.append("Quality option did not update Settings (got %s)" % str(settings.get("quality")))
            failures.append("Quality option did not reach the viewport (msaa=%d atlas=%d)" % [
            failures.append("Render scale option did not update Settings (got %s)" % str(settings.get("render_scale")))
            failures.append("Render scale option did not scale 3D (got %s)" % str(root.scaling_3d_scale))
            failures.append("3D render scale altered the UI reference size (got %s)" % str(root.content_scale_size))
            failures.append("Window option did not update Settings (got %s)" % str(settings.get("window_size")))
            failures.append("Window option did not resize the OS window (got %s)" % str(DisplayServer.window_get_size()))
            failures.append("Fullscreen toggle did not update Settings (got %s)" % str(settings.get("fullscreen")))
            failures.append("Fullscreen not persisted from the configuration screen")
            failures.append("Volver button did not return to the main menu")
            failures.append("Menu checks did not restore default settings")
            failures.append("Menu checks did not restore the OS window size")
            failures.append("Menu checks did not restore native 3D rendering")
            failures.append("Menu checks did not restore world brightness")
            failures.append("Settings autoload missing (expected Settings=\"*%s\")" % SETTINGS_SCRIPT)
            failures.append("Graphics autoload missing (expected Graphics=\"*res://scripts/graphics/graphics.gd\")")
            failures.append("Default quality/render scale wrong (quality=%s render=%s)" % [
            failures.append("Main scene has no WorldEnvironment to receive brightness")
                failures.append("Graphics did not enable environment adjustment")
                failures.append("Brightness not applied to world environment (got %s)" % str(env.environment.adjustment_brightness))
            failures.append("settings.cfg was not written")
            failures.append("Brightness not persisted (got %s)" % str(cfg.get_value("video", "brightness", -1.0)))
            failures.append("Late WorldEnvironment did not receive brightness (got %s)" % str(late_env.environment.adjustment_brightness))
            failures.append("Late WorldEnvironment did not receive the quality profile")
            failures.append("render_scale not stored (got %s)" % str(settings.get("render_scale")))
            failures.append("Render scale not applied to the viewport (got %s)" % str(root.scaling_3d_scale))
            failures.append("Changing render scale altered the quality preset (got %s)" % str(settings.get("quality")))
            failures.append("Render scale altered the UI reference size (got %s)" % str(root.content_scale_size))
            failures.append("render_scale not persisted (got %s)" % str(cfg.get_value("video", "render_scale", -1.0)))
            failures.append("Low quality viewport profile wrong (msaa=%d atlas=%d)" % [
                failures.append("Low quality left expensive environment effects enabled")
            failures.append("Main scene is missing the reflection probe")
            failures.append("Low quality left the reflection probe visible")
            failures.append("PostFX overlay shader material missing")
            failures.append("Low quality did not disable film grain")
            failures.append("Low quality silently changed the 3D resolution")
            failures.append("quality not persisted (got '%s')" % str(cfg.get_value("video", "quality", "")))
            failures.append("High quality viewport profile wrong (msaa=%d atlas=%d)" % [
                failures.append("High quality did not enable all environment effects")
            failures.append("High quality did not enable the reflection probe")
            failures.append("High quality did not configure film grain")
            failures.append("Quality change silently altered the 3D resolution")
            failures.append("Invalid quality was not sanitized (got %s)" % str(settings.get("quality")))
            failures.append("Invalid render scale was not sanitized (got %s)" % str(settings.get("render_scale")))
            failures.append("Sanitized render scale not applied (got %s)" % str(root.scaling_3d_scale))
            failures.append("window_size not stored (got %s)" % str(settings.get("window_size")))
            failures.append("Window resolution not applied (got %s)" % str(DisplayServer.window_get_size()))
            failures.append("fullscreen flag not stored (got %s)" % str(settings.get("fullscreen")))
            failures.append("fullscreen not persisted to settings.cfg")
            failures.append("Could not write legacy settings fixture")
            failures.append("Migration lost brightness (got %s)" % str(settings.get("brightness")))
            failures.append("Migration lost window size (got %s)" % str(settings.get("window_size")))
            failures.append("Migration did not reset to native/medium (render=%s quality=%s)" % [
            failures.append("Migrated settings.cfg was not written")
                failures.append("Migration did not write config version 2")
                failures.append("Migration left the obsolete internal_size key behind")
            failures.append("reset_to_defaults did not restore brightness")
            failures.append("reset_to_defaults did not restore window size")
            failures.append("reset_to_defaults did not restore native 3D rendering")
            failures.append("reset_to_defaults did not restore medium quality")
            failures.append("reset_to_defaults did not restore windowed mode")
            failures.append("reset_to_defaults did not restore the OS window size")
            failures.append("reset_to_defaults did not restore viewport 3D scaling")
            failures.append("reset_to_defaults did not restore world brightness")
            failures.append("player.tscn failed to load (missing resource or parse error)")
            failures.append("player.tscn root is missing player_controller.gd")
            failures.append("walk_speed != 3.0 (got %s)" % str(ctrl.walk_speed))
            failures.append("sprint_speed != 4.8 (got %s)" % str(ctrl.sprint_speed))
            failures.append("acceleration != 12.0 (got %s)" % str(ctrl.acceleration))
            failures.append("deceleration != 14.0 (got %s)" % str(ctrl.deceleration))
            failures.append("player_height != 1.7 (got %s)" % str(ctrl.player_height))
            failures.append("camera_height != 1.58 (got %s)" % str(ctrl.camera_height))
            failures.append("player.tscn missing CollisionShape3D")
                failures.append("capsule height != 1.7")
            failures.append("player.tscn missing CameraPivot with player_camera.gd")
            failures.append("mouse_sensitivity != 0.002 (got %s)" % str(pivot.mouse_sensitivity))
            failures.append("CameraPivot height != 1.58 (got %s)" % str(pivot.position.y))
            failures.append("camera FOV != 75 (got %s)" % str(pivot.camera.fov))
            failures.append("player.tscn missing InteractionRay under Camera3D")
            failures.append("interaction ray length != 2.5 m")
            failures.append("player.tscn missing Flashlight under Camera3D")
            failures.append("player.tscn missing UI HUD")
    Test logs: /tmp/tlf-foundation.HyAwsuDr/runner
    Running import
    Passed import
    Running arrival
    ERROR: Condition "_sock == -1" is true. Returning: FAILED
       at: _inet_open (drivers/unix/net_socket_unix.cpp:288)
    While attempting to print an error, another error was printed:
    ERROR: Condition "p_image.is_null()" is true.
       at: add_image (scene/gui/rich_text_label.cpp:4565)
    ERROR: Condition "err != OK" is true. Returning: ERR_CANT_CREATE
       at: listen (core/io/tcp_server.cpp:56)
    While attempting to print an error, another error was printed:
    ERROR: Condition "p_image.is_null()" is true.
       at: add_image (scene/gui/rich_text_label.cpp:4565)
    [   0% ] first_scan_filesystem | Started Inicialización del proyecto (5 steps)
    --
    ERROR: Condition "_sock == -1" is true. Returning: FAILED
       at: _inet_open (drivers/unix/net_socket_unix.cpp:288)
    ERROR: Condition "err != OK" is true. Returning: ERR_CANT_CREATE
       at: listen (core/io/tcp_server.cpp:56)
     M README.md
     M docs/CHAPTER1_PROGRESS.md
     M scenes/interactables/photo_view.tscn
     M scripts/graphics/graphics.gd
     M scripts/settings.gd
     M scripts/world/chapter_one.gd
     M scripts/world/storm.gd
     M tests/phase1_check.gd
     M tests/ux_regressions_check.gd
     M tools/benchmark_perf.gd
    ?? .github/workflows/game-checks.yml
    ?? docs/EPISODE_1_ROADMAP.md
    ?? scripts/interactables/photo_view.gd
    ?? scripts/interactables/photo_view.gd.uid
    ?? scripts/interactables/radio_tuner.gd
    ?? scripts/interactables/radio_tuner.gd.uid
    ?? scripts/player/interaction_controller.gd
    ?? scripts/player/interaction_controller.gd.uid
    ?? scripts/world/chapter_hints.gd
    ?? scripts/world/chapter_hints.gd.uid
    ?? scripts/world/chapter_sequences.gd
    ?? scripts/world/chapter_sequences.gd.uid
    ?? scripts/world/chapter_state.gd
    ?? scripts/world/chapter_state.gd.uid
    ?? scripts/world/fuse_board.gd
    ?? scripts/world/fuse_board.gd.uid
    ?? scripts/world/house_builder.gd
    ?? scripts/world/house_builder.gd.uid
    ?? tests/benchmark_check.gd
    ?? tests/benchmark_check.gd.uid
    ?? tests/foundation_check.gd
    ?? tests/foundation_check.gd.uid
    ?? tests/route_check.gd
    ?? tests/route_check.gd.uid
    ?? tools/benchmark_options.gd
    ?? tools/benchmark_options.gd.uid
    ?? tools/test.sh
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        godot --help | grep -iE 'lsp|language|debug|server|dap|import|editor|socket' | head -38; tail -15 "$work/runner-output"; tail -1 "$work"/after-mainlit.log; find "$work" -name '*.png' | wc -l; ls /usr/bin/*yaml*; ls -l /tmp/tlf-f1-validation.vX7BGlGy/out; cat /tmp/tlf-f1-validation.vX7BGlGy/out | tail -10
    Option legend (this build = editor):
      R  Available in editor builds, debug export templates and release export templates.
      D  Available in editor builds and debug export templates only.
      X  Only available in editor builds, and export templates compiled with `disable_path_overrides=false`.
      E  Only available in editor builds.
      -e, --editor                       E  Start the editor instead of running the scene.
      --recovery-mode                    E  Start the editor in recovery mode, which disables features that can typically cause startup crashes, such as tool scripts, editor plugins, GDExtension addons, and others.
      --debug-server <uri>               E  Start the editor debug server (<protocol>://<host/IP>[:port], e.g. tcp://127.0.0.1:6007)
      --dap-port <port>                  E  Use the specified port for the GDScript Debug Adapter Protocol. Recommended port range [1024, 49151].
      --lsp-port <port>                  E  Use the specified port for the GDScript Language Server Protocol. Recommended port range [1024, 49151].
      -l, --language <locale>            R  Use a specific locale (<locale> being a two-letter code).
      --headless                         R  Enable headless mode (--display-driver headless --audio-driver Dummy). Useful for servers and with --script.
    Debug options:
      -d, --debug                        D  Debug (local stdout debugger).
      --skip-breakpoints                 D  If debugger is connected, skips all breakpoints.
      --ignore-error-breaks              D  If debugger is connected, prevents sending error breakpoints.
      --profiling                        D  Enable profiling in the script debugger.
      --gpu-validation                   R  Enable graphics API validation layers for debugging.
      --generate-spirv-debug-info        R  Generate SPIR-V debug information (Vulkan only). This allows source-level shader debugging with RenderDoc.
      --remote-debug <uri>               D  Remote debug (<protocol>://<host/IP>[:<port>], e.g. tcp://127.0.0.1:6007).
      --debug-collisions                 D  Show collision shapes when running the scene.
      --debug-paths                      D  Show path lines when running the scene.
      --debug-navigation                 D  Show navigation polygons when running the scene.
      --debug-avoidance                  D  Show navigation avoidance debug visuals when running the scene.
      --debug-stringnames                D  Print all StringName allocations to stdout when the engine quits.
      --debug-canvas-item-redraw         D  Display a rectangle each time a canvas item requests a redraw (useful to troubleshoot low processor mode).
      --debug-mute-audio                 D  Mute all audio output when running the scene.
      --editor-pseudolocalization        E  Enable pseudolocalization for the editor and the project manager.
      --import                           E  Starts the editor, waits for any resources to be imported, and then quits.
      --export-debug <preset> <path>     E  Export the project in debug mode using the given preset and output path. See --export-release description for other considerations.
      --install-android-build-template   E  Install the Android build template. Used in conjunction with --export-release or --export-debug.
      --build-solutions                  E  Build the scripting solutions (e.g. for C# projects). Implies --editor and requires a valid project to edit.
    Running import
    Passed import
    Running arrival
    Passed arrival
    Running storm
    Passed storm
    Running house
    Passed house
    Running chapter_one
    Passed chapter_one
    Running ux_regressions
    Passed ux_regressions
    Running reveal
    Passed reveal
    Running graphics
    tail: no se puede abrir '/tmp/tlf-foundation.HyAwsuDr/after-mainlit.log' para lectura: No existe el archivo o directorio
    227
    zsh:2: no matches found: /usr/bin/*yaml*
    -rw-rw-r-- 1 lucho lucho 536 Dec 19 00:00 /tmp/tlf-f1-validation.vX7BGlGy/out
    Passed import
    Running reveal
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    SCRIPT ERROR: Assertion failed: Deliberate failed assertion
              at: _broken (res://tests/reveal_check.gd:6)
              GDScript backtrace (most recent call first):
                  [0] _broken (res://tests/reveal_check.gd:6)
                  [1] _initialize (res://tests/reveal_check.gd:3)
    Failed reveal (Godot status 0). See /tmp/tlf-f1-validation.vX7BGlGy/logs/reveal.log
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        tail -4 "$work/after-main.log"; ls -l "$work"/after*.log; date; tail -6 "$work/runner-output"; git diff --numstat; which shellcheck || true; du -sh "$work"
    [capture] high/chapter_study -> /tmp/tlf-foundation.HyAwsuDr/after-main/high_chapter_study_on.png  mean=0.160 p05=0.052 p95=0.311  (1280x720)
    [capture] high/chapter_service -> /tmp/tlf-foundation.HyAwsuDr/after-main/high_chapter_service_off.png  mean=0.189 p05=0.067 p95=0.242  (1280x720)
    [capture] high/chapter_service -> /tmp/tlf-foundation.HyAwsuDr/after-main/high_chapter_service_on.png  mean=0.206 p05=0.074 p95=0.294  (1280x720)
    [capture] done -> /tmp/tlf-foundation.HyAwsuDr/after-main
    -rw-rw-r-- 1 lucho lucho 8474 Dec 19 00:03 /tmp/tlf-foundation.HyAwsuDr/after-main.log
    Sat Dec 19 00:03:42 -03 2026
    Passed phase1
    Running route
    Passed route
    Running benchmark
    Passed benchmark
    Running foundation
    10    0    README.md
    2    0    docs/CHAPTER1_PROGRESS.md
    3    0    scenes/interactables/photo_view.tscn
    11    0    scripts/graphics/graphics.gd
    23    2    scripts/settings.gd
    115    913    scripts/world/chapter_one.gd
    10    3    scripts/world/storm.gd
    161    887    tests/phase1_check.gd
    10    2    tests/ux_regressions_check.gd
    172    187    tools/benchmark_perf.gd
    shellcheck not found
    245M    /tmp/tlf-foundation.HyAwsuDr
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        git diff README.md; tail -6 "$work/runner-output"; tail -4 "$work/after-mainlit.log"; git diff -- scripts/world/storm.gd; cat scripts/world/chapter_prop.gd; ls -l "$work/runner" | tail
    diff --git a/README.md b/README.md
    index dc15ba8..8624ef2 100644
    --- a/README.md
    +++ b/README.md
    @@ -30,6 +30,16 @@ preset names `Windows Desktop`, `Linux` and `Android` when customizing them.
     For Android, configure the Java and Android SDK paths in Godot's editor
     settings. The script installs the Gradle build template if `android/build/`
     is missing. Use `--android --debug` to test before setting up release signing.
    +To build a debug APK, install it on a connected device, and launch it, run
    +`./tools/run_android.sh`. If multiple devices are connected, set
    +`ANDROID_SERIAL` to the target device's serial first.
    +
    +If Godot 4.8 logs `EditorSettings not instantiated yet` for
    +`export/android/shutdown_adb_on_exit` after a successful export, clear
    +**Runnable** in **Project → Export → Android**. This avoids a
    +[Godot shutdown issue](https://github.com/godotengine/godot/issues/126006).
    +The sample presets already leave it off. Enable it again if you need
    +one-click deployment to an Android device from the editor.
    
     ## Episode 1 audio
     Godot plays the included voice clips offline. See the [voice guide](VOICES.md)
    Passed route
    Running benchmark
    Passed benchmark
    Running foundation
    Passed foundation
    Running intro_voice
    [capture] adapter: AMD Radeon Graphics (RADV RENOIR) | renderer: forward_plus
    [capture] low/lamp_desk -> /tmp/tlf-foundation.HyAwsuDr/after-mainlit/low_lamp_desk_off.png  mean=0.434 p05=0.248 p95=0.627  (1280x720)
    [capture] low/lamp_desk -> /tmp/tlf-foundation.HyAwsuDr/after-mainlit/low_lamp_desk_on.png  mean=0.438 p05=0.249 p95=0.636  (1280x720)
    [capture] low/window -> /tmp/tlf-foundation.HyAwsuDr/after-mainlit/low_window_off.png  mean=0.389 p05=0.161 p95=0.538  (1280x720)
    diff --git a/scripts/world/storm.gd b/scripts/world/storm.gd
    index 891970f..78460bc 100644
    --- a/scripts/world/storm.gd
    +++ b/scripts/world/storm.gd
    @@ -30,6 +30,7 @@ const CREAKS := [
         $"../FrontWindow/Raindrops".material_override,
     ]
    
    +var rain_seed := 317
     var elapsed := 0.0
     var quiet_db := 0.0
     var next_flash := randf_range(6.0, 10.0)
    @@ -43,12 +44,12 @@ func _ready() -> void:
         drops.mesh = QuadMesh.new()
         drops.instance_count = Quality.PROFILES[Quality.HIGH].rain_streaks
         var rng := RandomNumberGenerator.new()
    -    rng.seed = 317
    +    rng.seed = rain_seed
         for i in drops.instance_count:
             var seed_point := Vector3(rng.randf_range(-11, 11), rng.randf(), rng.randf_range(-5, 22))
             drops.set_instance_transform(i, Transform3D(Basis.IDENTITY, seed_point))
         rain.multimesh = drops
    -    Settings.changed.connect(_apply_quality)
    +    Graphics.profile_applied.connect(_apply_quality)
         _apply_quality()
         _mix_rain()
         yard.play()
    @@ -59,13 +60,19 @@ func _ready() -> void:
     func _apply_quality() -> void:
         rain.multimesh.visible_instance_count = Graphics.profile.rain_streaks
    
    +## Lock all three rain shaders before the first frame of a fixed-pose capture.
    +func freeze_weather(seconds: float) -> void:
    +    set_process(false)
    +    elapsed = seconds
    +    _update_lightning(0.0, true)
    +
     func _physics_process(_delta: float) -> void:
         $Steps.advance(player, quiet_db)
    
     func _process(delta: float) -> void:
         elapsed += delta
         var quiet: bool = player.thought_voice.playing or chapter.hidden_radio.voice_player.playing \
    -            or get_tree().has_group("modal_interaction") or chapter.flags.chapter_completed
    +            or get_tree().has_group("modal_interaction") or chapter.state.chapter_completed
         quiet_db = move_toward(quiet_db, -11.0 if quiet else 0.0, delta * (75.0 if quiet else 13.0))
         _mix_rain()
         _update_lightning(delta, quiet)
    extends StaticBody3D
    ## Small chapter-specific interactable forwarding narrative state to its owner.
    var interaction_text := "Examinar"
    func _ready() -> void:
        interaction_text = str(get_meta("prompt", "Examinar"))
    func interact(_actor: Node3D) -> void:
        var owner_node: Node = get_meta("owner")
        if is_instance_valid(owner_node):
            owner_node.handle_prop(str(get_meta("key", "")), interaction_text, str(get_meta("line", "")))
    -rw-rw-r-- 1 lucho lucho   89 Dec 19 00:03 foundation.log
    -rw-rw-r-- 1 lucho lucho  114 Dec 19 00:03 graphics.log
    -rw-rw-r-- 1 lucho lucho  320 Dec 19 00:03 house.log
    -rw-rw-r-- 1 lucho lucho 2204 Dec 19 00:03 import.log
    -rw-rw-r-- 1 lucho lucho   71 Dec 19 00:03 intro_voice.log
    -rw-rw-r-- 1 lucho lucho   85 Dec 19 00:03 phase1.log
    -rw-rw-r-- 1 lucho lucho   85 Dec 19 00:03 reveal.log
    -rw-rw-r-- 1 lucho lucho  173 Dec 19 00:03 route.log
    -rw-rw-r-- 1 lucho lucho   84 Dec 19 00:03 storm.log
    -rw-rw-r-- 1 lucho lucho  101 Dec 19 00:03 ux_regressions.log
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        ls -la "$work" | grep after; git status --short | tail -15; grep -i 'socket\|error:' "$work/runner/import.log"; cat "$work/runner/intro_voice.log"; git ls-files | rg '^android/|^dist|^tools|AGENTS.md'; git diff --check
    drwxrwxr-x   2 lucho  lucho    1240 Dec 19 00:03 after-main
    -rw-rw-r--   1 lucho  lucho    8474 Dec 19 00:03 after-main.log
    drwxrwxr-x   2 lucho  lucho     420 Dec 19 00:03 after-mainlit
    -rw-rw-r--   1 lucho  lucho    2821 Dec 19 00:03 after-mainlit.log
    drwxrwxr-x   3 lucho  lucho      60 Dec 19 00:02 data-after
    ?? scripts/world/chapter_state.gd.uid
    ?? scripts/world/fuse_board.gd
    ?? scripts/world/fuse_board.gd.uid
    ?? scripts/world/house_builder.gd
    ?? scripts/world/house_builder.gd.uid
    ?? tests/benchmark_check.gd
    ?? tests/benchmark_check.gd.uid
    ?? tests/foundation_check.gd
    ?? tests/foundation_check.gd.uid
    ?? tests/route_check.gd
    ?? tests/route_check.gd.uid
    ?? tools/benchmark_options.gd
    ?? tools/benchmark_options.gd.uid
    ?? tools/run_android.sh
    ?? tools/test.sh
    ERROR: Condition "_sock == -1" is true. Returning: FAILED
       at: _inet_open (drivers/unix/net_socket_unix.cpp:288)
    ERROR: Condition "p_image.is_null()" is true.
    ERROR: Condition "err != OK" is true. Returning: ERR_CANT_CREATE
    ERROR: Condition "p_image.is_null()" is true.
    ERROR: Condition "_sock == -1" is true. Returning: FAILED
       at: _inet_open (drivers/unix/net_socket_unix.cpp:288)
    ERROR: Condition "err != OK" is true. Returning: ERR_CANT_CREATE
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    tools/benchmark_perf.gd
    tools/benchmark_perf.gd.uid
    tools/capture_graphics.gd
    tools/capture_graphics.gd.uid
    tools/export_presets.cfg.example
    tools/generate_graphics_assets.py
    tools/generate_storm_audio.py
    tools/graphics_poses.gd
    tools/graphics_poses.gd.uid
    tools/resolution_probe.gd
    tools/resolution_probe.gd.uid
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        tail -9 "$work/runner-output"; tail -2 "$work/after-mainlit.log"; date -u; head -20 tests/intro_voice_check.gd; cat tools/resolution_probe.gd | head -38; cat /tmp/tlf-f1-validation.vX7BGlGy/interrupt.log | head
    Running phase1
    Passed phase1
    Running route
    Passed route
    Running benchmark
    Passed benchmark
    Running foundation
    Passed foundation
    Running intro_voice
    [capture] high/chapter_service -> /tmp/tlf-foundation.HyAwsuDr/after-mainlit/high_chapter_service_on.png  mean=0.419 p05=0.219 p95=0.582  (1280x720)
    [capture] done -> /tmp/tlf-foundation.HyAwsuDr/after-mainlit
    Sat Dec 19 03:04:03 UTC 2026
    extends SceneTree
    ## Use real time so the Theora decoder and the audio clock stay together.
    const AudioTeardown = preload("res://scripts/audio_teardown.gd")
    
    func _initialize() -> void:
        _run.call_deferred()
    
    func _run() -> void:
        create_timer(42.0).timeout.connect(func(): quit(1))
        for skip in [true, false]:
            change_scene_to_file("res://scenes/cinematics/intro.tscn")
            await scene_changed
            var intro := current_scene
            var voice := intro.get_node("PhoneVoice") as AudioStreamPlayer
            var video := intro.get_node("VideoPlayer") as VideoStreamPlayer
            var caption := intro.get_node("Subtitle") as Label
            await create_timer(8.0).timeout
            assert(not voice.playing and not caption.visible)
            await create_timer(2.5).timeout
            assert(voice.playing and caption.visible and video.volume_db < 0)
    extends SceneTree
    ## Prints the real render-target size for windowed vs fullscreen mode.
    ## Run with: godot --path . -s res://tools/resolution_probe.gd
    
    func _initialize() -> void:
        call_deferred("_probe")
    
    func _probe() -> void:
        await process_frame
        var win := root
        print("[probe] desktop size: ", DisplayServer.screen_get_size())
        print("[probe] screen scale: ", DisplayServer.screen_get_scale())
        print("[probe] window scale: ", win.get_final_transform())
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
        DisplayServer.window_set_size(Vector2i(1920, 1080))
        for i in 4:
            await process_frame
        _dump("windowed 1920x1080", win)
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
        for i in 6:
            await process_frame
        _dump("fullscreen", win)
        quit(0)
    
    func _dump(label: String, win: Window) -> void:
        print("[probe] %s: window=%s content_scale_factor=%.3f mode=%d viewport_texture=%s" % [
                label, str(win.size), win.content_scale_factor,
                int(win.content_scale_mode),
                str(win.get_texture().get_size())])
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        ls "$work" | grep after; wc -l scripts/world/house_builder.gd; cat scripts/world/fuse_board.gd | sed -n '51,121p'; rg 'intro|phone|radio' tests/phase1_check.gd
    after-main
    after-main.log
    after-mainlit
    after-mainlit.log
    after-yard
    after-yard.log
    data-after
    507 scripts/world/house_builder.gd
    func _light_level(level: float) -> void:
        var levels := {"kitchen": level, "hall": smoothstep(.25, 1, level), "other": smoothstep(.65, 1, level)}
        for light in house.power_lights:
            light.light_energy = 3.2 * levels[light.get_meta("zone")]
            light.visible = light.light_energy > 0
        for zone in house.bulb_materials:
            house.bulb_materials[zone].emission_energy_multiplier = 2.2 * levels[zone]
        level = levels.other
        var powered := level > 0.0
        var scene_light_levels := {
            "CeilingLamp/Light": 2.7,
            "Exterior/PorchLight": 2.1,
            "LightingRig/Moonlight": 1.5,
            "LightingRig/WindowFill": 0.8,
            "LightingRig/CorridorFill": 1.25,
        }
        for path in scene_light_levels:
            var light := main.get_node_or_null(path) as Light3D
            if light:
                var minimum := .35 if path == "LightingRig/Moonlight" else 0.0
                light.light_energy = lerpf(minimum, float(scene_light_levels[path]), level)
                light.visible = light.light_energy > 0
        var environment_node := main.get_node_or_null("WorldEnvironment") as WorldEnvironment
        if environment_node and environment_node.environment:
            var env := environment_node.environment
            env.ambient_light_energy = lerpf(.07, .18, level)
            env.ambient_light_color = Color(.72,.83,1).lerp(Color(.3,.36,.49), level)
            env.tonemap_exposure = lerpf(2.6, 1.25, level)
        _set_emission(main.get_node_or_null("CeilingLamp/Bulb"),powered,5.2 * level)
        _set_emission(main.get_node_or_null("CeilingLamp/Filament"),powered,5.2 * level)
        _set_emission(main.get_node_or_null("LightingRig/CorridorBulb"),powered,4.0 * level)
        _set_emission(main.get_node_or_null("Exterior/PorchGlass"), powered, 3.0 * level)
    
    func _set_emission(node: Node, enabled: bool, energy: float) -> void:
        var mesh := node as MeshInstance3D
        if mesh == null or mesh.mesh == null:
            return
        var source := mesh.material_override as StandardMaterial3D
        if source != null:
            if not mesh.has_meta("_chapter_emission_initialized"):
                source=source.duplicate() as StandardMaterial3D
                mesh.material_override=source
                mesh.set_meta("_chapter_emission_initialized", true)
            source.emission_enabled=enabled
            source.emission_energy_multiplier=energy if enabled else 0.0
            return
        # Scene-authored fixtures use per-surface overrides, so duplicate those too
        # instead of leaving an unpowered bulb visibly glowing at game start.
        for surface in mesh.mesh.get_surface_count():
            var surface_material := mesh.get_surface_override_material(surface) as StandardMaterial3D
            if surface_material == null:
                surface_material=mesh.mesh.surface_get_material(surface) as StandardMaterial3D
            if surface_material == null:
                continue
            if not mesh.has_meta("_chapter_emission_initialized"):
                surface_material=surface_material.duplicate() as StandardMaterial3D
                mesh.set_surface_override_material(surface,surface_material)
            surface_material.emission_enabled=enabled
            surface_material.emission_energy_multiplier=energy if enabled else 0.0
        mesh.set_meta("_chapter_emission_initialized", true)
    ## Intro and arrival now precede Main. The radio is in the study and its first
        var radio := scene.get_node("ChapterOne/HiddenShortwaveRadio") as Radio
        ray.look_at(radio.get_node("CollisionShape3D").global_position)
        _check(ray.get_collider() == radio and player.hud.prompt_label.text == "[E] " + radio.interaction_text,
                "Missing in-range prompt for the study radio")
        _check(radio.activation_count == 1 and player.hud.active_message_text.contains("apagado"),
                "Held interaction must examine the unpowered radio only once")
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        TEST_LOG_DIR="$work/runner" tools/test.sh > "$work/runner-output" 2>&1; result=$?; tail -35 "$work/runner-output"; exit $result
    Test logs: /tmp/tlf-foundation.HyAwsuDr/runner
    Running import
    Passed import
    Running arrival
    Passed arrival
    Running storm
    Passed storm
    Running house
    Passed house
    Running chapter_one
    Passed chapter_one
    Running ux_regressions
    Passed ux_regressions
    Running reveal
    Passed reveal
    Running graphics
    Passed graphics
    Running phase1
    Passed phase1
    Running route
    Passed route
    Running benchmark
    Passed benchmark
    Running foundation
    Passed foundation
    Running intro_voice
    Passed intro_voice
    ✓ • 47.06s

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        tail -4 "$work/after-yard.log"; tail -4 "$work/runner/intro_voice.log"; grep -v '^[ #]' tools/test.sh | wc -l; git status --short | wc -l; date -u
    [capture] high/path -> /tmp/tlf-foundation.HyAwsuDr/after-yard/high_path_on.png  mean=0.224 p05=0.088 p95=0.370  (1280x720)
    [capture] high/forest -> /tmp/tlf-foundation.HyAwsuDr/after-yard/high_forest_off.png  mean=0.158 p05=0.075 p95=0.242  (1280x720)
    [capture] high/forest -> /tmp/tlf-foundation.HyAwsuDr/after-yard/high_forest_on.png  mean=0.156 p05=0.074 p95=0.246  (1280x720)
    [capture] done -> /tmp/tlf-foundation.HyAwsuDr/after-yard
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [intro-voice] PASS
    30
    38
    Sat Dec 19 03:04:17 UTC 2026
    ✓ • 0ms

## Assistant

All 12 suites passed locally, including the real-time intro and a new test that restarts the game with the tuner open. I’ll repeat the run from a clean copy and compare the 168 before-and-after views. The scripted route checks progression and captions, but it can’t measure how a first-time player understands the story.

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr; export XDG_DATA_HOME="$work/data-after"
        for view in main mainlit yard yardlit; do
         args=()
         if [[ "$view" == yard* ]]; then args+=(--arrival); fi
         if [[ "$view" == *lit ]]; then args+=(--powered); fi
         timeout 180 godot --path . --resolution 1280x720 --fixed-fps 60 -s res://tools/capture_graphics.gd -- --out="$work/after-$view" --presets=low,medium,high "${args[@]}" > "$work/after-$view.log" 2>&1 || { tail -30 "$work/after-$view.log"; exit 1; }
         head -6 "$work/after-$view.log"; tail -1 "$work/after-$view.log"
        done
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    Vulkan 1.4.354 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics (RADV RENOIR)
    
    [capture] adapter: AMD Radeon Graphics (RADV RENOIR) | renderer: forward_plus
    [capture] low/lamp_desk -> /tmp/tlf-foundation.HyAwsuDr/after-main/low_lamp_desk_off.png  mean=0.246 p05=0.114 p95=0.430  (1280x720)
    [capture] low/lamp_desk -> /tmp/tlf-foundation.HyAwsuDr/after-main/low_lamp_desk_on.png  mean=0.258 p05=0.116 p95=0.464  (1280x720)
    [capture] done -> /tmp/tlf-foundation.HyAwsuDr/after-main
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    Vulkan 1.4.354 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics (RADV RENOIR)
    
    [capture] adapter: AMD Radeon Graphics (RADV RENOIR) | renderer: forward_plus
    [capture] low/lamp_desk -> /tmp/tlf-foundation.HyAwsuDr/after-mainlit/low_lamp_desk_off.png  mean=0.434 p05=0.248 p95=0.627  (1280x720)
    [capture] low/lamp_desk -> /tmp/tlf-foundation.HyAwsuDr/after-mainlit/low_lamp_desk_on.png  mean=0.438 p05=0.249 p95=0.636  (1280x720)
    [capture] done -> /tmp/tlf-foundation.HyAwsuDr/after-mainlit
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    Vulkan 1.4.354 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics (RADV RENOIR)
    
    [capture] adapter: AMD Radeon Graphics (RADV RENOIR) | renderer: forward_plus
    [capture] low/yard -> /tmp/tlf-foundation.HyAwsuDr/after-yard/low_yard_off.png  mean=0.130 p05=0.052 p95=0.189  (1280x720)
    [capture] low/yard -> /tmp/tlf-foundation.HyAwsuDr/after-yard/low_yard_on.png  mean=0.137 p05=0.052 p95=0.208  (1280x720)
    [capture] done -> /tmp/tlf-foundation.HyAwsuDr/after-yard
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    Vulkan 1.4.354 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics (RADV RENOIR)
    
    [capture] adapter: AMD Radeon Graphics (RADV RENOIR) | renderer: forward_plus
    [capture] low/yard -> /tmp/tlf-foundation.HyAwsuDr/after-yardlit/low_yard_off.png  mean=0.136 p05=0.011 p95=0.233  (1280x720)
    [capture] low/yard -> /tmp/tlf-foundation.HyAwsuDr/after-yardlit/low_yard_on.png  mean=0.141 p05=0.013 p95=0.237  (1280x720)
    [capture] done -> /tmp/tlf-foundation.HyAwsuDr/after-yardlit
    ✓ • 2m 01s

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        cat > tools/benchmark.sh <<'SH'
        #!/usr/bin/env bash
        # Release comparison: repeat identical captures, keeping live weather separate.
        set -euo pipefail
        
        root=$(cd "$(dirname "$0")/.." && pwd)
        godot=${GODOT:-godot}
        if [[ ${1:-} == --help ]]; then
            echo 'Usage: tools/benchmark.sh [output directory]'
            echo 'Runs three fixed-weather comparisons (600 frames/pose) and one live storm.'
            exit 0
        fi
        if (( $# > 1 )); then
            echo 'Usage: tools/benchmark.sh [output directory]' >&2
            exit 2
        fi
        reports=${1:-$(mktemp -d "${TMPDIR:-/tmp}/tlf-reports.XXXXXXXX")}
        mkdir -p "$reports"
        reports=$(cd "$reports" && pwd)
        echo "Benchmark reports: $reports"
        scratch=$(mktemp -d "${TMPDIR:-/tmp}/tlf-benchmark.XXXXXXXX")
        trap 'rm -rf -- "$scratch"' EXIT
        export XDG_DATA_HOME="$scratch"
        
        for run in fixed-1 fixed-2 fixed-3 live; do
            args=()
            if [[ $run == live ]]; then args+=(--live-storm); fi
            echo "Measuring $run"
            "$godot" --path "$root" -s res://tools/benchmark_perf.gd -- \
                --size=1280x720 --presets=low,medium,high --warmup=30 --samples=600 \
                --seed=317 --out="$reports/$run.json" "${args[@]}" 2>&1 | tee "$reports/$run.log"
            if [[ ! -s $reports/$run.json ]] || grep -q 'ERROR:' "$reports/$run.log"; then
                echo "Benchmark failed. See $reports/$run.log" >&2
                exit 1
            fi
        done
        SH
        chmod +x tools/benchmark.sh
        tail -3 "$work/after-yardlit.log"
        cat > "$work/diffshots.py" <<'PY'
        from pathlib import Path
        from PIL import Image,ImageChops, ImageStat
        from statistics import mean
        root=Path(__file__).parent
        for group in ['main','mainlit','yard','yardlit']:
            errors=[]
            for a in sorted((root/f'before-{group}').glob('*.png')):
                b = root/f'after-{group}'/a.name
                if not b.exists(): continue
                diff=ImageChops.difference(Image.open(a).convert('RGB'), Image.open(b).convert('RGB'))
                errors.append((mean(ImageStat.Stat(diff).mean),a.name))
            print(group,len(errors), sum(e[0]==0 for e in errors),sorted(errors,reverse=True)[:3])
        PY
        python3 "$work/diffshots.py"
    [capture] high/forest -> /tmp/tlf-foundation.HyAwsuDr/after-yardlit/high_forest_off.png  mean=0.230 p05=0.109 p95=0.326  (1280x720)
    [capture] high/forest -> /tmp/tlf-foundation.HyAwsuDr/after-yardlit/high_forest_on.png  mean=0.223 p05=0.105 p95=0.316  (1280x720)
    [capture] done -> /tmp/tlf-foundation.HyAwsuDr/after-yardlit
    main 60 60 [(0.0, 'medium_window_on.png'), (0.0, 'medium_window_off.png'), (0.0, 'medium_moon_on.png')]
    mainlit 60 16 [(68.27973126446759, 'medium_lamp_on.png'), (67.856572265625, 'medium_lamp_off.png'), (66.96801323784722, 'high_lamp_on.png')]
    yard 24 24 [(0.0, 'medium_yard_on.png'), (0.0, 'medium_yard_off.png'), (0.0, 'medium_path_on.png')]
    yardlit 24 24 [(0.0, 'medium_yard_on.png'), (0.0, 'medium_yard_off.png'), (0.0, 'medium_path_on.png')]
    ✓ • 6.45s

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        tail -6 "$work/baseline.log"; which ruby; git status --short
    Measuring fixed-1
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    Vulkan 1.4.354 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics (RADV RENOIR)
    
    [benchmark] arrival/dark/yard/low: 312.3 FPS, p99 5.53 ms
    [benchmark] arrival/dark/house/low: 296.8 FPS, p99 5.31 ms
    /home/lucho/.local/share/mise/installs/ruby/latest/bin/ruby
     M README.md
     M docs/CHAPTER1_PROGRESS.md
     M scenes/interactables/photo_view.tscn
     M scripts/graphics/graphics.gd
     M scripts/settings.gd
     M scripts/world/chapter_one.gd
     M scripts/world/storm.gd
     M tests/phase1_check.gd
     M tests/ux_regressions_check.gd
     M tools/benchmark_perf.gd
    ?? .github/workflows/game-checks.yml
    ?? docs/EPISODE_1_ROADMAP.md
    ?? scripts/interactables/photo_view.gd
    ?? scripts/interactables/photo_view.gd.uid
    ?? scripts/interactables/radio_tuner.gd
    ?? scripts/interactables/radio_tuner.gd.uid
    ?? scripts/player/interaction_controller.gd
    ?? scripts/player/interaction_controller.gd.uid
    ?? scripts/world/chapter_hints.gd
    ?? scripts/world/chapter_hints.gd.uid
    ?? scripts/world/chapter_sequences.gd
    ?? scripts/world/chapter_sequences.gd.uid
    ?? scripts/world/chapter_state.gd
    ?? scripts/world/chapter_state.gd.uid
    ?? scripts/world/fuse_board.gd
    ?? scripts/world/fuse_board.gd.uid
    ?? scripts/world/house_builder.gd
    ?? scripts/world/house_builder.gd.uid
    ?? tests/benchmark_check.gd
    ?? tests/benchmark_check.gd.uid
    ?? tests/foundation_check.gd
    ?? tests/foundation_check.gd.uid
    ?? tests/route_check.gd
    ?? tests/route_check.gd.uid
    ?? tools/benchmark.sh
    ?? tools/benchmark_options.gd
    ?? tools/benchmark_options.gd.uid
    ?? tools/run_android.sh
    ?? tools/test.sh
    ✓ • 14ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        paste <(grep -E 'mean' "$work/before-mainlit.log" | awk '{print $2,$5}') <(grep -E 'mean' "$work/after-mainlit.log" | awk '{print $5}'); grep 'ERROR:' "$work"/{before,after}-*.log || true; cat scripts/graphics/post_fx.gd; cat scripts/world/chapter_hints.gd | head -8; tail -4 "$work/baseline.log"
    low/lamp_desk mean=0.434    mean=0.434
    low/lamp_desk mean=0.438    mean=0.438
    low/window mean=0.389    mean=0.389
    low/window mean=0.393    mean=0.393
    low/corridor mean=0.364    mean=0.364
    low/corridor mean=0.368    mean=0.368
    low/moon mean=0.406    mean=0.406
    low/moon mean=0.410    mean=0.410
    low/lamp mean=0.545    mean=0.545
    low/lamp mean=0.547    mean=0.547
    low/flashlight mean=0.458    mean=0.458
    low/flashlight mean=0.463    mean=0.463
    low/chapter_hall mean=0.504    mean=0.504
    low/chapter_hall mean=0.508    mean=0.508
    low/chapter_kitchen mean=0.449    mean=0.449
    low/chapter_kitchen mean=0.454    mean=0.454
    low/chapter_study mean=0.398    mean=0.398
    low/chapter_study mean=0.403    mean=0.403
    low/chapter_service mean=0.427    mean=0.602
    low/chapter_service mean=0.435    mean=0.435
    medium/lamp_desk mean=0.374    mean=0.375
    medium/lamp_desk mean=0.382    mean=0.184
    medium/window mean=0.342    mean=0.167
    medium/window mean=0.347    mean=0.168
    medium/corridor mean=0.341    mean=0.167
    medium/corridor mean=0.346    mean=0.169
    medium/moon mean=0.365    mean=0.177
    medium/moon mean=0.369    mean=0.178
    medium/lamp mean=0.509    mean=0.238
    medium/lamp mean=0.511    mean=0.239
    medium/flashlight mean=0.395    mean=0.191
    medium/flashlight mean=0.401    mean=0.193
    medium/chapter_hall mean=0.425    mean=0.205
    medium/chapter_hall mean=0.430    mean=0.206
    medium/chapter_kitchen mean=0.370    mean=0.180
    medium/chapter_kitchen mean=0.375    mean=0.181
    medium/chapter_study mean=0.346    mean=0.169
    medium/chapter_study mean=0.351    mean=0.170
    medium/chapter_service mean=0.407    mean=0.202
    medium/chapter_service mean=0.419    mean=0.205
    high/lamp_desk mean=0.379    mean=0.184
    high/lamp_desk mean=0.383    mean=0.186
    high/window mean=0.337    mean=0.163
    high/window mean=0.342    mean=0.164
    high/corridor mean=0.357    mean=0.174
    high/corridor mean=0.361    mean=0.175
    high/moon mean=0.366    mean=0.177
    high/moon mean=0.370    mean=0.180
    high/lamp mean=0.494    mean=0.233
    high/lamp mean=0.496    mean=0.229
    high/flashlight mean=0.393    mean=0.392
    high/flashlight mean=0.399    mean=0.398
    high/chapter_hall mean=0.428    mean=0.428
    high/chapter_hall mean=0.432    mean=0.432
    high/chapter_kitchen mean=0.373    mean=0.373
    high/chapter_kitchen mean=0.377    mean=0.377
    high/chapter_study mean=0.350    mean=0.350
    high/chapter_study mean=0.355    mean=0.355
    high/chapter_service mean=0.408    mean=0.408
    high/chapter_service mean=0.419    mean=0.419
    extends CanvasLayer
    ## World-only finishing overlay (vignette + stable film grain). It sits on a
    ## CanvasLayer between the 3D world and the HUD/pause UI and receives its
    ## quality parameters from the Graphics controller.
    
    const POST_FX_GROUP := &"graphics_post_fx"
    const GRAIN_VIGNETTE_SHADER := preload("res://shaders/post_process.gdshader")
    const VIGNETTE_SHADER := preload("res://shaders/vignette_only.gdshader")
    
    @onready var overlay: ColorRect = $Overlay
    var _grain_material: ShaderMaterial
    var _vignette_material: ShaderMaterial
    
    func _ready() -> void:
        add_to_group(POST_FX_GROUP)
        _grain_material = ShaderMaterial.new()
        _grain_material.shader = GRAIN_VIGNETTE_SHADER
        _vignette_material = ShaderMaterial.new()
        _vignette_material.shader = VIGNETTE_SHADER
        overlay.material = _grain_material
        var graphics := get_node_or_null("/root/Graphics")
        if graphics != null:
            graphics.call("apply_to_node", self)
    
    func apply_quality_profile(profile: Dictionary) -> void:
        if overlay == null:
            return
        var grain_strength := float(profile.get("grain_strength", 0.0))
        var vignette_strength := float(profile.get("vignette_strength", 0.0))
        overlay.visible = grain_strength > 0.0001 or vignette_strength > 0.0001
        if not overlay.visible:
            return
        if grain_strength > 0.0001:
            _grain_material.set_shader_parameter("grain_strength", grain_strength)
            _grain_material.set_shader_parameter("vignette_strength", vignette_strength)
            overlay.material = _grain_material
        else:
            _vignette_material.set_shader_parameter("vignette_strength", vignette_strength)
            overlay.material = _vignette_material
    extends Node
    ## Pause-aware narration and escalating hints scoped to this run.
    const Layout = preload("res://scripts/world/house_layout.gd")
    const ChapterState = preload("res://scripts/world/chapter_state.gd")
    const Intro := preload("res://scripts/menu/intro_cinematic.gd")
    const THOUGHTS := {
        "recap": [preload("res://assets/audio/thoughts/recap.wav"), "Esa mujer no dijo quién era, pero sabía mi nombre. Me pidió que viniera a la casa... que hay algo que tengo que encontrar."],
        "spare": [preload("res://assets/audio/thoughts/spare.wav"), "Ni una luz en toda la casa. Si saltó un fusible, papá siempre dejaba alguno de repuesto."],
    [benchmark] arrival/dark/yard/low: 312.3 FPS, p99 5.53 ms
    [benchmark] arrival/dark/house/low: 296.8 FPS, p99 5.31 ms
    [benchmark] arrival/dark/path/low: 239.6 FPS, p99 6.62 ms
    [benchmark] arrival/dark/forest/low: 308.3 FPS, p99 5.28 ms
    ✓ • 22ms

## Activity

    Viewed image /tmp/tlf-foundation.HyAwsuDr/after-mainlit/medium_lamp_on.png

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        tail -12 "$work/baseline.log"; cat scripts/player/player_controller.gd | head -39; cat tools/capture_graphics.gd | sed -n '34,98p'; ls "$work/reports"; date -u
    Benchmark reports: /tmp/tlf-foundation.HyAwsuDr/reports
    Measuring fixed-1
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    Vulkan 1.4.354 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics (RADV RENOIR)
    
    [benchmark] arrival/dark/yard/low: 312.3 FPS, p99 5.53 ms
    [benchmark] arrival/dark/house/low: 296.8 FPS, p99 5.31 ms
    [benchmark] arrival/dark/path/low: 239.6 FPS, p99 6.62 ms
    [benchmark] arrival/dark/forest/low: 308.3 FPS, p99 5.28 ms
    [benchmark] arrival/powered/yard/low: 208.1 FPS, p99 14.87 ms
    [benchmark] arrival/powered/house/low: 128.1 FPS, p99 20.48 ms
    [benchmark] arrival/powered/path/low: 200.2 FPS, p99 7.32 ms
    class_name PlayerController
    extends CharacterBody3D
    ## First-person player controller: WASD movement with acceleration,
    ## gravity, mouse capture handling and interaction dispatch.
    ## All tuning parameters are exported for inspector editing.
    
    @export_group("Movement")
    @export var walk_speed: float = 3.0
    @export var sprint_speed: float = 4.8
    @export var acceleration: float = 12.0
    @export var deceleration: float = 14.0
    @export var gravity: float = 18.0
    
    @export_group("Body")
    ## Total capsule height in metres (feet to head).
    @export var player_height: float = 1.7
    ## Height of the camera pivot above the player origin (feet level).
    @export var camera_height: float = 1.58
    
    @export_group("Interaction")
    @export var interaction_prompt_prefix: String = "[E] "
    
    @onready var collision_shape: CollisionShape3D = $CollisionShape3D
    @onready var camera_pivot: Node3D = $CameraPivot
    @onready var camera: Camera3D = $CameraPivot/Camera3D
    @onready var interaction_ray: RayCast3D = $CameraPivot/Camera3D/InteractionRay
    @onready var hud: PlayerHud = $UI
    @onready var thought_voice: AudioStreamPlayer = $ThoughtVoice
    var _last_prompt_text := ""
    
    func _ready() -> void:
        add_to_group("player_voice")
        _apply_body_dimensions()
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    
    func narrate_thought(stream: AudioStream, subtitles: String) -> void:
        if stream == null:
            return
        thought_voice.stop()
    func _initialize() -> void:
        if DisplayServer.get_name() == "headless":
            print("[capture] A real display/GPU is required; run without --headless.")
            quit(2)
            return
        _parse_args()
        settings = root.get_node_or_null("Settings")
        if settings == null:
            print("[capture] Settings autoload missing")
            quit(2)
            return
        settings.call("reset_to_defaults")
        DisplayServer.window_set_size(Vector2i(width, height))
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
        DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
    
        var packed: Resource = load("res://scenes/main/arrival.tscn" if arrival else MAIN_SCENE)
        if packed == null or not (packed is PackedScene):
            print("[capture] main.tscn failed to load")
            quit(2)
            return
        main = packed.instantiate()
        root.add_child(main)
        _run_captures()
    
    func _parse_args() -> void:
        for arg: String in OS.get_cmdline_user_args():
            var value := arg.get_slice("=", 1)
            if arg == "--arrival": arrival = true
            elif arg == "--powered": powered = true
            elif arg.begins_with("--out="):
                out_dir = value
            elif arg.begins_with("--presets="):
                presets.clear()
                for preset: String in value.split(",", false):
                    if preset in ["low", "medium", "high"]:
                        presets.append(preset)
                if presets.is_empty():
                    presets = ["low", "medium", "high"]
            elif arg.begins_with("--width="):
                width = maxi(640, int(value))
            elif arg.begins_with("--height="):
                height = maxi(360, int(value))
    
    func _run_captures() -> void:
        # Let room generation, deferred material import and light setup settle.
        for i in 6:
            await process_frame
        player = main.get_node_or_null("Player") as CharacterBody3D
        var hud := main.get_node_or_null("Player/UI") as CanvasLayer
        if hud != null:
            hud.visible = false
        if player == null:
            print("[capture] Player missing; cannot place capture cameras")
            quit(2)
            return
        player.set_physics_process(false)
        camera = player.get_node_or_null("CameraPivot/Camera3D") as Camera3D
        flashlight = player.get_node_or_null("CameraPivot/Camera3D/Flashlight") as SpotLight3D
        if camera == null:
            print("[capture] Player camera missing")
            quit(2)
            return
    
        print("[capture] adapter: ", RenderingServer.get_video_adapter_name(),
    fixed-1.log
    Sat Dec 19 03:05:06 UTC 2026
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        ps -eo pid,ppid,cmd | grep -e 'tools/benchmark' | head -9; godot --help | grep -Ei 'focus|mouse|offscreen|window mode|position|minimiz|always-on|audio-driver'; tail -3 "$work/baseline.log"
          1       0 codex-linux-sandbox --launcher-statm-fd=4 --launcher-statm-fd=3 --sandbox-policy-cwd /home/lucho/projects/luuchorocha/the-last-frequency --command-cwd /home/lucho/projects/luuchorocha/the-last-frequency --permission-profile {"type":"managed","file_system":{"type":"restricted","entries":[{"path":{"type":"special","value":{"kind":"root"}},"access":"read"},{"path":{"type":"path","path":"/home/lucho/projects/luuchorocha/the-last-frequency"},"access":"write"},{"path":{"type":"special","value":{"kind":"slash_tmp"}},"access":"write"},{"path":{"type":"path","path":"/home/lucho/projects/luuchorocha/the-last-frequency/.git"},"access":"read","missing_path_behavior":"skip"},{"path":{"type":"path","path":"/home/lucho/projects/luuchorocha/the-last-frequency/.agents"},"access":"read","missing_path_behavior":"skip"},{"path":{"type":"path","path":"/home/lucho/projects/luuchorocha/the-last-frequency/.codex"},"access":"read","missing_path_behavior":"skip"},{"path":{"type":"path","path":"/home/lucho/projects/luuchorocha/the-last-frequency/.aws"},"access":"read","missing_path_behavior":"skip"}]},"network":"restricted"} --apply-seccomp-then-exec -- /usr/bin/zsh -c __CODEX_SNAPSHOT_OVERRIDE_SET_0="${CODEX_APPLY_PATCH_PRESERVE_LINE_ENDINGS+x}" __CODEX_SNAPSHOT_OVERRIDE_0="${CODEX_APPLY_PATCH_PRESERVE_LINE_ENDINGS-}" __CODEX_SNAPSHOT_OVERRIDE_SET_1="${CODEX_PERMISSION_PROFILE+x}" __CODEX_SNAPSHOT_OVERRIDE_1="${CODEX_PERMISSION_PROFILE-}" __CODEX_SNAPSHOT_OVERRIDE_SET_2="${CODEX_PLUGIN_METRICS_OUTPUT+x}" __CODEX_SNAPSHOT_OVERRIDE_2="${CODEX_PLUGIN_METRICS_OUTPUT-}" __CODEX_SNAPSHOT_OVERRIDE_SET_3="${CODEX_SESSION_ID+x}" __CODEX_SNAPSHOT_OVERRIDE_3="${CODEX_SESSION_ID-}" __CODEX_SNAPSHOT_OVERRIDE_SET_4="${CODEX_THREAD_ID+x}" __CODEX_SNAPSHOT_OVERRIDE_4="${CODEX_THREAD_ID-}" __CODEX_SNAPSHOT_OVERRIDE_SET_5="${CODEX_TOOL_CALL_ID+x}" __CODEX_SNAPSHOT_OVERRIDE_5="${CODEX_TOOL_CALL_ID-}" __CODEX_SNAPSHOT_OVERRIDE_SET_6="${CODEX_VERSION+x}" __CODEX_SNAPSHOT_OVERRIDE_6="${CODEX_VERSION-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_0="${ALL_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_0="${ALL_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_1="${BUNDLE_HTTPS_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_1="${BUNDLE_HTTPS_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_2="${BUNDLE_HTTP_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_2="${BUNDLE_HTTP_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_3="${BUNDLE_NO_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_3="${BUNDLE_NO_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_4="${BUNDLE_SSL_CA_CERT+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_4="${BUNDLE_SSL_CA_CERT-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_5="${CARGO_HTTP_CAINFO+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_5="${CARGO_HTTP_CAINFO-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_6="${CODEX_CA_CERTIFICATE+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_6="${CODEX_CA_CERTIFICATE-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_7="${CODEX_NETWORK_ALLOW_LOCAL_BINDING+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_7="${CODEX_NETWORK_ALLOW_LOCAL_BINDING-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_8="${CODEX_NETWORK_PROXY_ACTIVE+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_8="${CODEX_NETWORK_PROXY_ACTIVE-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_9="${CODEX_NETWORK_PROXY_ATTRIBUTION+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_9="${CODEX_NETWORK_PROXY_ATTRIBUTION-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_10="${CODEX_NETWORK_PROXY_BROKERED_CREDENTIALS+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_10="${CODEX_NETWORK_PROXY_BROKERED_CREDENTIALS-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_11="${CODEX_NETWORK_PROXY_CREDENTIAL_BROKER_ACTIVE+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_11="${CODEX_NETWORK_PROXY_CREDENTIAL_BROKER_ACTIVE-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_12="${CURL_CA_BUNDLE+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_12="${CURL_CA_BUNDLE-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_13="${DOCKER_HTTPS_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_13="${DOCKER_HTTPS_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_14="${DOCKER_HTTP_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_14="${DOCKER_HTTP_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_15="${ELECTRON_GET_USE_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_15="${ELECTRON_GET_USE_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_16="${FTP_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_16="${FTP_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_17="${GIT_SSL_CAINFO+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_17="${GIT_SSL_CAINFO-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_18="${HTTPS_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_18="${HTTPS_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_19="${HTTP_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_19="${HTTP_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_20="${NODE_EXTRA_CA_CERTS+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_20="${NODE_EXTRA_CA_CERTS-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_21="${NODE_USE_ENV_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_21="${NODE_USE_ENV_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_22="${NO_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_22="${NO_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_23="${NPM_CONFIG_CAFILE+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_23="${NPM_CONFIG_CAFILE-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_24="${NPM_CONFIG_HTTPS_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_24="${NPM_CONFIG_HTTPS_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_25="${NPM_CONFIG_HTTP_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_25="${NPM_CONFIG_HTTP_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_26="${NPM_CONFIG_NOPROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_26="${NPM_CONFIG_NOPROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_27="${NPM_CONFIG_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_27="${NPM_CONFIG_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_28="${PIP_CERT+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_28="${PIP_CERT-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_29="${PIP_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_29="${PIP_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_30="${REQUESTS_CA_BUNDLE+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_30="${REQUESTS_CA_BUNDLE-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_31="${SSL_CERT_FILE+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_31="${SSL_CERT_FILE-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_32="${WSS_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_32="${WSS_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_33="${WS_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_33="${WS_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_34="${YARN_HTTPS_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_34="${YARN_HTTPS_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_35="${YARN_HTTP_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_35="${YARN_HTTP_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_36="${YARN_NO_PROXY+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_36="${YARN_NO_PROXY-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_37="${all_proxy+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_37="${all_proxy-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_38="${ftp_proxy+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_38="${ftp_proxy-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_39="${http_proxy+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_39="${http_proxy-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_40="${https_proxy+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_40="${https_proxy-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_41="${no_proxy+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_41="${no_proxy-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_42="${npm_config_cafile+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_42="${npm_config_cafile-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_43="${npm_config_http_proxy+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_43="${npm_config_http_proxy-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_44="${npm_config_https_proxy+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_44="${npm_config_https_proxy-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_45="${npm_config_noproxy+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_45="${npm_config_noproxy-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_46="${npm_config_proxy+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_46="${npm_config_proxy-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_47="${ws_proxy+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_47="${ws_proxy-}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_48="${wss_proxy+x}" __CODEX_SNAPSHOT_PROXY_OVERRIDE_48="${wss_proxy-}" __CODEX_SNAPSHOT_PROXY_ENV_SET="${CODEX_NETWORK_PROXY_ACTIVE+x}"  if . '/home/lucho/.codex/shell_snapshots/01a28bce-3c0e-71a1-b87a-2c05e685e5ad.1797641878567315661.sh' >/dev/null 2>&1; then :; fi  if [ -n "${__CODEX_SNAPSHOT_OVERRIDE_SET_0}" ]; then   if [ -z "${CODEX_APPLY_PATCH_PRESERVE_LINE_ENDINGS+x}" ] || [ "${CODEX_APPLY_PATCH_PRESERVE_LINE_ENDINGS-}" != "${__CODEX_SNAPSHOT_OVERRIDE_0}" ]; then export CODEX_APPLY_PATCH_PRESERVE_LINE_ENDINGS="${__CODEX_SNAPSHOT_OVERRIDE_0}"; else export CODEX_APPLY_PATCH_PRESERVE_LINE_ENDINGS; fi else builtin unset CODEX_APPLY_PATCH_PRESERVE_LINE_ENDINGS 2>/dev/null || command unset CODEX_APPLY_PATCH_PRESERVE_LINE_ENDINGS; fi builtin unset __CODEX_SNAPSHOT_OVERRIDE_SET_0 __CODEX_SNAPSHOT_OVERRIDE_0 2>/dev/null || command unset __CODEX_SNAPSHOT_OVERRIDE_SET_0 __CODEX_SNAPSHOT_OVERRIDE_0 if [ -n "${__CODEX_SNAPSHOT_OVERRIDE_SET_1}" ]; then   if [ -z "${CODEX_PERMISSION_PROFILE+x}" ] || [ "${CODEX_PERMISSION_PROFILE-}" != "${__CODEX_SNAPSHOT_OVERRIDE_1}" ]; then export CODEX_PERMISSION_PROFILE="${__CODEX_SNAPSHOT_OVERRIDE_1}"; else export CODEX_PERMISSION_PROFILE; fi else builtin unset CODEX_PERMISSION_PROFILE 2>/dev/null || command unset CODEX_PERMISSION_PROFILE; fi builtin unset __CODEX_SNAPSHOT_OVERRIDE_SET_1 __CODEX_SNAPSHOT_OVERRIDE_1 2>/dev/null || command unset __CODEX_SNAPSHOT_OVERRIDE_SET_1 __CODEX_SNAPSHOT_OVERRIDE_1 if [ -n "${__CODEX_SNAPSHOT_OVERRIDE_SET_2}" ]; then   if [ -z "${CODEX_PLUGIN_METRICS_OUTPUT+x}" ] || [ "${CODEX_PLUGIN_METRICS_OUTPUT-}" != "${__CODEX_SNAPSHOT_OVERRIDE_2}" ]; then export CODEX_PLUGIN_METRICS_OUTPUT="${__CODEX_SNAPSHOT_OVERRIDE_2}"; else export CODEX_PLUGIN_METRICS_OUTPUT; fi else builtin unset CODEX_PLUGIN_METRICS_OUTPUT 2>/dev/null || command unset CODEX_PLUGIN_METRICS_OUTPUT; fi builtin unset __CODEX_SNAPSHOT_OVERRIDE_SET_2 __CODEX_SNAPSHOT_OVERRIDE_2 2>/dev/null || command unset __CODEX_SNAPSHOT_OVERRIDE_SET_2 __CODEX_SNAPSHOT_OVERRIDE_2 if [ -n "${__CODEX_SNAPSHOT_OVERRIDE_SET_3}" ]; then   if [ -z "${CODEX_SESSION_ID+x}" ] || [ "${CODEX_SESSION_ID-}" != "${__CODEX_SNAPSHOT_OVERRIDE_3}" ]; then export CODEX_SESSION_ID="${__CODEX_SNAPSHOT_OVERRIDE_3}"; else export CODEX_SESSION_ID; fi else builtin unset CODEX_SESSION_ID 2>/dev/null || command unset CODEX_SESSION_ID; fi builtin unset __CODEX_SNAPSHOT_OVERRIDE_SET_3 __CODEX_SNAPSHOT_OVERRIDE_3 2>/dev/null || command unset __CODEX_SNAPSHOT_OVERRIDE_SET_3 __CODEX_SNAPSHOT_OVERRIDE_3 if [ -n "${__CODEX_SNAPSHOT_OVERRIDE_SET_4}" ]; then   if [ -z "${CODEX_THREAD_ID+x}" ] || [ "${CODEX_THREAD_ID-}" != "${__CODEX_SNAPSHOT_OVERRIDE_4}" ]; then export CODEX_THREAD_ID="${__CODEX_SNAPSHOT_OVERRIDE_4}"; else export CODEX_THREAD_ID; fi else builtin unset CODEX_THREAD_ID 2>/dev/null || command unset CODEX_THREAD_ID; fi builtin unset __CODEX_SNAPSHOT_OVERRIDE_SET_4 __CODEX_SNAPSHOT_OVERRIDE_4 2>/dev/null || command unset __CODEX_SNAPSHOT_OVERRIDE_SET_4 __CODEX_SNAPSHOT_OVERRIDE_4 if [ -n "${__CODEX_SNAPSHOT_OVERRIDE_SET_5}" ]; then   if [ -z "${CODEX_TOOL_CALL_ID+x}" ] || [ "${CODEX_TOOL_CALL_ID-}" != "${__CODEX_SNAPSHOT_OVERRIDE_5}" ]; then export CODEX_TOOL_CALL_ID="${__CODEX_SNAPSHOT_OVERRIDE_5}"; else export CODEX_TOOL_CALL_ID; fi else builtin unset CODEX_TOOL_CALL_ID 2>/dev/null || command unset CODEX_TOOL_CALL_ID; fi builtin unset __CODEX_SNAPSHOT_OVERRIDE_SET_5 __CODEX_SNAPSHOT_OVERRIDE_5 2>/dev/null || command unset __CODEX_SNAPSHOT_OVERRIDE_SET_5 __CODEX_SNAPSHOT_OVERRIDE_5 if [ -n "${__CODEX_SNAPSHOT_OVERRIDE_SET_6}" ]; then   if [ -z "${CODEX_VERSION+x}" ] || [ "${CODEX_VERSION-}" != "${__CODEX_SNAPSHOT_OVERRIDE_6}" ]; then export CODEX_VERSION="${__CODEX_SNAPSHOT_OVERRIDE_6}"; else export CODEX_VERSION; fi else builtin unset CODEX_VERSION 2>/dev/null || command unset CODEX_VERSION; fi builtin unset __CODEX_SNAPSHOT_OVERRIDE_SET_6 __CODEX_SNAPSHOT_OVERRIDE_6 2>/dev/null || command unset __CODEX_SNAPSHOT_OVERRIDE_SET_6 __CODEX_SNAPSHOT_OVERRIDE_6 if [ -n "$__CODEX_SNAPSHOT_PROXY_ENV_SET" ] || [ -n "${CODEX_NETWORK_PROXY_ACTIVE+x}" ]; then if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_0}" ]; then   if [ -z "${ALL_PROXY+x}" ] || [ "${ALL_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_0}" ]; then export ALL_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_0}"; else export ALL_PROXY; fi else builtin unset ALL_PROXY 2>/dev/null || command unset ALL_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_0 __CODEX_SNAPSHOT_PROXY_OVERRIDE_0 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_0 __CODEX_SNAPSHOT_PROXY_OVERRIDE_0 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_1}" ]; then   if [ -z "${BUNDLE_HTTPS_PROXY+x}" ] || [ "${BUNDLE_HTTPS_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_1}" ]; then export BUNDLE_HTTPS_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_1}"; else export BUNDLE_HTTPS_PROXY; fi else builtin unset BUNDLE_HTTPS_PROXY 2>/dev/null || command unset BUNDLE_HTTPS_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_1 __CODEX_SNAPSHOT_PROXY_OVERRIDE_1 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_1 __CODEX_SNAPSHOT_PROXY_OVERRIDE_1 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_2}" ]; then   if [ -z "${BUNDLE_HTTP_PROXY+x}" ] || [ "${BUNDLE_HTTP_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_2}" ]; then export BUNDLE_HTTP_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_2}"; else export BUNDLE_HTTP_PROXY; fi else builtin unset BUNDLE_HTTP_PROXY 2>/dev/null || command unset BUNDLE_HTTP_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_2 __CODEX_SNAPSHOT_PROXY_OVERRIDE_2 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_2 __CODEX_SNAPSHOT_PROXY_OVERRIDE_2 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_3}" ]; then   if [ -z "${BUNDLE_NO_PROXY+x}" ] || [ "${BUNDLE_NO_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_3}" ]; then export BUNDLE_NO_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_3}"; else export BUNDLE_NO_PROXY; fi else builtin unset BUNDLE_NO_PROXY 2>/dev/null || command unset BUNDLE_NO_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_3 __CODEX_SNAPSHOT_PROXY_OVERRIDE_3 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_3 __CODEX_SNAPSHOT_PROXY_OVERRIDE_3 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_4}" ]; then   if [ -z "${BUNDLE_SSL_CA_CERT+x}" ] || [ "${BUNDLE_SSL_CA_CERT-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_4}" ]; then export BUNDLE_SSL_CA_CERT="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_4}"; else export BUNDLE_SSL_CA_CERT; fi else builtin unset BUNDLE_SSL_CA_CERT 2>/dev/null || command unset BUNDLE_SSL_CA_CERT; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_4 __CODEX_SNAPSHOT_PROXY_OVERRIDE_4 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_4 __CODEX_SNAPSHOT_PROXY_OVERRIDE_4 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_5}" ]; then   if [ -z "${CARGO_HTTP_CAINFO+x}" ] || [ "${CARGO_HTTP_CAINFO-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_5}" ]; then export CARGO_HTTP_CAINFO="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_5}"; else export CARGO_HTTP_CAINFO; fi else builtin unset CARGO_HTTP_CAINFO 2>/dev/null || command unset CARGO_HTTP_CAINFO; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_5 __CODEX_SNAPSHOT_PROXY_OVERRIDE_5 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_5 __CODEX_SNAPSHOT_PROXY_OVERRIDE_5 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_6}" ]; then   if [ -z "${CODEX_CA_CERTIFICATE+x}" ] || [ "${CODEX_CA_CERTIFICATE-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_6}" ]; then export CODEX_CA_CERTIFICATE="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_6}"; else export CODEX_CA_CERTIFICATE; fi else builtin unset CODEX_CA_CERTIFICATE 2>/dev/null || command unset CODEX_CA_CERTIFICATE; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_6 __CODEX_SNAPSHOT_PROXY_OVERRIDE_6 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_6 __CODEX_SNAPSHOT_PROXY_OVERRIDE_6 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_7}" ]; then   if [ -z "${CODEX_NETWORK_ALLOW_LOCAL_BINDING+x}" ] || [ "${CODEX_NETWORK_ALLOW_LOCAL_BINDING-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_7}" ]; then export CODEX_NETWORK_ALLOW_LOCAL_BINDING="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_7}"; else export CODEX_NETWORK_ALLOW_LOCAL_BINDING; fi else builtin unset CODEX_NETWORK_ALLOW_LOCAL_BINDING 2>/dev/null || command unset CODEX_NETWORK_ALLOW_LOCAL_BINDING; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_7 __CODEX_SNAPSHOT_PROXY_OVERRIDE_7 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_7 __CODEX_SNAPSHOT_PROXY_OVERRIDE_7 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_8}" ]; then   if [ -z "${CODEX_NETWORK_PROXY_ACTIVE+x}" ] || [ "${CODEX_NETWORK_PROXY_ACTIVE-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_8}" ]; then export CODEX_NETWORK_PROXY_ACTIVE="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_8}"; else export CODEX_NETWORK_PROXY_ACTIVE; fi else builtin unset CODEX_NETWORK_PROXY_ACTIVE 2>/dev/null || command unset CODEX_NETWORK_PROXY_ACTIVE; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_8 __CODEX_SNAPSHOT_PROXY_OVERRIDE_8 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_8 __CODEX_SNAPSHOT_PROXY_OVERRIDE_8 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_9}" ]; then   if [ -z "${CODEX_NETWORK_PROXY_ATTRIBUTION+x}" ] || [ "${CODEX_NETWORK_PROXY_ATTRIBUTION-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_9}" ]; then export CODEX_NETWORK_PROXY_ATTRIBUTION="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_9}"; else export CODEX_NETWORK_PROXY_ATTRIBUTION; fi else builtin unset CODEX_NETWORK_PROXY_ATTRIBUTION 2>/dev/null || command unset CODEX_NETWORK_PROXY_ATTRIBUTION; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_9 __CODEX_SNAPSHOT_PROXY_OVERRIDE_9 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_9 __CODEX_SNAPSHOT_PROXY_OVERRIDE_9 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_10}" ]; then   if [ -z "${CODEX_NETWORK_PROXY_BROKERED_CREDENTIALS+x}" ] || [ "${CODEX_NETWORK_PROXY_BROKERED_CREDENTIALS-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_10}" ]; then export CODEX_NETWORK_PROXY_BROKERED_CREDENTIALS="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_10}"; else export CODEX_NETWORK_PROXY_BROKERED_CREDENTIALS; fi else builtin unset CODEX_NETWORK_PROXY_BROKERED_CREDENTIALS 2>/dev/null || command unset CODEX_NETWORK_PROXY_BROKERED_CREDENTIALS; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_10 __CODEX_SNAPSHOT_PROXY_OVERRIDE_10 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_10 __CODEX_SNAPSHOT_PROXY_OVERRIDE_10 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_11}" ]; then   if [ -z "${CODEX_NETWORK_PROXY_CREDENTIAL_BROKER_ACTIVE+x}" ] || [ "${CODEX_NETWORK_PROXY_CREDENTIAL_BROKER_ACTIVE-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_11}" ]; then export CODEX_NETWORK_PROXY_CREDENTIAL_BROKER_ACTIVE="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_11}"; else export CODEX_NETWORK_PROXY_CREDENTIAL_BROKER_ACTIVE; fi else builtin unset CODEX_NETWORK_PROXY_CREDENTIAL_BROKER_ACTIVE 2>/dev/null || command unset CODEX_NETWORK_PROXY_CREDENTIAL_BROKER_ACTIVE; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_11 __CODEX_SNAPSHOT_PROXY_OVERRIDE_11 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_11 __CODEX_SNAPSHOT_PROXY_OVERRIDE_11 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_12}" ]; then   if [ -z "${CURL_CA_BUNDLE+x}" ] || [ "${CURL_CA_BUNDLE-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_12}" ]; then export CURL_CA_BUNDLE="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_12}"; else export CURL_CA_BUNDLE; fi else builtin unset CURL_CA_BUNDLE 2>/dev/null || command unset CURL_CA_BUNDLE; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_12 __CODEX_SNAPSHOT_PROXY_OVERRIDE_12 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_12 __CODEX_SNAPSHOT_PROXY_OVERRIDE_12 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_13}" ]; then   if [ -z "${DOCKER_HTTPS_PROXY+x}" ] || [ "${DOCKER_HTTPS_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_13}" ]; then export DOCKER_HTTPS_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_13}"; else export DOCKER_HTTPS_PROXY; fi else builtin unset DOCKER_HTTPS_PROXY 2>/dev/null || command unset DOCKER_HTTPS_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_13 __CODEX_SNAPSHOT_PROXY_OVERRIDE_13 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_13 __CODEX_SNAPSHOT_PROXY_OVERRIDE_13 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_14}" ]; then   if [ -z "${DOCKER_HTTP_PROXY+x}" ] || [ "${DOCKER_HTTP_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_14}" ]; then export DOCKER_HTTP_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_14}"; else export DOCKER_HTTP_PROXY; fi else builtin unset DOCKER_HTTP_PROXY 2>/dev/null || command unset DOCKER_HTTP_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_14 __CODEX_SNAPSHOT_PROXY_OVERRIDE_14 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_14 __CODEX_SNAPSHOT_PROXY_OVERRIDE_14 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_15}" ]; then   if [ -z "${ELECTRON_GET_USE_PROXY+x}" ] || [ "${ELECTRON_GET_USE_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_15}" ]; then export ELECTRON_GET_USE_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_15}"; else export ELECTRON_GET_USE_PROXY; fi else builtin unset ELECTRON_GET_USE_PROXY 2>/dev/null || command unset ELECTRON_GET_USE_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_15 __CODEX_SNAPSHOT_PROXY_OVERRIDE_15 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_15 __CODEX_SNAPSHOT_PROXY_OVERRIDE_15 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_16}" ]; then   if [ -z "${FTP_PROXY+x}" ] || [ "${FTP_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_16}" ]; then export FTP_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_16}"; else export FTP_PROXY; fi else builtin unset FTP_PROXY 2>/dev/null || command unset FTP_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_16 __CODEX_SNAPSHOT_PROXY_OVERRIDE_16 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_16 __CODEX_SNAPSHOT_PROXY_OVERRIDE_16 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_17}" ]; then   if [ -z "${GIT_SSL_CAINFO+x}" ] || [ "${GIT_SSL_CAINFO-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_17}" ]; then export GIT_SSL_CAINFO="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_17}"; else export GIT_SSL_CAINFO; fi else builtin unset GIT_SSL_CAINFO 2>/dev/null || command unset GIT_SSL_CAINFO; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_17 __CODEX_SNAPSHOT_PROXY_OVERRIDE_17 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_17 __CODEX_SNAPSHOT_PROXY_OVERRIDE_17 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_18}" ]; then   if [ -z "${HTTPS_PROXY+x}" ] || [ "${HTTPS_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_18}" ]; then export HTTPS_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_18}"; else export HTTPS_PROXY; fi else builtin unset HTTPS_PROXY 2>/dev/null || command unset HTTPS_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_18 __CODEX_SNAPSHOT_PROXY_OVERRIDE_18 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_18 __CODEX_SNAPSHOT_PROXY_OVERRIDE_18 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_19}" ]; then   if [ -z "${HTTP_PROXY+x}" ] || [ "${HTTP_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_19}" ]; then export HTTP_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_19}"; else export HTTP_PROXY; fi else builtin unset HTTP_PROXY 2>/dev/null || command unset HTTP_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_19 __CODEX_SNAPSHOT_PROXY_OVERRIDE_19 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_19 __CODEX_SNAPSHOT_PROXY_OVERRIDE_19 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_20}" ]; then   if [ -z "${NODE_EXTRA_CA_CERTS+x}" ] || [ "${NODE_EXTRA_CA_CERTS-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_20}" ]; then export NODE_EXTRA_CA_CERTS="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_20}"; else export NODE_EXTRA_CA_CERTS; fi else builtin unset NODE_EXTRA_CA_CERTS 2>/dev/null || command unset NODE_EXTRA_CA_CERTS; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_20 __CODEX_SNAPSHOT_PROXY_OVERRIDE_20 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_20 __CODEX_SNAPSHOT_PROXY_OVERRIDE_20 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_21}" ]; then   if [ -z "${NODE_USE_ENV_PROXY+x}" ] || [ "${NODE_USE_ENV_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_21}" ]; then export NODE_USE_ENV_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_21}"; else export NODE_USE_ENV_PROXY; fi else builtin unset NODE_USE_ENV_PROXY 2>/dev/null || command unset NODE_USE_ENV_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_21 __CODEX_SNAPSHOT_PROXY_OVERRIDE_21 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_21 __CODEX_SNAPSHOT_PROXY_OVERRIDE_21 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_22}" ]; then   if [ -z "${NO_PROXY+x}" ] || [ "${NO_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_22}" ]; then export NO_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_22}"; else export NO_PROXY; fi else builtin unset NO_PROXY 2>/dev/null || command unset NO_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_22 __CODEX_SNAPSHOT_PROXY_OVERRIDE_22 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_22 __CODEX_SNAPSHOT_PROXY_OVERRIDE_22 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_23}" ]; then   if [ -z "${NPM_CONFIG_CAFILE+x}" ] || [ "${NPM_CONFIG_CAFILE-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_23}" ]; then export NPM_CONFIG_CAFILE="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_23}"; else export NPM_CONFIG_CAFILE; fi else builtin unset NPM_CONFIG_CAFILE 2>/dev/null || command unset NPM_CONFIG_CAFILE; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_23 __CODEX_SNAPSHOT_PROXY_OVERRIDE_23 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_23 __CODEX_SNAPSHOT_PROXY_OVERRIDE_23 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_24}" ]; then   if [ -z "${NPM_CONFIG_HTTPS_PROXY+x}" ] || [ "${NPM_CONFIG_HTTPS_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_24}" ]; then export NPM_CONFIG_HTTPS_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_24}"; else export NPM_CONFIG_HTTPS_PROXY; fi else builtin unset NPM_CONFIG_HTTPS_PROXY 2>/dev/null || command unset NPM_CONFIG_HTTPS_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_24 __CODEX_SNAPSHOT_PROXY_OVERRIDE_24 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_24 __CODEX_SNAPSHOT_PROXY_OVERRIDE_24 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_25}" ]; then   if [ -z "${NPM_CONFIG_HTTP_PROXY+x}" ] || [ "${NPM_CONFIG_HTTP_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_25}" ]; then export NPM_CONFIG_HTTP_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_25}"; else export NPM_CONFIG_HTTP_PROXY; fi else builtin unset NPM_CONFIG_HTTP_PROXY 2>/dev/null || command unset NPM_CONFIG_HTTP_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_25 __CODEX_SNAPSHOT_PROXY_OVERRIDE_25 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_25 __CODEX_SNAPSHOT_PROXY_OVERRIDE_25 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_26}" ]; then   if [ -z "${NPM_CONFIG_NOPROXY+x}" ] || [ "${NPM_CONFIG_NOPROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_26}" ]; then export NPM_CONFIG_NOPROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_26}"; else export NPM_CONFIG_NOPROXY; fi else builtin unset NPM_CONFIG_NOPROXY 2>/dev/null || command unset NPM_CONFIG_NOPROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_26 __CODEX_SNAPSHOT_PROXY_OVERRIDE_26 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_26 __CODEX_SNAPSHOT_PROXY_OVERRIDE_26 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_27}" ]; then   if [ -z "${NPM_CONFIG_PROXY+x}" ] || [ "${NPM_CONFIG_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_27}" ]; then export NPM_CONFIG_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_27}"; else export NPM_CONFIG_PROXY; fi else builtin unset NPM_CONFIG_PROXY 2>/dev/null || command unset NPM_CONFIG_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_27 __CODEX_SNAPSHOT_PROXY_OVERRIDE_27 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_27 __CODEX_SNAPSHOT_PROXY_OVERRIDE_27 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_28}" ]; then   if [ -z "${PIP_CERT+x}" ] || [ "${PIP_CERT-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_28}" ]; then export PIP_CERT="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_28}"; else export PIP_CERT; fi else builtin unset PIP_CERT 2>/dev/null || command unset PIP_CERT; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_28 __CODEX_SNAPSHOT_PROXY_OVERRIDE_28 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_28 __CODEX_SNAPSHOT_PROXY_OVERRIDE_28 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_29}" ]; then   if [ -z "${PIP_PROXY+x}" ] || [ "${PIP_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_29}" ]; then export PIP_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_29}"; else export PIP_PROXY; fi else builtin unset PIP_PROXY 2>/dev/null || command unset PIP_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_29 __CODEX_SNAPSHOT_PROXY_OVERRIDE_29 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_29 __CODEX_SNAPSHOT_PROXY_OVERRIDE_29 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_30}" ]; then   if [ -z "${REQUESTS_CA_BUNDLE+x}" ] || [ "${REQUESTS_CA_BUNDLE-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_30}" ]; then export REQUESTS_CA_BUNDLE="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_30}"; else export REQUESTS_CA_BUNDLE; fi else builtin unset REQUESTS_CA_BUNDLE 2>/dev/null || command unset REQUESTS_CA_BUNDLE; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_30 __CODEX_SNAPSHOT_PROXY_OVERRIDE_30 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_30 __CODEX_SNAPSHOT_PROXY_OVERRIDE_30 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_31}" ]; then   if [ -z "${SSL_CERT_FILE+x}" ] || [ "${SSL_CERT_FILE-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_31}" ]; then export SSL_CERT_FILE="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_31}"; else export SSL_CERT_FILE; fi else builtin unset SSL_CERT_FILE 2>/dev/null || command unset SSL_CERT_FILE; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_31 __CODEX_SNAPSHOT_PROXY_OVERRIDE_31 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_31 __CODEX_SNAPSHOT_PROXY_OVERRIDE_31 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_32}" ]; then   if [ -z "${WSS_PROXY+x}" ] || [ "${WSS_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_32}" ]; then export WSS_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_32}"; else export WSS_PROXY; fi else builtin unset WSS_PROXY 2>/dev/null || command unset WSS_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_32 __CODEX_SNAPSHOT_PROXY_OVERRIDE_32 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_32 __CODEX_SNAPSHOT_PROXY_OVERRIDE_32 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_33}" ]; then   if [ -z "${WS_PROXY+x}" ] || [ "${WS_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_33}" ]; then export WS_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_33}"; else export WS_PROXY; fi else builtin unset WS_PROXY 2>/dev/null || command unset WS_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_33 __CODEX_SNAPSHOT_PROXY_OVERRIDE_33 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_33 __CODEX_SNAPSHOT_PROXY_OVERRIDE_33 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_34}" ]; then   if [ -z "${YARN_HTTPS_PROXY+x}" ] || [ "${YARN_HTTPS_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_34}" ]; then export YARN_HTTPS_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_34}"; else export YARN_HTTPS_PROXY; fi else builtin unset YARN_HTTPS_PROXY 2>/dev/null || command unset YARN_HTTPS_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_34 __CODEX_SNAPSHOT_PROXY_OVERRIDE_34 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_34 __CODEX_SNAPSHOT_PROXY_OVERRIDE_34 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_35}" ]; then   if [ -z "${YARN_HTTP_PROXY+x}" ] || [ "${YARN_HTTP_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_35}" ]; then export YARN_HTTP_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_35}"; else export YARN_HTTP_PROXY; fi else builtin unset YARN_HTTP_PROXY 2>/dev/null || command unset YARN_HTTP_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_35 __CODEX_SNAPSHOT_PROXY_OVERRIDE_35 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_35 __CODEX_SNAPSHOT_PROXY_OVERRIDE_35 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_36}" ]; then   if [ -z "${YARN_NO_PROXY+x}" ] || [ "${YARN_NO_PROXY-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_36}" ]; then export YARN_NO_PROXY="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_36}"; else export YARN_NO_PROXY; fi else builtin unset YARN_NO_PROXY 2>/dev/null || command unset YARN_NO_PROXY; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_36 __CODEX_SNAPSHOT_PROXY_OVERRIDE_36 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_36 __CODEX_SNAPSHOT_PROXY_OVERRIDE_36 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_37}" ]; then   if [ -z "${all_proxy+x}" ] || [ "${all_proxy-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_37}" ]; then export all_proxy="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_37}"; else export all_proxy; fi else builtin unset all_proxy 2>/dev/null || command unset all_proxy; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_37 __CODEX_SNAPSHOT_PROXY_OVERRIDE_37 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_37 __CODEX_SNAPSHOT_PROXY_OVERRIDE_37 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_38}" ]; then   if [ -z "${ftp_proxy+x}" ] || [ "${ftp_proxy-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_38}" ]; then export ftp_proxy="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_38}"; else export ftp_proxy; fi else builtin unset ftp_proxy 2>/dev/null || command unset ftp_proxy; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_38 __CODEX_SNAPSHOT_PROXY_OVERRIDE_38 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_38 __CODEX_SNAPSHOT_PROXY_OVERRIDE_38 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_39}" ]; then   if [ -z "${http_proxy+x}" ] || [ "${http_proxy-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_39}" ]; then export http_proxy="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_39}"; else export http_proxy; fi else builtin unset http_proxy 2>/dev/null || command unset http_proxy; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_39 __CODEX_SNAPSHOT_PROXY_OVERRIDE_39 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_39 __CODEX_SNAPSHOT_PROXY_OVERRIDE_39 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_40}" ]; then   if [ -z "${https_proxy+x}" ] || [ "${https_proxy-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_40}" ]; then export https_proxy="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_40}"; else export https_proxy; fi else builtin unset https_proxy 2>/dev/null || command unset https_proxy; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_40 __CODEX_SNAPSHOT_PROXY_OVERRIDE_40 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_40 __CODEX_SNAPSHOT_PROXY_OVERRIDE_40 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_41}" ]; then   if [ -z "${no_proxy+x}" ] || [ "${no_proxy-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_41}" ]; then export no_proxy="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_41}"; else export no_proxy; fi else builtin unset no_proxy 2>/dev/null || command unset no_proxy; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_41 __CODEX_SNAPSHOT_PROXY_OVERRIDE_41 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_41 __CODEX_SNAPSHOT_PROXY_OVERRIDE_41 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_42}" ]; then   if [ -z "${npm_config_cafile+x}" ] || [ "${npm_config_cafile-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_42}" ]; then export npm_config_cafile="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_42}"; else export npm_config_cafile; fi else builtin unset npm_config_cafile 2>/dev/null || command unset npm_config_cafile; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_42 __CODEX_SNAPSHOT_PROXY_OVERRIDE_42 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_42 __CODEX_SNAPSHOT_PROXY_OVERRIDE_42 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_43}" ]; then   if [ -z "${npm_config_http_proxy+x}" ] || [ "${npm_config_http_proxy-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_43}" ]; then export npm_config_http_proxy="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_43}"; else export npm_config_http_proxy; fi else builtin unset npm_config_http_proxy 2>/dev/null || command unset npm_config_http_proxy; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_43 __CODEX_SNAPSHOT_PROXY_OVERRIDE_43 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_43 __CODEX_SNAPSHOT_PROXY_OVERRIDE_43 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_44}" ]; then   if [ -z "${npm_config_https_proxy+x}" ] || [ "${npm_config_https_proxy-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_44}" ]; then export npm_config_https_proxy="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_44}"; else export npm_config_https_proxy; fi else builtin unset npm_config_https_proxy 2>/dev/null || command unset npm_config_https_proxy; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_44 __CODEX_SNAPSHOT_PROXY_OVERRIDE_44 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_44 __CODEX_SNAPSHOT_PROXY_OVERRIDE_44 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_45}" ]; then   if [ -z "${npm_config_noproxy+x}" ] || [ "${npm_config_noproxy-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_45}" ]; then export npm_config_noproxy="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_45}"; else export npm_config_noproxy; fi else builtin unset npm_config_noproxy 2>/dev/null || command unset npm_config_noproxy; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_45 __CODEX_SNAPSHOT_PROXY_OVERRIDE_45 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_45 __CODEX_SNAPSHOT_PROXY_OVERRIDE_45 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_46}" ]; then   if [ -z "${npm_config_proxy+x}" ] || [ "${npm_config_proxy-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_46}" ]; then export npm_config_proxy="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_46}"; else export npm_config_proxy; fi else builtin unset npm_config_proxy 2>/dev/null || command unset npm_config_proxy; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_46 __CODEX_SNAPSHOT_PROXY_OVERRIDE_46 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_46 __CODEX_SNAPSHOT_PROXY_OVERRIDE_46 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_47}" ]; then   if [ -z "${ws_proxy+x}" ] || [ "${ws_proxy-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_47}" ]; then export ws_proxy="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_47}"; else export ws_proxy; fi else builtin unset ws_proxy 2>/dev/null || command unset ws_proxy; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_47 __CODEX_SNAPSHOT_PROXY_OVERRIDE_47 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_47 __CODEX_SNAPSHOT_PROXY_OVERRIDE_47 if [ -n "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_48}" ]; then   if [ -z "${wss_proxy+x}" ] || [ "${wss_proxy-}" != "${__CODEX_SNAPSHOT_PROXY_OVERRIDE_48}" ]; then export wss_proxy="${__CODEX_SNAPSHOT_PROXY_OVERRIDE_48}"; else export wss_proxy; fi else builtin unset wss_proxy 2>/dev/null || command unset wss_proxy; fi builtin unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_48 __CODEX_SNAPSHOT_PROXY_OVERRIDE_48 2>/dev/null || command unset __CODEX_SNAPSHOT_PROXY_OVERRIDE_SET_48 __CODEX_SNAPSHOT_PROXY_OVERRIDE_48 fi if [ -n "${PATH:-}" ]; then export PATH='/home/lucho/.codex/packages/app-server-daemon/releases/0.179.0-x86_64-unknown-linux-musl/codex-path':"$PATH"; else export PATH='/home/lucho/.codex/packages/app-server-daemon/releases/0.179.0-x86_64-unknown-linux-musl/codex-path'; fi  exec '/usr/bin/zsh' -c 'work=/tmp/tlf-foundation.HyAwsuDr ps -eo pid,ppid,cmd | grep -e '"'"'tools/benchmark'"'"' | head -9; godot --help | grep -Ei '"'"'focus|mouse|offscreen|window mode|position|minimiz|always-on|audio-driver'"'"'; tail -3 "$work/baseline.log"'
          2       1 /usr/bin/zsh -c work=/tmp/tlf-foundation.HyAwsuDr ps -eo pid,ppid,cmd | grep -e 'tools/benchmark' | head -9; godot --help | grep -Ei 'focus|mouse|offscreen|window mode|position|minimiz|always-on|audio-driver'; tail -3 "$work/baseline.log"
          4       2 grep -e tools/benchmark
      --audio-driver <driver>            R  Audio driver ["PulseAudio", "ALSA", "Dummy"].
      --headless                         R  Enable headless mode (--display-driver headless --audio-driver Dummy). Useful for servers and with --script.
      -t, --always-on-top                R  Request an always-on-top window.
      --position <X>,<Y>                 R  Request window position.
    [benchmark] arrival/powered/path/low: 200.2 FPS, p99 7.32 ms
    [benchmark] arrival/powered/forest/low: 211.4 FPS, p99 6.73 ms
    [benchmark] main/dark/lamp_desk/low: 318.4 FPS, p99 5.43 ms
    ✓ • 126ms

## Activity

    $ pkill -TERM -f '^([^ ]*/)?godot --path \. -s res://tools/benchmark_perf.gd -- .*--out=/tmp/tlf-foundation.HyAwsuDr/reports/fixed-1.json'
    ✗ (1) • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        ls -al "$work/reports"; tail -7 "$work/baseline.log"; date -u; grep -n -E 'close|paused|Input' scripts/scene_transition.gd
    total 4
    drwxrwxr-x  2 lucho lucho   60 Dec 19 00:04 .
    drwx------ 17 lucho lucho 1420 Dec 19 00:04 ..
    -rw-rw-r--  1 lucho lucho 1309 Dec 19 00:05 fixed-1.log
    [benchmark] main/dark/lamp/low: 326.0 FPS, p99 4.59 ms
    [benchmark] main/dark/flashlight/low: 243.9 FPS, p99 5.83 ms
    [benchmark] main/dark/chapter_hall/low: 342.2 FPS, p99 4.42 ms
    [benchmark] main/dark/chapter_kitchen/low: 325.7 FPS, p99 4.54 ms
    [benchmark] main/dark/chapter_study/low: 340.6 FPS, p99 4.40 ms
    [benchmark] main/dark/chapter_service/low: 361.2 FPS, p99 4.25 ms
    [benchmark] main/powered/lamp_desk/low: 190.8 FPS, p99 7.34 ms
    Sat Dec 19 03:05:35 UTC 2026
    12:    get_tree().root.close_requested.connect(quit_game)
    ✓ • 0ms

## Activity

    $ ps -eo pid,ppid,comm,args | grep -F -- '--out=/tmp/tlf-foundation.HyAwsuDr/reports/' | cut -c 1-275
     426561  426555 godot           godot --path /home/lucho/projects/luuchorocha/the-last-frequency -s res://tools/benchmark_perf.gd -- --size=1280x720 --presets=low,medium,high --warmup=30 --samples=600 --seed=317 --out=/tmp/tlf-foundation.HyAwsuDr/reports/fixed-1.json
     427412  215067 zsh             /usr/bin/zsh -c ps -eo pid,ppid,comm,args | grep -F -- '--out=/tmp/tlf-foundation.HyAwsuDr/reports/' | cut -c 1-275
     427414  427412 grep            grep -F -- --out=/tmp/tlf-foundation.HyAwsuDr/reports/
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr; export XDG_DATA_HOME="$work/graphics-data"; tools/benchmark.sh "$work/reports" >"$work/baseline.log" 2>&1; result=$?; tail -8 "$work/baseline.log"; exit $result
    [benchmark] main/powered/lamp_desk/low: 190.8 FPS, p99 7.34 ms
    [benchmark] main/powered/window/low: 170.1 FPS, p99 7.81 ms
    [benchmark] main/powered/corridor/low: 154.2 FPS, p99 8.51 ms
    [benchmark] main/powered/moon/low: 162.7 FPS, p99 7.70 ms
    ERROR: Window size changed during measurement
       at: push_error (core/variant/variant_utility.cpp:1024)
       GDScript backtrace (most recent call first):
           [0] _benchmark_variant (res://tools/benchmark_perf.gd:189)
    ✗ (1) • 1m 05s

## Activity

    $ kill -TERM 426561
    zsh:kill:1: kill 426561 failed: no such process
    ✗ (1) • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        command -v Xvfb xvfb-run weston Xephyr gamescope Xwayland cage; godot --help | grep -i 'display-driver'; ls /usr/bin | grep -E 'wayland|headless|xvfb|sway|weston|kwin_wayland|Xorg|xauth|labwc'
    /usr/bin/Xwayland
      --display-driver <driver>          R  Display driver (and rendering driver) ["x11" ("vulkan", "opengl3", "opengl3_es", "dummy"), "wayland" ("vulkan", "opengl3", "opengl3_es", "dummy"), "headless" ("dummy")].
      --headless                         R  Enable headless mode (--display-driver headless --audio-driver Dummy). Useful for servers and with --script.
    Xwayland
    eglgears_wayland
    eglgears_wayland.x86_64-linux-gnu
    egltri_wayland
    egltri_wayland.x86_64-linux-gnu
    es2gears_wayland
    es2gears_wayland.x86_64-linux-gnu
    kwin_wayland
    kwin_wayland_wrapper
    startplasma-wayland
    wayland-info
    xauth
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        QT_QPA_PLATFORM=offscreen kwin_wayland --help 2>&1 | head -80; command -v dbus-run-session; head -14 "$work/runner/import.log"; ls -la "$work/reports"
    Failed to gain real time thread priority (See CAP_SYS_NICE in the capabilities(7) man page). error: Operation not permitted
    Uso: kwin_wayland [opciones] [/path/to/application...]
    KDE window manager
    
    Opciones:
      --lock                                       Disable configuration options
      --crashes <n>                                Indicate that KWin has recently
                                                   crashed n times
      -h, --help                                   Displays help on commandline
                                                   options.
      --help-all                                   Displays help, including generic
                                                   Qt options.
      -v, --version                                Muestra la información de
                                                   versión.
      --author                                     Muestra información sobre el
                                                   autor.
      --license                                    Muestra información sobre la
                                                   licencia.
      --desktopfile <nombre de archivo>            El nombre de archivo base de la
                                                   entrada de escritorio para esta
                                                   aplicación.
      --xwayland                                   Start a rootless Xwayland
                                                   server.
      -s, --socket <socket>                        Name of the Wayland socket to
                                                   listen on. If not set "wayland-0"
                                                   is used.
      --wayland-fd <wayland-fd>                    Wayland socket to use for
                                                   incoming connections. This can be
                                                   combined with --socket to name
                                                   the socket
      --xwayland-fd <xwayland-fds>                 XWayland socket to use for
                                                   Xwayland's incoming connections.
                                                   This can be set multiple times
      --xwayland-display <xwayland-display>        Name of the xwayland display
                                                   that has been pre-set up
      --xwayland-xauthority <xwayland-xauthority>  Name of the xauthority file
      --replace                                    Exits this instance so it can be
                                                   restarted by
                                                   kwin_wayland_wrapper.
      --x11-display <display>                      The X11 Display to use in
                                                   windowed mode on platform X11.
      --wayland-display <display>                  The Wayland Display to use in
                                                   windowed mode on platform
                                                   Wayland.
      --virtual                                    Render to a virtual framebuffer.
      --width <width>                              The width for windowed mode.
                                                   Default width is 1024.
      --height <height>                            The height for windowed mode.
                                                   Default height is 768.
      --scale <scale>                              The scale for windowed mode.
                                                   Default value is 1.
      --output-count <count>                       The number of windows to open as
                                                   outputs in windowed mode. Default
                                                   value is 1
      --drm                                        Render through drm node.
      --locale1                                    Extract locale information from
                                                   locale1 rather than the user's
                                                   configuration
      --fullscreen <fullscreen>                    Whether or not to make windowed
                                                   mode fullscreen
      --inputmethod <path/to/imserver>             Input method that KWin starts.
      --lockQThreadStorage: entry 1 destroyed before end of thread 0x5983181a7dc0
    QThreadStorage: entry 0 destroyed before end of thread 0x5983181a7dc0
    screen                                 Starts the session in locked
                                                   mode.
      --no-lockscreen                              Starts the session without lock
                                                   screen support.
      --no-global-shortcuts                        Starts the session without
                                                   global shortcuts support.
      --no-kactivities                             Disable KActivities integration.
      --exit-with-session </path/to/session>       Exit after the session
                                                   application, which is started by
                                                   KWin, closed.
    
    Argumentos:
      applications                                 Applications to start once
                                                   Wayland and Xwayland server are
                                                   started
    /usr/bin/dbus-run-session
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    ERROR: Condition "_sock == -1" is true. Returning: FAILED
       at: _inet_open (drivers/unix/net_socket_unix.cpp:288)
    While attempting to print an error, another error was printed:
    ERROR: Condition "p_image.is_null()" is true.
       at: add_image (scene/gui/rich_text_label.cpp:4565)
    ERROR: Condition "err != OK" is true. Returning: ERR_CANT_CREATE
       at: listen (core/io/tcp_server.cpp:56)
    While attempting to print an error, another error was printed:
    ERROR: Condition "p_image.is_null()" is true.
       at: add_image (scene/gui/rich_text_label.cpp:4565)
    [   0% ] first_scan_filesystem | Started Inicialización del proyecto (5 steps)
    [   0% ] first_scan_filesystem | Escaneando la estructura del archivo...
    total 4
    drwxrwxr-x  2 lucho lucho   60 Dec 19 00:04 .
    drwx------ 17 lucho lucho 1420 Dec 19 00:04 ..
    -rw-rw-r--  1 lucho lucho 1707 Dec 19 00:05 fixed-1.log
    ✓ • 75ms

## Assistant

The screenshot comparison caught a pause menu over some powered-room views. A window resize also invalidated the first long benchmark. I’ll keep game input out of both tools and rerun them on an isolated virtual display using the AMD GPU, so they won’t take over your mouse.

## Activity

    file changes: Completed · 4 changes
    Update { move_path: None }: /home/lucho/projects/luuchorocha/the-last-frequency/scripts/player/player_controller.gd
    @@ -33,3 +33,4 @@
     	_apply_body_dimensions()
    -	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    +	if can_process():
    +		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
     
    Update { move_path: None }: /home/lucho/projects/luuchorocha/the-last-frequency/tools/benchmark_perf.gd
    @@ -139,2 +139,3 @@
     	storm.rain_seed = options.storm_seed
    +	GraphicsPoses.prepare_scene(scene, root)
     	root.add_child(scene)
    @@ -145,6 +146,2 @@
     	var chapter := scene.get_node("ChapterOne")
    -	# Keep controls, camera motion, recovery, hints and HUD out of fixed views.
    -	player.process_mode = Node.PROCESS_MODE_DISABLED
    -	player.get_node("UI").hide()
    -	chapter.process_mode = Node.PROCESS_MODE_DISABLED
     	chapter._set_scene_lighting(state == "powered")
    Update { move_path: None }: /home/lucho/projects/luuchorocha/the-last-frequency/tools/capture_graphics.gd
    @@ -46,3 +46,2 @@
     	DisplayServer.window_set_size(Vector2i(width, height))
    -	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
     	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
    @@ -55,2 +54,3 @@
     	main = packed.instantiate()
    +	GRAPHICS_POSES.prepare_scene(main, root)
     	root.add_child(main)
    @@ -82,5 +82,2 @@
     	player = main.get_node_or_null("Player") as CharacterBody3D
    -	var hud := main.get_node_or_null("Player/UI") as CanvasLayer
    -	if hud != null:
    -		hud.visible = false
     	if player == null:
    @@ -89,3 +86,2 @@
     		return
    -	player.set_physics_process(false)
     	camera = player.get_node_or_null("CameraPivot/Camera3D") as Camera3D
    Update { move_path: None }: /home/lucho/projects/luuchorocha/the-last-frequency/tools/graphics_poses.gd
    @@ -3,2 +3,12 @@
     
    +## Before adding the scene, keep gameplay, input and pause overlays out of
    +## the measurement. The storm is a sibling and can still run independently.
    +static func prepare_scene(scene: Node, window: Window) -> void:
    +	window.gui_disable_input = true
    +	scene.get_node("Player").process_mode = Node.PROCESS_MODE_DISABLED
    +	scene.get_node("Player/UI").hide()
    +	scene.get_node("ChapterOne").process_mode = Node.PROCESS_MODE_DISABLED
    +	scene.get_node("PauseMenu").process_mode = Node.PROCESS_MODE_DISABLED
    +	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    +
     const POSES := {

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        export XDG_DATA_HOME="$work/check-data"
        godot --headless --path . --fixed-fps 60 -s res://tests/benchmark_check.gd >"$work/bench-head.log" 2>&1; head "$work/bench-head.log"
        cat > "$work/screen" <<'SH'
        #!/bin/bash
        set -eu
        base=$(dirname "$0")
        unset DISPLAY WAYLAND_DISPLAY
        export XDG_RUNTIME_DIR=$(mktemp -d "$base/screen-XXXXXXXX")
        export XDG_CONFIG_HOME="$base/config" XDG_DATA_HOME="$base/userdata"
        export QT_QPA_PLATFORM=offscreen
        export TLF_PROJECT="$PWD"
        exec dbus-run-session -- kwin_wayland --virtual --width 1920 --height 1080 --socket wayland-tlf --no-lockscreen --no-global-shortcuts --no-kactivities --exit-with-session "$base/$1"
        SH
        cat > "$work/vgodot" <<'SH'
        #!/bin/bash
        exec godot --display-driver wayland --audio-driver Dummy "$@"
        SH
        cat > "$work/verify" <<'SH'
        #!/bin/bash
        set -eu
        base=$(dirname "$0")
        cd "$TLF_PROJECT"
        "$base/vgodot" --path . --resolution 1280x720 --fixed-fps 60 -s res://tools/capture_graphics.gd -- --out="$base/new-mainlit" --powered --presets=low,medium,high >"$base/new-mainlit.log" 2>&1
        "$base/vgodot" --path . -s res://tools/benchmark_perf.gd -- --out="$base/new-smoke.json" --presets=medium --warmup=3 --samples=5 --set=positional_shadow_atlas_size=1024 --no=glow --scale=0.75 >"$base/new-smoke.log" 2>&1
        SH
        chmod +x "$work/screen" "$work/vgodot" "$work/verify"; git diff --check
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [benchmark] PASS
    ✓ • 459ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        tail -10 "$work/virtual.log"; head -10 "$work/new-mainlit.log"; tail -2 "$work/new-mainlit.log"; git diff --check; df -h /tmp
    
    (/usr/libexec/xdg-desktop-portal:427594): xdg-desktop-portal-WARNING **: 00:06:34.731: Failed to create email proxy: Error calling StartServiceByName for org.freedesktop.impl.portal.desktop.gtk: Process org.freedesktop.impl.portal.desktop.gtk exited with status 1
    dbus-daemon[427590]: [session uid=1000 pid=427590 pidfd=5] Activating service name='org.freedesktop.secrets' requested by ':1.1' (uid=1000 pid=427594 comm="/usr/libexec/xdg-desktop-portal" label="unconfined")
    GNOME_KEYRING_CONTROL=/run/user/1000/keyring
    dbus-daemon[427590]: [session uid=1000 pid=427590 pidfd=5] Successfully activated service 'org.freedesktop.portal.Desktop'
    kwin_screencast: Failed to connect PipeWire context
    qt.qpa.services: Failed to register with host portal QDBusError("org.freedesktop.portal.Error.Failed", "Could not register app ID: Unable to open /proc/427591/root")
    qt.qpa.services: Failed to register with host portal QDBusError("org.freedesktop.portal.Error.Failed", "Could not register app ID: Unable to open /proc/427591/root")
    dbus-daemon[427590]: [session uid=1000 pid=427590 pidfd=5] Activating service name='org.a11y.Bus' requested by ':1.11' (uid=1000 pid=427681 comm="godot --display-driver wayland --audio-driver Dumm" label="unconfined")
    dbus-daemon[427590]: [session uid=1000 pid=427590 pidfd=5] Successfully activated service 'org.a11y.Bus'
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    Vulkan 1.4.354 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics (RADV RENOIR)
    
    [capture] adapter: AMD Radeon Graphics (RADV RENOIR) | renderer: forward_plus
    [capture] low/lamp_desk -> /tmp/tlf-foundation.HyAwsuDr/new-mainlit/low_lamp_desk_off.png  mean=0.434 p05=0.248 p95=0.627  (1280x720)
    [capture] low/lamp_desk -> /tmp/tlf-foundation.HyAwsuDr/new-mainlit/low_lamp_desk_on.png  mean=0.438 p05=0.249 p95=0.636  (1280x720)
    [capture] low/window -> /tmp/tlf-foundation.HyAwsuDr/new-mainlit/low_window_off.png  mean=0.389 p05=0.160 p95=0.538  (1280x720)
    [capture] low/window -> /tmp/tlf-foundation.HyAwsuDr/new-mainlit/low_window_on.png  mean=0.394 p05=0.162 p95=0.546  (1280x720)
    [capture] low/corridor -> /tmp/tlf-foundation.HyAwsuDr/new-mainlit/low_corridor_off.png  mean=0.364 p05=0.101 p95=0.551  (1280x720)
    [capture] low/corridor -> /tmp/tlf-foundation.HyAwsuDr/new-mainlit/low_corridor_on.png  mean=0.368 p05=0.101 p95=0.552  (1280x720)
    [capture] low/moon -> /tmp/tlf-foundation.HyAwsuDr/new-mainlit/low_moon_off.png  mean=0.406 p05=0.073 p95=0.632  (1280x720)
    [capture] low/moon -> /tmp/tlf-foundation.HyAwsuDr/new-mainlit/low_moon_on.png  mean=0.410 p05=0.072 p95=0.637  (1280x720)
    Filesystem      Size  Used Avail Use% Mounted on
    tmpfs            16G  3.6G   12G  24% /tmp
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        head -4 "$work/new-mainlit.log"; tail -3 "$work/new-mainlit.log"; cat tests/benchmark_check.gd | tail -36; git status --short --branch | head -20; rg 'var .*seed|randomize|rand' scripts/world/{arrival,room}.gd
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    Vulkan 1.4.354 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics (RADV RENOIR)
    
    [capture] adapter: AMD Radeon Graphics (RADV RENOIR) | renderer: forward_plus
    [capture] low/chapter_kitchen -> /tmp/tlf-foundation.HyAwsuDr/new-mainlit/low_chapter_kitchen_on.png  mean=0.454 p05=0.169 p95=0.679  (1280x720)
    [capture] low/chapter_study -> /tmp/tlf-foundation.HyAwsuDr/new-mainlit/low_chapter_study_off.png  mean=0.398 p05=0.181 p95=0.682  (1280x720)
    [capture] low/chapter_study -> /tmp/tlf-foundation.HyAwsuDr/new-mainlit/low_chapter_study_on.png  mean=0.403 p05=0.196 p95=0.684  (1280x720)
        _check(graphics.profile.positional_shadow_atlas_size == 1024 and not graphics.profile.glow,
                "Overrides lost from profile")
        var applied := _readback(scene)
        _check(applied.positional_shadow_atlas_size == 1024 and not applied.glow,
                "Viewport or newly added environment missed the override")
        var timings := _new_samples()
        for i in range(600, 0, -1):
            timings.frame_times_ms.append(float(i))
        var summary := _summarize(timings)
        _check(summary.sample_count == 600 and summary.p95_frame_time_ms == 570.0 and
                summary.p99_frame_time_ms == 594.0, "Incorrect percentile for a release run")
        settings.set_quality("high")
        applied = _readback(scene)
        _check(applied.positional_shadow_atlas_size == 1024 and not applied.glow and applied.volumetric_fog,
                "Preset change lost overrides or retained old preset values")
        settings.set_quality("medium")
        graphics.set_profile_overrides({"reflection_probe": false, "shadows": false,
                "rain_streaks": 100, "grain_strength": 0.0, "vignette_strength": 0.0})
        var overlay := scene.get_node("PostFX/Overlay") as ColorRect
        var moon := scene.get_node("LightingRig/Moonlight") as DirectionalLight3D
        applied = _readback(scene)
        _check(not applied.reflection_probe and not moon.shadow_enabled and not overlay.visible and
                applied.rain_streaks == 100, "Existing scene ignored temporary graphics settings")
        graphics.set_profile_overrides({})
        settings.reload()
        applied = _readback(scene)
        _check(applied.positional_shadow_atlas_size == 2048 and applied.glow and applied.reflection_probe
                and moon.shadow_enabled and overlay.visible and applied.rain_streaks == 5200,
                "Ordinary Medium settings changed after the run")
        if not await AudioTeardown.drain(self, scene):
            failures.append("Audio did not finish")
        for failure in failures:
            push_error(failure)
        if failures.is_empty():
            print("[benchmark] PASS")
        quit(0 if failures.is_empty() else 1)
    ## main...origin/main [ahead 1]
     M README.md
     M docs/CHAPTER1_PROGRESS.md
     M scenes/interactables/photo_view.tscn
     M scripts/graphics/graphics.gd
     M scripts/player/player_controller.gd
     M scripts/settings.gd
     M scripts/world/chapter_one.gd
     M scripts/world/storm.gd
     M tests/phase1_check.gd
     M tests/ux_regressions_check.gd
     M tools/benchmark_perf.gd
     M tools/capture_graphics.gd
     M tools/graphics_poses.gd
    ?? .github/workflows/game-checks.yml
    ?? docs/EPISODE_1_ROADMAP.md
    ?? scripts/interactables/photo_view.gd
    ?? scripts/interactables/photo_view.gd.uid
    ?? scripts/interactables/radio_tuner.gd
    ?? scripts/interactables/radio_tuner.gd.uid
    scripts/world/arrival.gd:        var x := rng.randf_range(-36,36)
    scripts/world/arrival.gd:        var z := rng.randf_range(-26,43)
    scripts/world/arrival.gd:            trees.append(Vector3(side*rng.randf_range(7.8,10.3),0,1.2+i*2.3+rng.randf_range(-.65,.65)))
    scripts/world/arrival.gd:        var height := rng.randf_range(6.5,13)
    scripts/world/arrival.gd:        var width := rng.randf_range(.72,1.08)
    scripts/world/arrival.gd:        crown_transforms.append(Transform3D(Basis(Vector3.UP,rng.randf_range(0,TAU)).scaled(scale),origin))
    scripts/world/arrival.gd:            var reach := radius*rng.randf_range(.76,1.14)
    scripts/world/arrival.gd:            var tip := radial*reach + Vector3.UP*(level+rng.randf_range(-.045,.045))
    scripts/world/arrival.gd:        var p := Vector3(rng.randf_range(-10,10),0,rng.randf_range(3,20))
    scripts/world/arrival.gd:        var radius := rng.randf_range(.25,.94)
    scripts/world/arrival.gd:        var scale := Vector3(radius,radius*rng.randf_range(.55,1.3),radius*.85)
    scripts/world/arrival.gd:        var p := Vector3(Layout.DOOR+(-1 if i%2 else 1)*rng.randf_range(.98,1.45),0,rng.randf_range(5,17))
    scripts/world/arrival.gd:        var radius := rng.randf_range(.04,.16)
    scripts/world/arrival.gd:        var p := Vector3(rng.randf_range(-6.5,6.5),0,rng.randf_range(2.5,17.5))
    scripts/world/arrival.gd:        var size := rng.randf_range(.05,.22)
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        cat > "$work/baseline" <<'SH'
        #!/bin/bash
        set -eu
        base=$(dirname "$0")
        cd "$TLF_PROJECT"
        export GODOT="$base/vgodot"
        tools/benchmark.sh "$base/final-reports" >"$base/measure.log" 2>&1
        SH
        chmod +x "$work/baseline"
        cat "$work/new-mainlit.log" | tail -2
        ls "$work/new-smoke.log" 2>/dev/null || true; git diff -- tests/ux_regressions_check.gd
    [capture] medium/moon -> /tmp/tlf-foundation.HyAwsuDr/new-mainlit/medium_moon_on.png  mean=0.370 p05=0.069 p95=0.617  (1280x720)
    [capture] medium/lamp -> /tmp/tlf-foundation.HyAwsuDr/new-mainlit/medium_lamp_off.png  mean=0.509 p05=0.217 p95=0.770  (1280x720)
    diff --git a/tests/ux_regressions_check.gd b/tests/ux_regressions_check.gd
    index 20ae146..6dce851 100644
    --- a/tests/ux_regressions_check.gd
    +++ b/tests/ux_regressions_check.gd
    @@ -66,8 +66,16 @@ func _initialize() -> void:
             errors.append("mouse was not recaptured on resume")
         if pause.has_node("Panel/Background") or not pause.get_node("Panel/Dim").material is ShaderMaterial:
             errors.append("pause must overlay the gameplay")
    -    for key in ["power_restored", "research_note_read", "correct_frequency_found", "photographs_examined", "hidden_access_revealed"]:
    -        chapter.flags[key] = true
    +    # Reach the ending through the same state transitions as the props.
    +    var run = chapter.state
    +    run.take_fuse()
    +    run.restore_power()
    +    run.hear_warning()
    +    run.read_notebook()
    +    run.receive_call(chapter.CHAPTER_TRANSMISSION)
    +    run.inspect_photo(true)
    +    run.move_frame()
    +    run.press_button()
         chapter.handle_prop("chapter_completed", "", "")
         await process_frame
         _press_escape()
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        cat scripts/graphics/graphics.gd; cat scripts/world/chapter_sequences.gd|head -55; cat "$work/new-mainlit.log" | tail -2; ls .github/workflows; rg -n -i 'film|shader|can_process' tests/graphics_check.gd | head -7
    extends Node
    ## Applies rendering preferences from Settings. Owns the root viewport's 3D
    ## scaling, antialiasing and shadow atlas; the brightness and quality switches
    ## of WorldEnvironment nodes; registered reflection probes; and registered
    ## post-process layers. Scenes register optional features via groups, so this
    ## controller never needs fixed scene paths.
    
    signal profile_applied
    
    const QualityProfiles = preload("res://scripts/graphics/quality_profiles.gd")
    const PROBE_GROUP := &"graphics_reflection_probe"
    const POST_FX_GROUP := &"graphics_post_fx"
    const QUALITY_LIGHT_GROUP := &"graphics_quality_light"
    
    var profile: Dictionary = {}
    var _profile_overrides: Dictionary = {}
    
    func _ready() -> void:
        process_mode = Node.PROCESS_MODE_ALWAYS
        Settings.changed.connect(_on_settings_changed)
        get_tree().node_added.connect(_on_node_added)
        apply()
    
    func _on_settings_changed() -> void:
        apply()
    
    func _on_node_added(node: Node) -> void:
        apply_to_node(node)
    
    ## Temporary benchmark values never enter Settings or the saved preferences.
    ## Passing an empty dictionary restores the currently selected preset.
    func set_profile_overrides(values: Dictionary) -> void:
        _profile_overrides = values.duplicate()
        apply()
    
    ## Reapplies everything after a scene changed or a registered feature became
    ## ready. Cheap enough to call from scene _ready() methods.
    func apply() -> void:
        profile = QualityProfiles.get_profile(Settings.quality)
        profile.merge(_profile_overrides, true)
        _apply_viewport()
        for node in get_tree().root.find_children("*", "WorldEnvironment", true, false):
            _apply_environment((node as WorldEnvironment).environment)
        for node in get_tree().get_nodes_in_group(PROBE_GROUP):
            _apply_reflection_probe(node as ReflectionProbe)
        for node in get_tree().get_nodes_in_group(POST_FX_GROUP):
            _apply_post_fx(node)
        for node in get_tree().get_nodes_in_group(QUALITY_LIGHT_GROUP):
            _apply_light(node as Light3D)
        profile_applied.emit()
    
    ## Applies this controller's ownership to one node. Also called by feature
    ## scripts when they finish _ready() and join their group.
    func apply_to_node(node: Node) -> void:
        if node == null or not is_instance_valid(node) or not node.is_inside_tree():
            return
        if not (node is WorldEnvironment or node is Light3D or node is ReflectionProbe or node is CanvasLayer):
            return
        if node is WorldEnvironment:
            _apply_environment((node as WorldEnvironment).environment)
        if node.is_in_group(PROBE_GROUP) and node is ReflectionProbe:
            _apply_reflection_probe(node as ReflectionProbe)
        if node.is_in_group(POST_FX_GROUP):
            _apply_post_fx(node)
        if node.is_in_group(QUALITY_LIGHT_GROUP) and node is Light3D:
            _apply_light(node as Light3D)
    
    func _apply_viewport() -> void:
        var win := get_window()
        win.scaling_3d_scale = Settings.render_scale
        win.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if Settings.render_scale < 0.999 else Viewport.SCALING_3D_MODE_BILINEAR
        win.msaa_3d = int(profile["msaa_3d"]) as Viewport.MSAA
        win.screen_space_aa = int(profile["screen_space_aa"]) as Viewport.ScreenSpaceAA
        win.use_taa = false
        win.use_debanding = true
        win.anisotropic_filtering_level = int(profile["anisotropic_filtering_level"]) as Viewport.AnisotropicFiltering
        win.positional_shadow_atlas_size = int(profile["positional_shadow_atlas_size"])
        RenderingServer.directional_shadow_atlas_set_size(int(profile["directional_shadow_size"]), false)
        RenderingServer.directional_soft_shadow_filter_set_quality(int(profile["shadow_filter_quality"]))
        RenderingServer.positional_soft_shadow_filter_set_quality(int(profile["shadow_filter_quality"]))
    
    func _apply_environment(env: Environment) -> void:
        if env == null:
            return
        # Brightness is the user's final world-display control. Quality toggles
        # capabilities without rewriting the authored look (colours, densities,
        # exposure, radii and intensities).
        env.adjustment_enabled = true
        env.adjustment_brightness = Settings.brightness
        env.ssao_enabled = bool(profile["ssao"])
        RenderingServer.environment_set_ssao_quality(int(profile["ssao_quality"]), true, 0.5, 2, 50.0, 300.0)
        env.glow_enabled = bool(profile["glow"])
        RenderingServer.environment_glow_set_use_bicubic_upscale(Settings.quality == QualityProfiles.HIGH)
        env.volumetric_fog_enabled = bool(profile["volumetric_fog"])
        RenderingServer.environment_set_volumetric_fog_volume_size(int(profile["volumetric_fog_size"]), 64)
    
    func _apply_reflection_probe(probe: ReflectionProbe) -> void:
        if probe == null:
            return
        probe.visible = bool(profile["reflection_probe"])
        probe.enable_shadows = bool(profile["reflection_probe_shadows"])
    
    func _apply_post_fx(node: Node) -> void:
        if node.has_method("apply_quality_profile"):
            node.call("apply_quality_profile", profile)
    
    func _apply_light(light: Light3D) -> void:
        if light == null:
            return
        # Keep authored base values so repeated preset changes never compound.
        if not light.has_meta("_graphics_base_light_size"):
            light.set_meta("_graphics_base_light_size", light.light_size)
            light.set_meta("_graphics_base_shadow_blur", light.shadow_blur)
            light.set_meta("_graphics_base_shadow_enabled", light.shadow_enabled)
        var softness := float(profile["shadow_softness"])
        light.light_size = float(light.get_meta("_graphics_base_light_size")) * softness
        light.shadow_blur = float(light.get_meta("_graphics_base_shadow_blur")) * softness
        light.shadow_enabled = bool(profile["shadows"]) and bool(light.get_meta("_graphics_base_shadow_enabled", light.shadow_enabled))
        if light is OmniLight3D:
            (light as OmniLight3D).omni_shadow_mode = int(profile["omni_shadow_mode"]) as OmniLight3D.ShadowMode
        if light.has_method("apply_quality_profile"):
            light.call("apply_quality_profile", profile)
    extends Node
    ## World animations run on the chapter clock and pause with the scene.
    const HouseBuilder = preload("res://scripts/world/house_builder.gd")
    const Interactions = preload("res://scripts/player/interaction_controller.gd")
    
    var house: HouseBuilder.Handles
    var interactions: Interactions
    var reveal: Camera3D
    var reveal_tween: Tween
    
    func _init(handles: HouseBuilder.Handles, controller: Interactions) -> void:
        house = handles
        interactions = controller
    
    func reveal_hidden_access() -> void:
        if is_instance_valid(house.hidden_button_body):
            house.hidden_button_body.collision_layer=0
            house.hidden_button_body.collision_mask=0
            house.hidden_button_body.queue_free()
            house.hidden_button_body=null
            house.hidden_button_collision=null
        if not is_instance_valid(house.hidden_panel_body):
            house.hidden_panel_body=null
            return
        # Keep a stationary barrier until the sliding leaf clears the opening.
        var gate := StaticBody3D.new()
        gate.position = house.hidden_panel_body.position
        add_child(gate)
        house.hidden_panel_body.get_node("CollisionShape3D").reparent(gate)
        var panel_to_move := house.hidden_panel_body
        house.hidden_panel_body=null
        var open_position := panel_to_move.position + Vector3(0, 0, -1.45)
        var tween := create_tween()
        tween.tween_property(panel_to_move, "position", open_position, 0.85) \
            .set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN_OUT)
        tween.tween_callback(panel_to_move.queue_free)
        tween.tween_callback(gate.queue_free)
    
    func reveal_hidden_button() -> void:
        if is_instance_valid(house.family_photographs_collision):
            house.family_photographs_collision.disabled=true
        if is_instance_valid(house.family_photographs_body):
            var shifted_position := house.family_photographs_body.position + Vector3(0, 0, 0.55)
            var tween := create_tween()
            tween.tween_property(house.family_photographs_body, "position:z", -.018, .12).as_relative()
            tween.tween_property(house.family_photographs_body, "position", shifted_position + Vector3(0,0,.025), 0.45) \
                .set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
            tween.tween_property(house.family_photographs_body, "position", shifted_position, .14)
        if is_instance_valid(house.hidden_button_body):
            house.hidden_button_body.visible=true
        if is_instance_valid(house.hidden_button_collision):
            house.hidden_button_collision.disabled=false
    
    func play_ending() -> void:
        var player := interactions.player
    [capture] medium/chapter_study -> /tmp/tlf-foundation.HyAwsuDr/new-mainlit/medium_chapter_study_off.png  mean=0.346 p05=0.121 p95=0.602  (1280x720)
    [capture] medium/chapter_study -> /tmp/tlf-foundation.HyAwsuDr/new-mainlit/medium_chapter_study_on.png  mean=0.351 p05=0.122 p95=0.608  (1280x720)
    game-checks.yml
    pages.yml
    32:var post_material: ShaderMaterial
    353:            post_material = overlay.material as ShaderMaterial
    354:            _expect(post_material != null and post_material.shader != null,
    355:                    "PostFX shader material missing")
    365:        _expect(absf(float(post_material.get_shader_parameter("grain_strength"))) > 0.0,
    367:    var shader := load("res://shaders/post_process.gdshader") as Shader
    368:    if shader == null:
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        tail -4 "$work/clean.log"; tail -2 "$work/new-mainlit.log"; tail -2 "$work/new-smoke.log"; date -u; ls -la "$work" | grep screen
    /tmp/tlf-foundation.HyAwsuDr/clean-2al2pUsn
    Test logs: /tmp/tlf-foundation.HyAwsuDr/clean-2al2pUsn/logs
    Running import
    [capture] high/chapter_service -> /tmp/tlf-foundation.HyAwsuDr/new-mainlit/high_chapter_service_on.png  mean=0.419 p05=0.219 p95=0.582  (1280x720)
    [capture] done -> /tmp/tlf-foundation.HyAwsuDr/new-mainlit
    [benchmark] arrival/dark/path/medium: 177.2 FPS, p99 5.88 ms
    [benchmark] arrival/dark/forest/medium: 200.2 FPS, p99 5.52 ms
    Sat Dec 19 03:07:04 UTC 2026
    -rwxrwxr-x   1 lucho  lucho     441 Dec 19 00:06 screen
    drwx------   8 lucho  lucho     200 Dec 19 00:06 screen-51r6ekZ0
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr; export XDG_DATA_HOME="$work/graphics-data"; timeout 210 "$work/screen" verify >"$work/virtual.log" 2>&1; result=$?; tail -8 "$work/virtual.log"; tail -3 "$work/new-smoke.log"; exit $result
    kwin_screencast: Failed to connect PipeWire context
    qt.qpa.services: Failed to register with host portal QDBusError("org.freedesktop.portal.Error.Failed", "Could not register app ID: Unable to open /proc/427591/root")
    qt.qpa.services: Failed to register with host portal QDBusError("org.freedesktop.portal.Error.Failed", "Could not register app ID: Unable to open /proc/427591/root")
    dbus-daemon[427590]: [session uid=1000 pid=427590 pidfd=5] Activating service name='org.a11y.Bus' requested by ':1.11' (uid=1000 pid=427681 comm="godot --display-driver wayland --audio-driver Dumm" label="unconfined")
    dbus-daemon[427590]: [session uid=1000 pid=427590 pidfd=5] Successfully activated service 'org.a11y.Bus'
    
    (/usr/libexec/xdg-desktop-portal:427594): xdg-desktop-portal-WARNING **: 00:06:59.756: Failed to create secret proxy: Error calling StartServiceByName for org.freedesktop.secrets: Timeout was reached
    A connection to the bus can't be made
    [benchmark] main/powered/chapter_study/medium: 178.7 FPS, p99 5.81 ms
    [benchmark] main/powered/chapter_service/medium: 157.1 FPS, p99 6.75 ms
    [benchmark] report -> /tmp/tlf-foundation.HyAwsuDr/new-smoke.json
    ✓ • 32.42s

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        tail -8 "$work/clean.log"; tail -5 "$work/new-smoke.log"; git ls-files --others --exclude-standard | wc -l; python3 - <<'PY'
        from pathlib import Path
        from PIL import Image,ImageChops,ImageStat
        import statistics
        w=Path('/tmp/tlf-foundation.HyAwsuDr')
        pairs=[(a,w/'new-mainlit'/a.name) for a in (w/'before-mainlit').glob('*.png')]
        m=[(statistics.mean(ImageStat.Stat(ImageChops.difference(Image.open(a).convert('RGB'),Image.open(b).convert('RGB'))).mean),a.name) for a,b in pairs]
        print(len(m),sum(e[0]==0 for e in m),sorted(m,reverse=True)[:4])
        PY
    /tmp/tlf-foundation.HyAwsuDr/clean-2al2pUsn
    Test logs: /tmp/tlf-foundation.HyAwsuDr/clean-2al2pUsn/logs
    Running import
    Passed import
    Running arrival
    Passed arrival
    Running storm
    [benchmark] main/powered/chapter_hall/medium: 155.7 FPS, p99 6.65 ms
    [benchmark] main/powered/chapter_kitchen/medium: 143.4 FPS, p99 7.24 ms
    [benchmark] main/powered/chapter_study/medium: 178.7 FPS, p99 5.81 ms
    [benchmark] main/powered/chapter_service/medium: 157.1 FPS, p99 6.75 ms
    [benchmark] report -> /tmp/tlf-foundation.HyAwsuDr/new-smoke.json
    29
    60 0 [(0.5273090277777778, 'low_moon_on.png'), (0.5149855324074074, 'medium_moon_on.png'), (0.5033080150462963, 'medium_moon_off.png'), (0.49658817997685184, 'high_moon_on.png')]
    ✓ • 4.36s

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        tail -5 "$work/measure.log"; tail -12 "$work/clean.log"; head -4 "$work/new-smoke.log"; cat "$work/new-smoke.json" | head -50; git status --short; cat /tmp/tlf-f1-validation.vX7BGlGy/profile/godot/app_userdata/The*/settings.cfg | head -14
    
    [benchmark] arrival/dark/yard/low: 395.4 FPS, p99 3.17 ms
    [benchmark] arrival/dark/house/low: 360.7 FPS, p99 3.44 ms
    [benchmark] arrival/dark/path/low: 305.7 FPS, p99 3.90 ms
    [benchmark] arrival/dark/forest/low: 400.9 FPS, p99 3.13 ms
    Passed reveal
    Running graphics
    Passed graphics
    Running phase1
    Passed phase1
    Running route
    Passed route
    Running benchmark
    Passed benchmark
    Running foundation
    Passed foundation
    Running intro_voice
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    Vulkan 1.4.354 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics (RADV RENOIR)
    
    [benchmark] arrival/dark/yard/medium: 124.0 FPS, p99 9.15 ms
    {
        "adapter": "AMD Radeon Graphics (RADV RENOIR)",
        "commit": "8a0d033cdf8f40fd25b6e06f39840dc3dc05c7f9",
        "effective_profiles": {
            "medium": {
                "anisotropic_filtering_level": 2,
                "directional_shadow_size": 2048,
                "glow": false,
                "grain_strength": 0.009,
                "label": "Media",
                "msaa_3d": 0,
                "omni_shadow_mode": 0,
                "positional_shadow_atlas_size": 1024,
                "rain_streaks": 5200,
                "reflection_probe": true,
                "reflection_probe_shadows": false,
                "screen_space_aa": 2,
                "shadow_filter_quality": 1,
                "shadow_softness": 1.0,
                "shadows": true,
                "ssao": true,
                "ssao_quality": 1,
                "vignette_strength": 0.14,
                "volumetric_fog": false,
                "volumetric_fog_size": 48
            }
        },
        "format_version": 2,
        "godot": "4.8-stable (official)",
        "live_storm": false,
        "profile_overrides": {
            "glow": false,
            "positional_shadow_atlas_size": 1024
        },
        "render_scale": 0.75,
        "renderer": "forward_plus",
        "requested": {
            "args": [
                "--out=/tmp/tlf-foundation.HyAwsuDr/new-smoke.json",
                "--presets=medium",
                "--warmup=3",
                "--samples=5",
                "--set=positional_shadow_atlas_size=1024",
                "--no=glow",
                "--scale=0.75"
            ],
            "presets": [
                "medium"
            ],
            "render_scale": 0.75,
     M README.md
     M docs/CHAPTER1_PROGRESS.md
     M scenes/interactables/photo_view.tscn
     M scripts/graphics/graphics.gd
     M scripts/player/player_controller.gd
     M scripts/settings.gd
     M scripts/world/chapter_one.gd
     M scripts/world/storm.gd
     M tests/phase1_check.gd
     M tests/ux_regressions_check.gd
     M tools/benchmark_perf.gd
     M tools/capture_graphics.gd
     M tools/graphics_poses.gd
    ?? .github/workflows/game-checks.yml
    ?? docs/EPISODE_1_ROADMAP.md
    ?? scripts/interactables/photo_view.gd
    ?? scripts/interactables/photo_view.gd.uid
    ?? scripts/interactables/radio_tuner.gd
    ?? scripts/interactables/radio_tuner.gd.uid
    ?? scripts/player/interaction_controller.gd
    ?? scripts/player/interaction_controller.gd.uid
    ?? scripts/world/chapter_hints.gd
    ?? scripts/world/chapter_hints.gd.uid
    ?? scripts/world/chapter_sequences.gd
    ?? scripts/world/chapter_sequences.gd.uid
    ?? scripts/world/chapter_state.gd
    ?? scripts/world/chapter_state.gd.uid
    ?? scripts/world/fuse_board.gd
    ?? scripts/world/fuse_board.gd.uid
    ?? scripts/world/house_builder.gd
    ?? scripts/world/house_builder.gd.uid
    ?? tests/benchmark_check.gd
    ?? tests/benchmark_check.gd.uid
    ?? tests/foundation_check.gd
    ?? tests/foundation_check.gd.uid
    ?? tests/route_check.gd
    ?? tests/route_check.gd.uid
    ?? tools/benchmark.sh
    ?? tools/benchmark_options.gd
    ?? tools/benchmark_options.gd.uid
    ?? tools/run_android.sh
    ?? tools/test.sh
    [video]
    version=2
    camera_motion=false
    brightness=1.46
    quality="high"
    show_fps=true
    ✓ • 0ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        tail -3 "$work/measure.log"; date -u; cat $(head -1 "$work/clean.log")/logs/route.log; du -sh "$work"; git status --short | head -18; git diff --summary
    [benchmark] arrival/powered/forest/low: 259.1 FPS, p99 4.50 ms
    [benchmark] main/dark/lamp_desk/low: 397.3 FPS, p99 3.12 ms
    [benchmark] main/dark/window/low: 370.3 FPS, p99 3.35 ms
    Sat Dec 19 03:07:49 UTC 2026
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [route] muted=false frames=2309 recoveries=0
    [route] muted=true frames=2309 recoveries=0
    [route] PASS
    474M    /tmp/tlf-foundation.HyAwsuDr
     M README.md
     M docs/CHAPTER1_PROGRESS.md
     M scenes/interactables/photo_view.tscn
     M scripts/graphics/graphics.gd
     M scripts/player/player_controller.gd
     M scripts/settings.gd
     M scripts/world/chapter_one.gd
     M scripts/world/storm.gd
     M tests/phase1_check.gd
     M tests/ux_regressions_check.gd
     M tools/benchmark_perf.gd
     M tools/capture_graphics.gd
     M tools/graphics_poses.gd
    ?? .github/workflows/game-checks.yml
    ?? docs/EPISODE_1_ROADMAP.md
    ?? scripts/interactables/photo_view.gd
    ?? scripts/interactables/photo_view.gd.uid
    ?? scripts/interactables/radio_tuner.gd
    ✓ • 137ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        bash -n tools/test.sh && bash -n tools/benchmark.sh
        ruby -ryaml -e 'puts YAML.load_file(".github/workflows/game-checks.yml").fetch("jobs").fetch("godot").fetch("steps").size'
        cat > "$work/clean.sh" <<'SH'
        #!/bin/bash
        set -euo pipefail
        base=$(dirname "$0")
        target=$(mktemp -d "$base/clean-XXXXXXXX")
        echo "$target"
        git ls-files -z --cached --others --exclude-standard | tar --null -T - -cf - | tar -xf - -C "$target"
        cd "$target"
        test ! -e .godot
        test ! -e export_presets.cfg
        TEST_LOG_DIR="$target/logs" tools/test.sh
        SH
        bash "$work/clean.sh" > "$work/clean.log" 2>&1; result=$?; tail -24 "$work/clean.log"; exit $result
    4
    Running arrival
    Passed arrival
    Running storm
    Passed storm
    Running house
    Passed house
    Running chapter_one
    Passed chapter_one
    Running ux_regressions
    Passed ux_regressions
    Running reveal
    Passed reveal
    Running graphics
    Passed graphics
    Running phase1
    Passed phase1
    Running route
    Passed route
    Running benchmark
    Passed benchmark
    Running foundation
    Passed foundation
    Running intro_voice
    Passed intro_voice
    ✓ • 54.67s

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        tail -4 "$work/clean.log"; ls -lat "$work/final-reports"; git diff -- README.md | head -27; grep -c 'ERROR:' $(head -1 "$work/clean.log")/logs/import.log; cat "$work"/runner/route.log
    Running foundation
    Passed foundation
    Running intro_voice
    Passed intro_voice
    total 4
    -rw-rw-r--  1 lucho lucho  924 Dec 19 00:07 fixed-1.log
    drwxrwxr-x  2 lucho lucho   60 Dec 19 00:07 .
    drwx------ 24 lucho lucho 1820 Dec 19 00:07 ..
    diff --git a/README.md b/README.md
    index dc15ba8..8624ef2 100644
    --- a/README.md
    +++ b/README.md
    @@ -30,6 +30,16 @@ preset names `Windows Desktop`, `Linux` and `Android` when customizing them.
     For Android, configure the Java and Android SDK paths in Godot's editor
     settings. The script installs the Gradle build template if `android/build/`
     is missing. Use `--android --debug` to test before setting up release signing.
    +To build a debug APK, install it on a connected device, and launch it, run
    +`./tools/run_android.sh`. If multiple devices are connected, set
    +`ANDROID_SERIAL` to the target device's serial first.
    +
    +If Godot 4.8 logs `EditorSettings not instantiated yet` for
    +`export/android/shutdown_adb_on_exit` after a successful export, clear
    +**Runnable** in **Project → Export → Android**. This avoids a
    +[Godot shutdown issue](https://github.com/godotengine/godot/issues/126006).
    +The sample presets already leave it off. Enable it again if you need
    +one-click deployment to an Android device from the editor.
    
     ## Episode 1 audio
     Godot plays the included voice clips offline. See the [voice guide](VOICES.md)
    6
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [route] muted=false frames=2309 recoveries=0
    [route] muted=true frames=2309 recoveries=0
    [route] PASS
    ✓ • 9ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        git show HEAD:tests/phase1_check.gd | grep -E 'failures.append' | tail -76; grep -E 'warning|WARNING|ERROR:' $(head -1 "$work/clean.log")/logs/import.log | head -20; rg -n 'pass|PASS' tests/intro_voice_check.gd; cat tools/test.sh
            failures.append("Invalid quality was not sanitized (got %s)" % str(settings.get("quality")))
            failures.append("Invalid render scale was not sanitized (got %s)" % str(settings.get("render_scale")))
            failures.append("Sanitized render scale not applied (got %s)" % str(root.scaling_3d_scale))
            failures.append("window_size not stored (got %s)" % str(settings.get("window_size")))
            failures.append("Window resolution not applied (got %s)" % str(DisplayServer.window_get_size()))
            failures.append("fullscreen flag not stored (got %s)" % str(settings.get("fullscreen")))
            failures.append("fullscreen not persisted to settings.cfg")
            failures.append("Could not write legacy settings fixture")
            failures.append("Migration lost brightness (got %s)" % str(settings.get("brightness")))
            failures.append("Migration lost window size (got %s)" % str(settings.get("window_size")))
            failures.append("Migration did not reset to native/medium (render=%s quality=%s)" % [
            failures.append("Migrated settings.cfg was not written")
                failures.append("Migration did not write config version 2")
                failures.append("Migration left the obsolete internal_size key behind")
            failures.append("reset_to_defaults did not restore brightness")
            failures.append("reset_to_defaults did not restore window size")
            failures.append("reset_to_defaults did not restore native 3D rendering")
            failures.append("reset_to_defaults did not restore medium quality")
            failures.append("reset_to_defaults did not restore windowed mode")
            failures.append("reset_to_defaults did not restore the OS window size")
            failures.append("reset_to_defaults did not restore viewport 3D scaling")
            failures.append("reset_to_defaults did not restore world brightness")
            failures.append("player.tscn failed to load (missing resource or parse error)")
            failures.append("player.tscn root is missing player_controller.gd")
            failures.append("walk_speed != 3.0 (got %s)" % str(ctrl.walk_speed))
            failures.append("sprint_speed != 4.8 (got %s)" % str(ctrl.sprint_speed))
            failures.append("acceleration != 12.0 (got %s)" % str(ctrl.acceleration))
            failures.append("deceleration != 14.0 (got %s)" % str(ctrl.deceleration))
            failures.append("player_height != 1.7 (got %s)" % str(ctrl.player_height))
            failures.append("camera_height != 1.58 (got %s)" % str(ctrl.camera_height))
            failures.append("player.tscn missing CollisionShape3D")
                failures.append("capsule height != 1.7")
            failures.append("player.tscn missing CameraPivot with player_camera.gd")
            failures.append("mouse_sensitivity != 0.002 (got %s)" % str(pivot.mouse_sensitivity))
            failures.append("CameraPivot height != 1.58 (got %s)" % str(pivot.position.y))
            failures.append("camera FOV != 75 (got %s)" % str(pivot.camera.fov))
            failures.append("player.tscn missing InteractionRay under Camera3D")
            failures.append("interaction ray length != 2.5 m")
            failures.append("player.tscn missing Flashlight under Camera3D")
            failures.append("player.tscn missing UI HUD")
            failures.append("HUD is not registered in the message_ui group")
            failures.append("radio.tscn failed to load (missing resource or parse error)")
            failures.append("radio.tscn root is missing radio.gd (Radio)")
            failures.append("radio interaction_text != 'Escuchar la transmisión' (got '%s')" % radio_node.interaction_text)
            failures.append("radio.tscn missing CollisionShape3D")
            failures.append("radio.tscn missing StaticPlayer (AudioStreamPlayer3D)")
            failures.append("radio placeholder audio stream was not built")
            failures.append("radio.interact() dispatched %d messages (expected 1)" % spy.messages.size())
            failures.append("radio message != '%s' (got '%s')" % [RADIO_MESSAGE, spy.messages[0]])
            failures.append("radio message duration not 'a few seconds' (got %s)" % str(spy.durations[0]))
            failures.append("Player is missing CollisionShape3D")
            failures.append("Player is missing Camera3D")
            failures.append("Player is missing InteractionRay (RayCast3D)")
            failures.append("Player is missing Flashlight (SpotLight3D)")
            failures.append("Radio node not found in main scene")
            failures.append("Radio does not expose interact()")
            failures.append("Radio node does not use scripts/interactables/radio.gd")
                failures.append("InputMap is missing action: " + action)
            failures.append("Interaction ray does not reach the radio from 1.5 m")
            failures.append("No PlayerHud found in main scene")
            failures.append("Interaction prompt wrong while aiming at radio: '%s'" % hud.prompt_label.text)
            failures.append("No PlayerHud found in main scene")
            failures.append("Radio message not displayed (visible=%s text='%s')" % [
            failures.append("Radio node does not use scripts/interactables/radio.gd")
            failures.append("Expected exactly 1 radio activation, got %d" % radio_obj.activation_count)
            failures.append("PauseMenu missing from main scene")
            failures.append("Pause menu not visible after Esc")
            failures.append("Tree not paused when the pause menu opened")
            failures.append("Pause menu process_mode != ALWAYS (input dies while paused)")
            failures.append("Pause menu is missing buttons")
            failures.append("Pause menu labels wrong ('%s' / '%s' / '%s')" % [
            failures.append("Pause menu buttons not wired")
            failures.append("Pause menu MENU_SCENE is '%s' (expected '%s')" % [
            failures.append("PauseMenu missing from main scene")
            failures.append("Pause menu still visible after second Esc")
            failures.append("Tree still paused after closing the pause menu")
    ERROR: Condition "_sock == -1" is true. Returning: FAILED
    ERROR: Condition "p_image.is_null()" is true.
    ERROR: Condition "err != OK" is true. Returning: ERR_CANT_CREATE
    ERROR: Condition "p_image.is_null()" is true.
    [  41% ] _update_scan_actions | radio_warning.wav
    ERROR: Condition "_sock == -1" is true. Returning: FAILED
    ERROR: Condition "err != OK" is true. Returning: ERR_CANT_CREATE
    36:    print("[intro-voice] PASS")
    #!/usr/bin/env bash
    # Run from any directory. Pass short suite names to select a subset.
    set -euo pipefail
    
    suites=(arrival storm house chapter_one ux_regressions reveal graphics phase1 route benchmark foundation intro_voice)
    if [[ ${1:-} == -h || ${1:-} == --help ]]; then
        echo "Usage: tools/test.sh [suite ...]"
        echo "Suites: ${suites[*]}"
        echo "Set GODOT for a custom editor and TEST_LOG_DIR for persistent logs."
        exit 0
    fi
    if (( $# == 0 )); then
        set -- "${suites[@]}"
    fi
    for suite in "$@"; do
        if [[ -z $suite || $suite == *[!a-z0-9_]* || " ${suites[*]} " != *" $suite "* ]]; then
            echo "Unknown test suite '$suite'. Choose from: ${suites[*]}" >&2
            exit 2
        fi
    done
    
    root=$(cd "$(dirname "$0")/.." && pwd)
    godot=${GODOT:-godot}
    for executable in "$godot" timeout; do
        if ! command -v "$executable" >/dev/null; then
            echo "Cannot find $executable on PATH." >&2
            exit 2
        fi
    done
    logs=${TEST_LOG_DIR:-$(mktemp -d "${TMPDIR:-/tmp}/tlf-logs.XXXXXXXX")}
    mkdir -p "$logs"
    echo "Test logs: $logs"
    scratch=$(mktemp -d "${TMPDIR:-/tmp}/tlf-tests.XXXXXXXX")
    trap 'rm -rf -- "$scratch"' EXIT
    export XDG_DATA_HOME="$scratch/data" XDG_CONFIG_HOME="$scratch/config" XDG_CACHE_HOME="$scratch/cache"
    export TMPDIR="$scratch"
    export HOME="$scratch/home"
    mkdir -p "$HOME"
    
    run_check() {
        local name=$1 seconds=$2 status=0
        shift 2
        local log="$logs/$name.log"
        echo "Running $name"
        timeout --kill-after=5 "$seconds" "$godot" --headless --path "$root" "$@" >"$log" 2>&1 || status=$?
        # Some Godot script errors do not set the process exit code.
        local failure='ERROR:'
        if [[ $name == import ]]; then
            # The editor also logs socket errors in sandboxes that block its
            # language server. Check project diagnostics during import.
            failure='SCRIPT ERROR:|ERROR:.*(res://|[Ss]cript|[Ff]ailed to|[Ii]mport|[Pp]arse)'
        fi
        if (( status != 0 )) || grep -Eq "$failure" "$log"; then
            tail -100 "$log" >&2
            echo "Failed $name (Godot status $status). See $log" >&2
            return 1
        fi
        echo "Passed $name"
    }
    
    run_check import 300 --import
    for suite in "$@"; do
        timing=(--fixed-fps 60)
        # Video and voice clocks in the intro must advance in real time.
        if [[ $suite == intro_voice ]]; then timing=(); fi
        run_check "$suite" 60 "${timing[@]}" -s "res://tests/${suite}_check.gd"
    done
    ✓ • 17ms

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        rg -n 'time|TIME|seed' shaders; cat scripts/graphics/post_fx.gd | head -13; ls -l "$work/final-reports"; tail -5 "$work/measure.log"; cat .github/workflows/game-checks.yml; git diff README.md | head -20
    shaders/post_process.gdshader:10:uniform float grain_seed = 0.0;
    shaders/post_process.gdshader:28:        float a = hash12(cell + vec2(grain_seed, grain_seed * 1.7));
    shaders/post_process.gdshader:29:        float b = hash12(cell.yx + vec2(17.0 + grain_seed, 5.0));
    shaders/rain_glass.gdshader:22:    vec3 seed = random_cell(floor(p));
    shaders/rain_glass.gdshader:23:    vec2 q = fract(p) - 0.5 - (seed.xy - 0.5) * 0.60;
    shaders/rain_glass.gdshader:24:    q /= 0.039 + 0.061 * seed.z;
    shaders/rain_glass.gdshader:25:    float wet = smoothstep(0.0, 0.5, sin(6.28 * seed.x + elapsed * 1.25));
    shaders/rain_glass.gdshader:28:        q.y *= mix(0.56, 0.84, seed.x);
    shaders/rain_glass.gdshader:29:        wet = smoothstep(0.54, 0.78, seed.y);
    shaders/rain.gdshader:12:    vec3 seed = MODEL_MATRIX[3].xyz;
    shaders/rain.gdshader:13:    float variation = fract(seed.x * 3.71 + seed.z * 1.63);
    shaders/rain.gdshader:14:    float t = fract(seed.y + elapsed * mix(0.74, 1.03, variation));
    shaders/rain.gdshader:16:    vec3 center = vec3(seed.x + height * 0.14, height + 0.012, seed.z + height * 0.08);
    extends CanvasLayer
    ## World-only finishing overlay (vignette + stable film grain). It sits on a
    ## CanvasLayer between the 3D world and the HUD/pause UI and receives its
    ## quality parameters from the Graphics controller.
    
    const POST_FX_GROUP := &"graphics_post_fx"
    const GRAIN_VIGNETTE_SHADER := preload("res://shaders/post_process.gdshader")
    const VIGNETTE_SHADER := preload("res://shaders/vignette_only.gdshader")
    
    @onready var overlay: ColorRect = $Overlay
    var _grain_material: ShaderMaterial
    var _vignette_material: ShaderMaterial
    
    total 4
    -rw-rw-r-- 1 lucho lucho 1367 Dec 19 00:08 fixed-1.log
    [benchmark] main/dark/chapter_kitchen/low: 389.0 FPS, p99 3.18 ms
    [benchmark] main/dark/chapter_study/low: 408.9 FPS, p99 3.07 ms
    [benchmark] main/dark/chapter_service/low: 431.5 FPS, p99 2.93 ms
    [benchmark] main/powered/lamp_desk/low: 204.9 FPS, p99 5.49 ms
    [benchmark] main/powered/window/low: 199.0 FPS, p99 5.68 ms
    name: Game checks
    
    on:
      pull_request:
      push:
        branches: [main]
    
    permissions:
      contents: read
    
    jobs:
      godot:
        runs-on: ubuntu-24.04
        timeout-minutes: 15
        steps:
          - uses: actions/checkout@v4
    
          - name: Install Godot 4.8 stable
            working-directory: ${{ runner.temp }}
            run: |
              curl --fail --location --retry 3 --output godot.zip \
                https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip
              unzip -q godot.zip Godot_v4.8-stable_linux.x86_64
              echo '282e94c68452b889e85f8ce42bc08ddc3bab8fce0633c567ddd4856c02e1942a  Godot_v4.8-stable_linux.x86_64' | sha256sum -c -
              echo "GODOT=$RUNNER_TEMP/Godot_v4.8-stable_linux.x86_64" >> "$GITHUB_ENV"
    
          - name: Import and test the game
            run: tools/test.sh
            env:
              TEST_LOG_DIR: ${{ runner.temp }}/game-checks
    
          - name: Upload Godot logs on failure
            if: failure()
            uses: actions/upload-artifact@v4
            with:
              name: game-checks
              path: ${{ runner.temp }}/game-checks/*.log
    diff --git a/README.md b/README.md
    index dc15ba8..8624ef2 100644
    --- a/README.md
    +++ b/README.md
    @@ -30,6 +30,16 @@ preset names `Windows Desktop`, `Linux` and `Android` when customizing them.
     For Android, configure the Java and Android SDK paths in Godot's editor
     settings. The script installs the Gradle build template if `android/build/`
     is missing. Use `--android --debug` to test before setting up release signing.
    +To build a debug APK, install it on a connected device, and launch it, run
    +`./tools/run_android.sh`. If multiple devices are connected, set
    +`ANDROID_SERIAL` to the target device's serial first.
    +
    +If Godot 4.8 logs `EditorSettings not instantiated yet` for
    +`export/android/shutdown_adb_on_exit` after a successful export, clear
    +**Runnable** in **Project → Export → Android**. This avoids a
    +[Godot shutdown issue](https://github.com/godotengine/godot/issues/126006).
    +The sample presets already leave it off. Enable it again if you need
    +one-click deployment to an Android device from the editor.
    
     ## Episode 1 audio
    ✓ • 24ms

## Activity

    • Interacted with `/root/plan_review_story`

## Activity

    • Interacted with `/root/plan_review_tech`

## Assistant

The clean copy passed all 12 suites without a `.godot` cache or local export presets. The isolated display also confirmed that the pause overlay caused the screenshot discrepancy. The full GPU run is now collecting 600 frames per view across Low, Medium, and High.

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        date -u; tail -3 "$work/measure.log"; cat "$work"/runner/import.log | tail -14; rg -n 'fov|defaults|range|ui' tests/graphics_check.gd | head -40; ls /tmp/tlf-f1-validation.vX7BGlGy/tests
    Sat Dec 19 03:08:25 UTC 2026
    [benchmark] main/powered/moon/low: 184.4 FPS, p99 6.20 ms
    [benchmark] main/powered/lamp/low: 194.1 FPS, p99 5.97 ms
    [benchmark] main/powered/flashlight/low: 182.4 FPS, p99 6.27 ms
    
    [   0% ] loading_editor_layout | Started Cargando editor (5 steps)
    [   0% ] loading_editor_layout | Cargando diseño del editor...
    [  16% ] loading_editor_layout | Cargando docks...
    [  33% ] loading_editor_layout | Reabriendo escenas...
    [  50% ] loading_editor_layout | Cargando el diseño del editor central...
    [  66% ] loading_editor_layout | Cargando Layout de la ventana del plugin...
    [  83% ] loading_editor_layout | Diseño del editor listo.
    [ DONE ] loading_editor_layout
    
    ERROR: Condition "_sock == -1" is true. Returning: FAILED
       at: _inet_open (drivers/unix/net_socket_unix.cpp:288)
    ERROR: Condition "err != OK" is true. Returning: ERR_CANT_CREATE
       at: listen (core/io/tcp_server.cpp:56)
    61:    # Room and lamp build their visual nodes in _ready, which runs after the
    72:    settings.call("reset_to_defaults")
    73:    _check_settings_defaults()
    83:    settings.call("reset_to_defaults")
    203:func _check_settings_defaults() -> void:
    243:                "depth fog range is too short")
    261:        _expect(window_fill.spot_range >= 5.0 and window_fill.spot_angle >= 40.0,
    269:        _expect(lamp_light.omni_range >= 6.0, "ceiling lamp range is too small")
    283:        _expect(flash.spot_range >= 10.0, "flashlight range is too short")
    568:        quit(0)
    573:        quit(1)
    reveal_check.gd
    reveal_check.gd.uid
    ✓ • 52ms

## Activity

    file changes: Completed · 1 changes
    Update { move_path: None }: /home/lucho/projects/luuchorocha/the-last-frequency/tests/phase1_check.gd
    @@ -70,2 +70,4 @@
     	root.add_child(menu)
    +	_check(menu.play_button.pressed.is_connected(menu._on_play_pressed)
    +			and menu.INTRO_SCENE == "res://scenes/cinematics/intro.tscn", "Play must launch the intro")
     	_check(menu.menu_panel.visible and not menu.config_panel.visible
    @@ -75,2 +77,9 @@
     			"Opening configuration did not transfer focus")
    +	_check(menu.quality_option.item_count == settings.QUALITY_IDS.size()
    +			and menu.quality_option.selected == settings.QUALITY_IDS.find(settings.quality)
    +			and menu.render_scale_option.item_count == settings.RENDER_SCALES.size()
    +			and menu.render_scale_option.selected == settings.RENDER_SCALES.find(settings.render_scale)
    +			and menu.window_size_option.item_count == settings.WINDOW_SIZES.size()
    +			and menu.window_size_option.selected == settings.WINDOW_SIZES.find(settings.window_size),
    +			"Configuration did not reflect the available settings and defaults")
     	menu.brightness_slider.value = 1.3
    @@ -93,2 +102,4 @@
     			"3D scale changed the UI reference size")
    +	_check(root.positional_shadow_atlas_size == 4096 and root.msaa_3d == Viewport.MSAA_2X,
    +			"Menu selection did not reach the viewport")
     	menu.back_button.pressed.emit()
    @@ -103,2 +114,13 @@
     	var player := scene.get_node("Player") as CharacterBody3D
    +	var pivot := player.get_node("CameraPivot") as Node3D
    +	var ray := player.interaction_ray as RayCast3D
    +	_check(is_equal_approx(player.collision_shape.shape.height, player.player_height)
    +			and is_equal_approx(pivot.position.y, player.camera_height), "Incorrect body dimensions")
    +	_check(is_equal_approx(ray.target_position.length(), 2.5) and player.hud.is_in_group("message_ui"),
    +			"Interaction reach or message channel changed")
    +	pivot.apply_look(Vector2(200, -10000))
    +	_check(is_equal_approx(pivot.rotation.x, deg_to_rad(pivot.pitch_limit_degrees))
    +			and is_equal_approx(player.rotation.y, -200 * pivot.mouse_sensitivity),
    +			"Mouse look did not separate yaw from clamped pitch")
    +	pivot.apply_look(Vector2(-200, pivot.rotation.x / pivot.mouse_sensitivity))
     	var walk := await _distance(player, false)
    @@ -127,3 +149,2 @@
     	player.velocity = Vector3.ZERO
    -	var ray := player.interaction_ray as RayCast3D
     	ray.look_at(radio.get_node("CollisionShape3D").global_position)

## Activity

    $ work=/tmp/tlf-foundation.HyAwsuDr
        cp tests/foundation_check.gd "$work/pos.gd"; sed -i '/_check(chapter.radio_open/i\	print("panel ", chapter.tuner.get_child(0).get_global_rect(), " win ", root.get_visible_rect())' "$work/pos.gd"
        for suite in "$work/pos.gd" res://tests/phase1_check.gd; do
        XDG_DATA_HOME="$work/check-data" timeout 5 godot --headless --path . --fixed-fps 60 -s "$suite" >"$work/test-doc.log" 2>&1; head -15 "$work/test-doc.log"
        done; tail -4 "$work/measure.log"; date -u
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    panel [P: (-250.0, -140.0), S: (500.0, 280.0)] win [P: (0.0, 0.0), S: (1280.0, 1280.0)]
    [foundation] PASS
    Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org
    
    [phase1] PASS
    [benchmark] main/powered/chapter_service/low: 206.9 FPS, p99 5.51 ms
    [benchmark] arrival/dark/yard/medium: 132.0 FPS, p99 8.64 ms
    [benchmark] arrival/dark/house/medium: 134.4 FPS, p99 8.34 ms
    [benchmark] arrival/dark/path/medium: 123.1 FPS, p99 9.13 ms
    Sat Dec 19 03:08:55 UTC 2026
    ✓ • 3.06s
