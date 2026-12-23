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
const DEFAULT_FULLSCREEN := true
const DEFAULT_VSYNC := true
const DEFAULT_SHOW_FPS := false

## Preset OS window resolutions offered in the configuration screen.
var window_sizes: Array[Vector2i] = []
## Explicit 3D render scales. 1.0 renders 3D at the real window resolution.
const RENDER_SCALES: Array[float] = [1.0, 0.75, 0.5]
const RENDER_SCALE_LABELS: Array[String] = ["Nativa (100%)", "75%", "50%"]
const QUALITY_IDS: Array[String] = ["low", "medium", "high"]
const QUALITY_LABELS := {
	"low": "Baja",
	"medium": "Media",
	"high": "Alta",
}

var config_path := CONFIG_PATH
var _temporary_data: DirAccess
var brightness: float = DEFAULT_BRIGHTNESS
var window_size: Vector2i = DEFAULT_WINDOW_SIZE
var render_scale: float = DEFAULT_RENDER_SCALE
var quality: String = DEFAULT_QUALITY
var fullscreen: bool = DEFAULT_FULLSCREEN
var vsync: bool = DEFAULT_VSYNC
var camera_motion := true
var breathing := true
var show_fps: bool = DEFAULT_SHOW_FPS
const Profiles = preload("res://scripts/graphics/quality_profiles.gd")
# Values are profile entries, not indices into the menu.
const ADVANCED_VALUES := {
	"rain_streaks": [0, 500, 1500, 3000, 5200, 7600],
	"screen_space_aa": [0, 1, 2],
	"anisotropic_filtering_level": [0, 1, 2, 3, 4],
	"relief": [0, 1, 2],
	"shadows": [false, true],
	"ssao": [false, true],
	"glow": [false, true],
	"volumetric_fog": [false, true],
	"material_ao": [false, true],
	"reflection_probe": [false, true],
}
var advanced_overrides := {}

func _init() -> void:
	# Script entry points (tests, captures and benchmarks) can call setters in
	# SceneTree._initialize(), before this autoload's _ready(). Keep their
	# scratch files separate even when launched directly from the editor CLI.
	var args := OS.get_cmdline_args()
	if "-s" not in args and "--script" not in args:
		return
	_temporary_data = DirAccess.create_temp("tlf-settings")
	if _temporary_data == null:
		config_path = ""
		push_error("Cannot create temporary settings directory")
		return
	config_path = _temporary_data.get_current_dir().path_join("settings.cfg")

func _ready() -> void:
	# F11 must toggle fullscreen even while the pause menu has the tree
	# frozen, so this autoload keeps processing input.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load()
	_refresh_window_sizes()
	_apply_display()

func _refresh_window_sizes() -> void:
	window_sizes.clear()
	var screen := DisplayServer.window_get_current_screen()
	var screen_size := DisplayServer.screen_get_size(screen)
	for size: Vector2i in [Vector2i(960, 540), Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080), screen_size]:
		if size.x > 0 and size.y > 0 and size.x <= screen_size.x and size.y <= screen_size.y and not window_sizes.has(size):
			window_sizes.append(size)
	if not window_sizes.has(window_size):
		window_sizes.append(window_size)
	window_sizes.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x or (a.x == b.x and a.y < b.y))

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
	advanced_overrides.clear()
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

func set_breathing(value: bool) -> void:
	breathing = value
	_save()
	changed.emit()

func set_show_fps(value: bool) -> void:
	show_fps = value
	_save()
	changed.emit()

func graphics_profile() -> Dictionary:
	var profile := Profiles.get_profile(quality)
	profile.merge(advanced_overrides, true)
	return profile

func set_graphics_option(key: String, value: Variant) -> void:
	if not ADVANCED_VALUES.has(key) or not ADVANCED_VALUES[key].has(value):
		return
	if value == Profiles.PROFILES[quality][key]:
		advanced_overrides.erase(key)
	else:
		advanced_overrides[key] = value
	_save()
	changed.emit()

## Restores every setting to its default and persists the result.
func reset_to_defaults() -> void:
	brightness = DEFAULT_BRIGHTNESS
	window_size = DEFAULT_WINDOW_SIZE
	render_scale = DEFAULT_RENDER_SCALE
	quality = DEFAULT_QUALITY
	advanced_overrides.clear()
	fullscreen = DEFAULT_FULLSCREEN
	vsync = DEFAULT_VSYNC
	camera_motion = true
	breathing = true
	show_fps = DEFAULT_SHOW_FPS
	_refresh_window_sizes()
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
	if config_path.is_empty():
		return
	var cfg := ConfigFile.new()
	cfg.set_value(SECTION, "version", CONFIG_VERSION)
	cfg.set_value(SECTION, "brightness", brightness)
	cfg.set_value(SECTION, "window_size", window_size)
	cfg.set_value(SECTION, "render_scale", render_scale)
	cfg.set_value(SECTION, "quality", quality)
	cfg.set_value(SECTION, "fullscreen", fullscreen)
	cfg.set_value(SECTION, "vsync", vsync)
	cfg.set_value(SECTION, "camera_motion", camera_motion)
	cfg.set_value(SECTION, "breathing", breathing)
	cfg.set_value(SECTION, "show_fps", show_fps)
	cfg.set_value(SECTION, "advanced", advanced_overrides)
	if cfg.save(config_path) != OK:
		push_error("Could not save settings to " + config_path)

func _load() -> void:
	if config_path.is_empty():
		return
	var cfg := ConfigFile.new()
	if cfg.load(config_path) != OK:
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
	breathing = bool(cfg.get_value(SECTION, "breathing", true))
	show_fps = bool(cfg.get_value(SECTION, "show_fps", DEFAULT_SHOW_FPS))
	advanced_overrides.clear()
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

		var saved: Variant = cfg.get_value(SECTION, "advanced", {})
		if saved is Dictionary:
			for key: String in ADVANCED_VALUES:
				if saved.has(key) and ADVANCED_VALUES[key].has(saved[key]):
					advanced_overrides[key] = saved[key]
		# Older saves stored absolute switches and four rain levels.
		if not cfg.has_section_key(SECTION, "advanced"):
			for key in ["shadows", "ssao", "glow", "volumetric_fog"]:
				if cfg.has_section_key(SECTION, key + "_enabled"):
					advanced_overrides[key] = bool(cfg.get_value(SECTION, key + "_enabled"))
			if cfg.has_section_key(SECTION, "rain_level"):
				var level := clampi(int(cfg.get_value(SECTION, "rain_level")), 0, 3)
				advanced_overrides.rain_streaks = ADVANCED_VALUES.rain_streaks[level]
			for key in advanced_overrides.keys():
				if advanced_overrides[key] == Profiles.PROFILES[quality][key]:
					advanced_overrides.erase(key)

func _sanitize_render_scale(value: Variant) -> float:
	var candidate := float(value)
	for supported: float in RENDER_SCALES:
		if absf(candidate - supported) < 0.001:
			return supported
	return DEFAULT_RENDER_SCALE

func _sanitize_quality(value: String) -> String:
	return value if QUALITY_IDS.has(value) else DEFAULT_QUALITY
