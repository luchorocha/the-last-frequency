extends Node
## Global game settings autoload: brightness, window resolution and internal
## render resolution. Persisted to user://settings.cfg so choices survive
## between runs, and re-applied to any WorldEnvironment that enters the tree.

const CONFIG_PATH := "user://settings.cfg"
const SECTION := "video"
const BRIGHTNESS_MIN := 0.5
const BRIGHTNESS_MAX := 1.5

const DEFAULT_BRIGHTNESS := 1.0
const DEFAULT_WINDOW_SIZE := Vector2i(1280, 720)
const DEFAULT_INTERNAL_SIZE := Vector2i(426, 240)

## Preset OS window resolutions offered in the configuration screen.
const WINDOW_SIZES: Array[Vector2i] = [
	Vector2i(960, 540),
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
]
## Preset internal render resolutions (the PS1-style pixel grid).
const INTERNAL_SIZES: Array[Vector2i] = [
	Vector2i(320, 180),
	Vector2i(426, 240),
	Vector2i(640, 360),
]

var brightness: float = DEFAULT_BRIGHTNESS
var window_size: Vector2i = DEFAULT_WINDOW_SIZE
var internal_size: Vector2i = DEFAULT_INTERNAL_SIZE

func _ready() -> void:
	_load()
	get_tree().node_added.connect(_on_node_added)
	apply()

func set_brightness(value: float) -> void:
	brightness = clampf(value, BRIGHTNESS_MIN, BRIGHTNESS_MAX)
	_apply_brightness()
	_save()

func set_window_size(value: Vector2i) -> void:
	window_size = value
	_apply_window_size()
	_save()

func set_internal_size(value: Vector2i) -> void:
	internal_size = value
	_apply_internal_size()
	_save()

## Restores every setting to its default and persists the result.
func reset_to_defaults() -> void:
	brightness = DEFAULT_BRIGHTNESS
	window_size = DEFAULT_WINDOW_SIZE
	internal_size = DEFAULT_INTERNAL_SIZE
	apply()
	_save()

func apply() -> void:
	_apply_brightness()
	_apply_internal_size()
	_apply_window_size()

func _on_node_added(node: Node) -> void:
	# Settings made in the menu must apply to the game world as soon as it
	# loads, without the world having to know about the settings manager.
	if node is WorldEnvironment:
		_apply_brightness_to(node.environment)

func _apply_brightness() -> void:
	for node in get_tree().root.find_children("*", "WorldEnvironment", true, false):
		_apply_brightness_to((node as WorldEnvironment).environment)

func _apply_brightness_to(env: Environment) -> void:
	if env == null:
		return
	env.adjustment_enabled = true
	env.adjustment_brightness = brightness

func _apply_internal_size() -> void:
	# In viewport stretch mode the internal render resolution is the root
	# window's content scale size: the scene renders into that texture and
	# the stretch transform scales it up to the OS window (which is kept
	# separate via DisplayServer.window_set_size).
	get_window().content_scale_size = internal_size

func _apply_window_size() -> void:
	DisplayServer.window_set_size(window_size)

func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value(SECTION, "brightness", brightness)
	cfg.set_value(SECTION, "window_size", window_size)
	cfg.set_value(SECTION, "internal_size", internal_size)
	cfg.save(CONFIG_PATH)

func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CONFIG_PATH) != OK:
		return
	brightness = clampf(
			cfg.get_value(SECTION, "brightness", DEFAULT_BRIGHTNESS),
			BRIGHTNESS_MIN, BRIGHTNESS_MAX)
	window_size = cfg.get_value(SECTION, "window_size", DEFAULT_WINDOW_SIZE)
	internal_size = cfg.get_value(SECTION, "internal_size", DEFAULT_INTERNAL_SIZE)
