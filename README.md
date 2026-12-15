# The Last Frequency — Prototype 0.1

A tiny first-person retro horror prototype built with Godot 4 and GDScript. No external assets or addons are required.

## Run
1. Install Godot 4.x (validated with Godot 4.8-stable).
2. Import `project.godot` from the Godot Project Manager.
3. Press F6/F5 or the Play button.

## Validation
Headless acceptance check — loads the main scene and exercises movement,
sprinting, the flashlight and the radio interaction (exit code 0 = pass):

```sh
godot --headless --path . --fixed-fps 60 -s res://tests/phase1_check.gd
```

## Controls
- WASD: move
- Mouse: look
- Shift: run
- F: toggle flashlight
- E: interact with the radio
- Esc: release mouse; click to recapture

## Prototype scope
- Procedurally-built corridor environment
- First-person controller with collision and gravity
- Flashlight
- Interaction ray and contextual prompt
- A radio interaction that prints a narrative line to the Output panel
- Low internal viewport resolution and Compatibility renderer

## Next milestones
1. Replace blockout geometry with modular environment scenes.
2. Add footsteps, ambient loops and radio audio.
3. Implement a proper interaction interface and dialogue/subtitle UI.
4. Add inventory and objective tracking.
5. Add a simple enemy state machine and a short playable chapter.

This is a graybox prototype, not a finished art pass.
