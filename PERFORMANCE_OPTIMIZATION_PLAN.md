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

#### [MODIFY] Texture & Image Import Settings (`assets/textures/*.png.import`, `assets/*.jpeg.import`)
- Change 3D PBR maps (`plaster_wall_*`, `plaster_ceiling_*`, `floor_wood_*`, `furniture_wood_*`, `painted_metal_*`, `fabric_*`, `night_backdrop.png`) from `compress/mode=0` (`Lossless`) to `compress/mode=2` (`VRAM Compressed` S3TC/BPTC) with `detect_3d/compress_to=2`.
- Keep `compress/normal_map=1` on `*_normal.png` and `mipmaps/generate=true` on all 3D maps; keep `flashlight_cookie.png` crisp (`compress/mode=2`, `compress/high_quality=true` or `compress/mode=0` at tiny 256×256).
- Cap `assets/main_menu_background.jpeg.import` and `assets/pause_menu_background.jpeg.import` with `process/size_limit=1280` and `compress/mode=2` (`VRAM Compressed`) to reduce VRAM footprint (~16 MB → ~1 MB each) while `PauseMenu` sits resident in gameplay scenes.

---

### 5. Settings (VSync + FPS Counter), Menus & CPU Polish

#### [MODIFY] settings.gd
Path: `scripts/settings.gd`
- Add `const DEFAULT_VSYNC := true` and `const DEFAULT_SHOW_FPS := false`, plus `var vsync: bool = DEFAULT_VSYNC` and `var show_fps: bool = DEFAULT_SHOW_FPS`.
- Persist `"vsync"` and `"show_fps"` in `user://settings.cfg` (`SECTION = "video"`).
- Add `set_vsync(value: bool)` applying `DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)` and `set_show_fps(value: bool)`.
- Handle `event.is_action_pressed("toggle_fps")` in `_unhandled_input()` (works everywhere including while paused, mirroring `fullscreen`).

#### [MODIFY] main_menu.tscn, main_menu.gd, pause_menu.tscn, pause_menu.gd
- Add `VsyncRow/VsyncToggle` (`CheckButton`, *"Sincronización vertical"*) and `FpsRow/FpsToggle` (`CheckButton`, *"Mostrar FPS"*) inside `ConfigBox` (`main_menu.tscn`) and `SettingsBox` (`pause_menu.tscn`) without altering any existing node paths (`BrightnessRow`, `QualityRow`, `RenderRow`, `WindowRow`, `FullscreenRow`, `BackButton`).
- Wire `toggled` signals in `main_menu.gd` and `pause_menu.gd`, plus sync controls on `Settings.changed` (so pressing `F3` while paused updates the menu toggle state too).

#### [MODIFY] player.tscn, hud.gd, player_controller.gd, chapter_one.gd, radio.gd
- `scenes/player/player.tscn` & `scripts/player/hud.gd`:
  - Add top-right `FpsCounter` `Label` (`layer = 10`, subtle outline, `visible = Settings.show_fps`).
  - Connect `Settings.changed` to toggle `fps_label.visible` and `set_process(Settings.show_fps)`. When visible, accumulate `delta` and refresh `"%d FPS (%.1f ms)"` every `0.25s`.
- `scripts/player/player_controller.gd`:
  - Cache `_last_prompt_text` so `hud.set_interaction_prompt()` only fires on text changes; disable `interaction_ray.enabled` while `modal_interaction` group is active.
- `scripts/world/chapter_one.gd`:
  - Call `set_process(false)` in `_ready()` and remove `_process()` polling of `radio_open` (`_update_radio_feedback()` already runs on `_open_radio()` and discrete tuning input).
- `scripts/interactables/radio.gd`:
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
