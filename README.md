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
To build a debug APK, install it on a connected device, and launch it, run
`./tools/run_android.sh`. If multiple devices are connected, set
`ANDROID_SERIAL` to the target device's serial first.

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
Run the headless checks with Godot 4.8, Bash and GNU `timeout`. The runner
imports the project once, uses disposable user data and prints the log
directory. Set `GODOT` for a custom executable or `TEST_LOG_DIR` for a fixed
log directory. Pull requests and pushes to `main` run the same command.

```sh
tools/test.sh
tools/test.sh --help
tools/test.sh chapter_one house reveal route
```

The 12 suites cover arrival, storm, house, chapter progression, UX, the radio
reveal, graphics, controls and settings (`phase1`), the direct and muted routes,
benchmark settings, chapter state and the intro. Only `intro_voice` runs in
real time. The others use a fixed 60 FPS. Each suite must finish within
60 seconds, print a pass result and exit successfully without Godot errors.

### GPU checks
After importing, run these separately on a desktop with a display and GPU.
Both scripts use temporary Linux user data and keep their output in the
specified directory. Direct Godot `-s` and `--script` runs also isolate the
settings file before the autoload reads it.

```sh
tools/capture.sh dist/views
tools/benchmark.sh dist/benchmarks
```

The capture script saves 168 PNGs across the yard and interior, both power
states, all three presets and both flashlight states. The benchmark runs
three fixed-weather passes and a separate live storm with 30 warm-up and
600 measured frames per pose. Allow time for 201,600 measured frames.
See the [Foundation results](docs/FOUNDATION_VALIDATION.md) for the baseline,
shorter runs and per-feature overrides.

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

## Landing page (GitHub Pages)
The promotional public site lives in `site/` (`index.html`, `galeria.html`,
`descargas.html`, `desarrollo.html` and `404.html`) and is deployed by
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
  player/        movement, camera, flashlight, HUD and close-up control
  interactables/ Interactable contract, radio, tuner and photo inspection
  graphics/      graphics quality profiles and runtime application
  world/         house construction, chapter state, hints, power and sequences
  settings.gd    persisted video and graphics settings
materials/       shared PBR material library
assets/textures/ generated albedo, roughness and normal maps
shaders/         restrained screen-space finish
tools/           asset generation, tests, visual captures and GPU benchmarks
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
