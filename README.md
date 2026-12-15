# The Last Frequency — Prototype 0.1

A tiny first-person retro horror prototype built with Godot 4 and GDScript. No external assets or addons are required.

## Run
1. Install Godot 4.x (validated with Godot 4.8-stable).
2. Import `project.godot` from the Godot Project Manager.
3. Press F6/F5 or the Play button.

## Validation
Headless acceptance check — walks the main menu and configuration screen
(brightness, window and render resolution), instantiates the standalone
player and radio scenes, loads the room main scene, then exercises
movement, sprinting, the flashlight, the contextual prompt and the radio
interaction (message shown, and a single held E key press activates exactly
once). Exit code 0 = pass:

```sh
godot --headless --path . --fixed-fps 60 -s res://tests/phase1_check.gd
```

## Controls
Menu (mouse or keyboard):
- Jugar: start the game
- Configuración: brightness, resolution and fullscreen settings
- Volver: back to the main menu

In game:
- WASD: move
- Mouse: look
- Shift: run
- F: toggle flashlight
- E: interact (the `[E] ...` prompt appears while aiming at the radio)
- Esc: pause menu (Continuar, Menú principal, Salir)
- F11: toggle fullscreen

## Structure
```
scenes/
  menu/          main menu, configuration and pause screens
  main/          level composition: room, props, player and radio
  player/        reusable first-person player rig
  interactables/ reusable interactables (radio)
  environment/   room shell and furniture scenes
scripts/
  menu/          main menu logic, pause menu
  player/        player controller, camera, flashlight and HUD
  interactables/ Interactable contract base class + radio
  world/         code-built room shell
  settings.gd    Settings autoload (brightness, resolutions, fullscreen, persistence)
tests/           headless acceptance check
```

## Prototype scope
- Main menu with Jugar/Configuración and a configuration screen for global
  brightness, window resolution, internal render resolution and fullscreen
  (persisted to `user://settings.cfg`), plus an F11 fullscreen hotkey
- Pause menu on Esc: Continuar, Menú principal (back to the boot menu) and
  Salir; the world freezes while it is open
- Explorable 8x6 m room with doorway, exit corridor, desk, chair, door,
  window and ceiling lamp — native primitives only
- Modular FPS controller: WASD, sprint, mouse look, gravity, collision,
  normalized diagonals, independent yaw/pitch
- Flashlight and camera interaction ray with a contextual prompt
- Interaction contract `interact(actor)` — the player never couples to
  concrete interactable classes
- Radio that shows "No deberías haber vuelto." for a few seconds through
  the HUD and plays placeholder static audio
- PS1-style rendering: 426x240 internal viewport upscaled with
  nearest-neighbor filtering, no anti-aliasing, desaturated high-contrast
  grading, fog, very dim ambient light plus one warm ceiling lamp and the
  player flashlight

## Next milestones
1. Add footsteps, ambient loops and real radio audio.
2. Add inventory and objective tracking.
3. Add a simple enemy state machine and a short playable chapter.

This is a prototype, not a finished art pass.
