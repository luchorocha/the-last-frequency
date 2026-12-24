# The Last Frequency — Prototype 0.3.0

A woman calls Brian from his parents’ house and asks him to come back.
Explore the house during a storm, restore power and follow two recordings
to a hidden staircase. The demo ends at the stairs. The basement is still
in development.

The game uses Godot 4 and GDScript. Spanish dialogue, captions, photographs
and textures ship with the project. You can play offline without a TTS server.

## Run
1. Install Godot 4.x (validated with Godot 4.8-stable).
2. Import `project.godot` from the Godot Project Manager.
3. Wait for asset import to finish, then press F5 or the Play button.

For a terminal launch, run this from the repository root after cloning or
updating assets. It also repairs missing files in the local Godot cache.

```sh
godot --headless --import && godot
```

The [PBR library](assets/textures_pbr/README.md) includes source maps and
import settings. Godot generates the platform textures in `.godot/imported/`.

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
If you skip the drive, Brian recalls the request when he first enters the
house. Restoring power starts message 01. The receiver in the upstairs
study stays at **88.7 MHz**. Select **Escuchar mensaje 02** there to hear
the next recording. The notebook is optional.

Captions follow the recording even with Master muted. Leaving the house
during 01 interrupts it. Return inside to hear it from the start. If you
close the receiver during 02, select the message again to retry. You can
review completed transcripts at the desk without replaying the audio.

Rain and footsteps soften during speech. The front door changes how much
rain you hear, and the reverberation changes between rooms. Both settings
menus offer **Respiración** independently of **Movimiento de cámara**.
Disabling camera motion also reduces lightning and smooths the power-up.
The [voice guide](VOICES.md#v3) lists the Studio profiles, scripts and cue
times. The [episode checklist](docs/CHAPTER1_PROGRESS.md) tracks playtests.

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
tools/test.sh house inspection notes storm reveal
tools/test.sh radio radio_audio foundation chapter_one route
```

The runner imports once and runs 17 suites. `intro_voice` and `radio_audio`
follow the real audio clock. The others run at 60 fixed FPS. The `route`
suite walks four paths through the house and accelerates the receiver audio.
Use `radio_audio` to check actual caption timing. The timeout is 180 seconds
for `route` and `radio_audio`, 60 seconds for each other suite and 300 seconds
for import. Each suite must print a pass result and exit without Godot errors.

### GPU checks
After importing, run these separately on a desktop with a display and GPU.
Both scripts use temporary Linux user data and keep their output in the
specified directory. Direct Godot `-s` and `--script` runs also isolate the
settings file before the autoload reads it.

```sh
tools/capture.sh dist/views
tools/benchmark.sh dist/benchmarks
```

The capture script saves 192 PNGs across 12 interior and four exterior
poses, two power states, three presets and two flashlight states. The
benchmark uses the flashlight setting assigned to each pose. It runs three
fixed-weather passes and a live storm with 30 warm-up and 600 measured
frames per pose, for 230,400 measured frames in total.
See the [Foundation results](docs/FOUNDATION_VALIDATION.md) for the baseline,
shorter runs and per-feature overrides.

## Android release signing
Godot keeps the preset in `export_presets.cfg` and the
[signing settings](https://docs.godotengine.org/en/stable/tutorials/export/exporting_projects.html#configuration-files)
in `.godot/export_credentials.cfg`. Both are local. Run `godot --headless --import`
to repair missing imports. Deleting all of `.godot/` also removes the
signing settings.

If Godot reports `Could not find release keystore` and you still have
`android/release.keystore`, **keep the original key**. If the credentials
file is missing, run `./build.sh --android` in a terminal. The script uses
the existing key with alias `upload` and prompts for the password without
echoing it. It passes the password to Godot for that build only. To restore
editor exports, reconfigure **Project → Export → Android → Keystore** as
described below.

For unattended builds, supply Godot's
[Android signing variables](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html#environment-variables)
through your build environment. Use `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`,
`GODOT_ANDROID_KEYSTORE_RELEASE_USER` and `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`.

For a **new application** without a signing key, generate one with `keytool`.

```sh
mkdir -p android
keytool -genkeypair -v -keystore android/release.keystore -alias upload \
  -keyalg RSA -keysize 2048 -validity 10000
```

When prompted for the key password, press Enter to use the same password as the
keystore.

In Godot's **Project → Export → Android** preset, set the **Release** keystore
to `res://android/release.keystore`, **User** to `upload`, and enter the
keystore password in the editor. Keep the keystore and credentials out of Git.
Back up the encrypted keystore and keep its password in a password manager.
[Android checks the signing certificate](https://developer.android.com/studio/publish/app-signing)
when installing an update. An APK signed with a new, unrelated key cannot
directly update an installation signed with the previous one.

## Landing page (GitHub Pages)
The promotional public site lives in `site/` (`index.html`, `galeria.html`,
`descargas.html`, `desarrollo.html` and `404.html`) and is deployed by
`.github/workflows/pages.yml` to
<https://luchorocha.github.io/the-last-frequency/> on every push to `main`.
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
| Where | Default controls |
| --- | --- |
| Menus | Move with the mouse or arrow keys. Click or press Enter to select. |
| Opening cinematic | Press Esc, Space, Enter or click to skip. |
| Exploration | WASD to move, mouse to look, Shift to run. Use E for the object in the crosshair. |
| Android exploration | Move with the left stick, drag on the right to look, tap USE to interact and LIGHT to toggle the flashlight. |
| Doors | Point at the leaf and press E to open or close it from either side. |
| Flashlight | Pick it up in the workshop with E. It starts switched off. Press F to toggle it. |
| Reading | E opens a note. E, Enter or Esc puts it back. |
| Photos, workshop clues and service tag | E inspects. Use the wheel to zoom, left/right arrows or a horizontal drag to rotate, F to flip and R to reset the view. Esc or **Volver** returns the object. |
| Family portrait | Once 02 finishes, choose **Mover el marco** or press E in the portrait view. Esc leaves the frame in place. |
| Receiver close-up | Space, Enter or Esc skips the camera shot while 01 continues. |
| Receiver memory | E opens the receiver. Click or tap a button, or use arrows and Enter to select. **Cerrar** or Esc exits. |
| Pause | Esc pauses exploration or returns from the active menu. |
| Display | F11 toggles fullscreen and F3 toggles the frame counter. |

The [Android overlay](scripts/player/mobile_controls.gd) hides during close-ups.
The [exploration](tests/mobile_controls_check.gd) and [radio](tests/radio_check.gd)
checks simulate touch input. Sprint, pause and a complete playthrough on a
phone remain part of [U2](docs/EPISODE_1_ROADMAP.md#release).

## Structure
```
scenes/
  menu/          main menu, configuration and pause screens
  main/          level composition: room, props and player
  player/        reusable first-person player rig
  interactables/ receiver, photo and note views
  environment/   room shell, furniture, lighting and exterior scenes
  fx/            world post-processing layer
scripts/
  menu/          main menu logic, pause menu
  player/        movement, camera, flashlight, HUD and close-up control
  interactables/ receiver memory, message playback, object and note inspection
  graphics/      graphics quality profiles and runtime application
  world/         house construction, chapter state, hints, power and sequences
  settings.gd    persisted graphics, motion and breathing settings
materials/       shared PBR material library
resources/transmissions/ active plea and order recordings, cues and legacy station data
assets/audio/v3/ caller, Brian’s recap and hints, breathing
assets/textures_pbr/ surface maps, flashlight projection and night sky
assets/textures/ original generated maps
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
  fullscreen. New profiles start in fullscreen. The window size list adapts
  to the display. Render scales of 75% and 50% are also available.
- Low, Medium and High graphics profiles. They scale shadow-map budget,
  antialiasing, anisotropic filtering, SSAO, glow, reflection probes,
  volumetric fog and film grain independently of the window resolution.
  Medium enables material occlusion and simple parallax. High uses deep
  parallax with 8–24 layers. Low retains normal maps without height sampling.
  Both settings menus let you override these effects, reflections, shadows,
  rain density, SSAO, glow, fog, edge smoothing and anisotropic filtering.
  Selecting a preset again clears custom graphics overrides. Esc returns
  to the previous menu without resuming a paused game.
- Esc pauses exploration. Choose Continuar, Menú principal or Salir.
- Walk between the yard and house without loading or resetting the chapter
- Rain on all six windows, distant thunder after lightning, occasional indoor
  creaks and footsteps on wood, wet stone and earth
- Explorable 6 × 4.5 m entry room, gallery, kitchen, upstairs study and hidden stairwell.
  A workshop connects the entry and kitchen. Press E on either side of its
  two doors to open or close them. Its cabinet holds the flashlight
  and a spare fuse on different shelves.
- Modular FPS controller: WASD, sprint, mouse look, gravity, collision,
  normalized diagonals, independent yaw/pitch
- Flashlight and camera interaction ray with a contextual prompt
- Interaction contract `interact(actor)` — the player never couples to
  concrete interactable classes
- The workshop autodialer, empty warranty folder, kitchen list, study log,
  two photographs and service tag can be inspected on the way to the stairs.
- Puddles on wet paving, wind in the trees and grass, weathered surfaces
  and indoor flashlight dust on Medium and High
- Textured plaster, wood, metal and fabric materials with generated albedo,
  roughness and normal maps, plus room trim, a covered porch and a fenced yard surrounded by pine trees
- Warm ceiling practical, cool moonlight through the window, a corridor fill
  light and a shaped player flashlight, with configurable shadows and
  atmospheric effects
- AgX tone mapping, depth and volumetric fog, restrained glow, and a subtle
  vignette/grain layer drawn below the HUD

## Next milestones

The [V3 roadmap](docs/EPISODE_1_ROADMAP.md) and [progress checklist](docs/CHAPTER1_PROGRESS.md)
contain story spoilers. V3 identifies the story revision. The game version is 0.3.0.

1. **[0.3 validation](docs/CHAPTER1_PROGRESS.md)** — Check the route with fresh players, including a muted run, and review the mix on headphones and speakers.
2. **[0.4](docs/EPISODE_1_ROADMAP.md#power)** — Add operable power switches, evidence review and checkpoint recovery.
3. **[0.5](docs/EPISODE_1_ROADMAP.md#basement)** — Connect the basement, recordings 03–07 and the ending.
