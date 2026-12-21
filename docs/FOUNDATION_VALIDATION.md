# Episode 1 · Foundation validation

19 December 2026 · Prototype 0.1 · [Implementation plan](EPISODE_1_ROADMAP.md#foundation)

The reference build is `8a0d033`. The candidate includes the Foundation work in
`9d347aa` and local fixes on top of `310a969`. The GPU reports record that
revision and a modified working tree. The route, interaction order and ending
remain the same. The story and device work for 0.2–0.6 is still open.

## F1 · Repeatable checks

Run [tools/test.sh](../tools/test.sh) from a fresh checkout with Godot
4.8 stable. The default run imports once, gives the import five minutes and
allows one minute per suite. Only the video and voice test runs in real time.
Use `tools/test.sh --help` to list the short names.

| Check | Observed result |
|---|---|
| Clean local run without a `.godot` cache | Import and all 12 suites passed. The house test deliberately drops the player outside the level once to check recovery. |
| [GitHub Actions on main](https://github.com/luchorocha/the-last-frequency/actions/runs/50451872108) | Game checks passed on `310a969`. The final local changes were verified separately. [The workflow](../.github/workflows/game-checks.yml) also runs on pull requests and uploads logs on failure. |
| Broken suite in a disposable copy | A failed assertion followed by a pass message and `quit(0)` failed the runner. A separate early `quit(0)` without a pass message also failed. |
| Direct Godot invocations | Seeded a High profile at 75% scale and a checkpoint fixture in a disposable Linux user directory. The files matched their original SHA-256 digests after the graphics suite and after terminating a script just after a settings reset. |

The Bash tools set `XDG_DATA_HOME` before launching Godot. The Settings
autoload also selects a private config path in `_init()` for `-s` and
`--script`, before a tool can call a setter. Test logs, captures and benchmark
reports live outside the scratch profile. P3 will add real checkpoints and
must apply the same isolation to their reads and writes.

### Legacy test audit

[phase1_check.gd](../tests/phase1_check.gd) retains menu focus, display
settings, configuration migration and reload, input bindings, movement,
mouse look, sprint, flashlight, pause, hotkeys and held interaction. The old
suite expected Play to load the room directly, a radio in the starting room
to give the warning on use and an 8192 High shadow atlas. Play now goes
through the intro to the yard. Repairing the fuse box starts the warning
from the study radio. High uses 4096. The intro, arrival, graphics, chapter
and reveal suites cover those transitions.

### Gameplay baseline

The [route check](../tests/route_check.gd) walks from the yard using movement
input, aims through the player camera and checks the ray and prompt before
pressing E. It takes the spare fuse, repairs the kitchen board, waits for
the warning, reads the notebook and presses D twelve times to reach 88.7 MHz.
It moves the family photo, uses the hidden button and reaches the ending
menu via the stairs. The script checks the text clues in both runs.

| Master bus | Reference frames | Foundation frames | Recoveries | Timed hints |
|---|---:|---:|---:|---:|
| Enabled | 2,309 | 2,309 | 0 | 0 |
| Muted | 2,309 | 2,309 | 0 | 0 |

At 60 Hz this is 38.48 seconds of simulated play per run, excluding the intro.
The script knows the route. A first-time player still needs to test discovery,
comprehension and pacing. Record those observations in the
[episode checklist](CHAPTER1_PROGRESS.md).

## F2 · GPU measurements

Godot 4.8 stable, Vulkan Forward+, AMD Radeon Graphics (RADV RENOIR), Linux,
isolated Wayland display, dummy audio, VSync off, seed 317. The window,
viewport and internal 3D target measured 1280 × 720 at native scale.

After the initial project import, run the [release benchmark](../tools/benchmark.sh)
on an idle GPU. Choose an empty output directory for each revision.

```sh
tools/benchmark.sh dist/benchmarks
```

Each JSON report contains four yard poses and ten interior poses, each dark
and powered on Low, Medium and High. The 84 combinations use 30 warm-up and
600 measured frames each. Three passes freeze the rain at time zero and one
pass advances the storm. Compare the median p95 of the three fixed runs on
the same adapter and poses. Keep the live run separate. The current connected
level supersedes the old draw-call estimates in the original graphics plan.

### Recorded baseline

The four completed runs contain 201,600 measured frames. Each row summarizes all cameras in one scene and power state. Fixed-weather columns show the median of three runs. CPU and GPU are mean viewport rendering times. Frame percentiles and load times are in milliseconds. The final column gives the live-storm p95.

| Preset | Scene | Power | FPS | CPU ms | GPU ms | p95 | p99 | Draw calls | VRAM MiB | Load | Live p95 |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| low | arrival | dark | 312.17 | 0.89 | 2.91 | 3.74 | 4.20 | 68.50 | 118.31 | 456.18 | 5.62 |
| low | arrival | powered | 224.48 | 0.92 | 4.15 | 5.47 | 5.63 | 68.50 | 118.31 | 236.38 | 7.16 |
| low | main | dark | 318.06 | 0.90 | 2.84 | 4.09 | 4.54 | 58.30 | 118.31 | 170.03 | 4.34 |
| low | main | powered | 170.64 | 0.95 | 5.56 | 6.66 | 6.85 | 58.30 | 118.31 | 171.32 | 7.74 |
| medium | arrival | dark | 124.59 | 1.23 | 7.65 | 8.83 | 9.49 | 109.50 | 763.27 | 184.56 | 9.34 |
| medium | arrival | powered | 93.88 | 1.29 | 9.99 | 12.39 | 12.73 | 109.50 | 763.29 | 175.26 | 12.69 |
| medium | main | dark | 131.19 | 1.13 | 7.17 | 8.98 | 10.14 | 93.90 | 763.29 | 173.74 | 9.60 |
| medium | main | powered | 82.56 | 1.33 | 11.24 | 13.67 | 14.84 | 93.90 | 763.29 | 171.12 | 12.93 |
| high | arrival | dark | 76.19 | 1.55 | 11.82 | 14.51 | 15.16 | 109.25 | 874.98 | 195.54 | 12.94 |
| high | arrival | powered | 58.57 | 1.64 | 15.50 | 20.97 | 22.10 | 109.25 | 890.43 | 187.72 | 18.75 |
| high | main | dark | 82.13 | 1.50 | 10.92 | 14.06 | 14.96 | 93.80 | 890.43 | 206.28 | 13.33 |
| high | main | powered | 54.23 | 1.58 | 17.32 | 21.40 | 22.27 | 93.80 | 890.43 | 195.88 | 20.54 |

### Checking an override

```sh
godot --path . -s res://tools/benchmark_perf.gd -- \
  --presets=medium --set=positional_shadow_atlas_size=1024 --no=glow \
  --size=1280x720 --scale=0.75 --warmup=3 --samples=5 --seed=317 \
  --out="$PWD/dist/benchmarks/override.json"
```

On the real GPU the override reached the viewport and the scene in all four
variants. The atlas read 1024, glow was off and the 3D buffer measured
960 × 540. Ordinary Medium restored 2048, glow and native resolution. The
[benchmark suite](../tests/benchmark_check.gd) also covers invalid arguments,
preset switches, newly added nodes, post-processing, shadows and rain.
Omit the timing flags for a short 10/60 run. Its per-pose p99 is the slowest
frame. Use `--live-storm` for advancing weather.

## F3 · Chapter behavior and appearance

[ChapterOne](../scripts/world/chapter_one.gd) coordinates the scene and keeps
the `chapter_progression` group and `interact(actor)` contract. The
[house builder](../scripts/world/house_builder.gd) batches immutable surfaces
and returns handles to movable props and lights. Each playthrough gets its own
[state](../scripts/world/chapter_state.gd). The legacy flags are a snapshot.
Hints, power, timed sequences, tuning and photo inspection have separate
owners. The [interaction controller](../scripts/player/interaction_controller.gd)
restores the camera, focus, cursor and prompts when a close-up ends.

The chapter, house and reveal checks passed after each extraction. The final
suite covers early exploration, leaving and re-entering the house, pause,
cancelling a photo, postponing a warning during inspection, skipping the
reveal, centering and closing the tuner, unloading with a close-up active
and starting another game via Play from the main menu.

### Fixed views

Run `tools/capture.sh` for separate yard and interior folders with power
off and on. For a single scenario, add `--arrival` for the yard and
`--powered` for restored lighting. Choose a separate output path for each.

```sh
godot --path . --fixed-fps 60 -s res://tools/capture_graphics.gd -- \
  --arrival --powered --presets=medium --width=960 --height=540 \
  --out="$PWD/dist/views/yard-powered"
```

The comparison used the same camera harness, frozen storm and 1280 × 720
window on both revisions. In the reference archive the capture script stopped
the storm and set the rain time directly because the original scene lacked
`freeze_weather()`. The game scripts in the archive were unchanged.
Across 168 pairs with both flashlight states and all presets, 161 matched
pixel for pixel. All 48 yard pairs matched. The largest per-image mean
absolute RGB difference was 0.00000543 on a 0–255 scale, in the powered
Medium kitchen with the flashlight off.
