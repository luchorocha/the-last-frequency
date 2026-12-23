extends Control
## Main menu: the entry point of the game. Offers "Jugar" (start the
## prototype) and "Configuración" (brightness, graphics quality, render scale,
## window size, fullscreen, VSync and FPS counter settings).

const INTRO_SCENE := "res://scenes/cinematics/intro.tscn"
var rain_fade: Tween

var sounds := MenuSounds.new()

@onready var rain: AudioStreamPlayer = $Rain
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
@onready var breathing_toggle: CheckButton = $ConfigPanel/ConfigBox/MotionRow/BreathingToggle
@onready var fps_toggle: CheckButton = $ConfigPanel/ConfigBox/FpsRow/FpsToggle
@onready var back_button: Button = $ConfigPanel/ConfigBox/BackButton
var graphics_controls := preload("res://scripts/menu/graphics_controls.gd").new()

func _ready() -> void:
	_populate_options()
	graphics_controls.setup($ConfigPanel/ConfigBox, quality_option)
	_sync_controls_from_settings()
	Settings.changed.connect(_sync_controls_from_settings)
	play_button.grab_focus()
	add_child(sounds)
	rain_fade = create_tween()
	rain_fade.tween_property(rain, "volume_db", -14.0, .85).set_trans(Tween.TRANS_SINE)

# Running the project directly can skip the editor's import pass. Godot can
# still instantiate the house with broken script preloads in that case.
func _missing_surface_import() -> String:
	const LIBRARY := "res://assets/textures_pbr/"
	var key := "path.s3tc" if OS.has_feature("s3tc") else "path.etc2"
	for folder in DirAccess.get_directories_at(LIBRARY):
		var directory := LIBRARY + folder + "/"
		for file in DirAccess.get_files_at(directory):
			if not file.ends_with(".png"):
				continue
			var settings := ConfigFile.new()
			if settings.load(directory + file + ".import") != OK:
				return file
			# Lossless imports share one file across platforms.
			var target: String = settings.get_value("remap", key, settings.get_value("remap", "path", ""))
			if target.is_empty() or not FileAccess.file_exists(target):
				return file
	return ""

func _on_play_pressed() -> void:
	if SceneTransition.transitioning:
		return
	if OS.has_feature("editor"):
		var missing := _missing_surface_import()
		if not missing.is_empty():
			var notice := AcceptDialog.new()
			notice.title = "Faltan texturas por importar"
			notice.dialog_text = ("Falta importar %s.\nAbrí el proyecto en el editor o ejecutá " % missing
					+ "godot --headless --import y volvé a intentar.")
			add_child(notice)
			notice.visibility_changed.connect(func():
				if not notice.visible:
					notice.queue_free()
					play_button.grab_focus())
			notice.popup_centered()
			return
	rain_fade.kill()
	create_tween().tween_property(rain, "volume_db", -55.0, SceneTransition.FADE_SECONDS)
	SceneTransition.change_scene(INTRO_SCENE)

func _on_settings_pressed() -> void:
	menu_panel.visible = false
	config_panel.visible = true
	quality_option.grab_focus()

func _input(event: InputEvent) -> void:
	if config_panel.visible and (event.is_action_pressed("cancel") or event.is_action_pressed("pause")):
		sounds.confirm()
		_on_back_pressed()
		get_viewport().set_input_as_handled()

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
	if index < 0 or index >= Settings.window_sizes.size():
		return
	Settings.set_window_size(Settings.window_sizes[index])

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
	for size: Vector2i in Settings.window_sizes:
		window_size_option.add_item("%dx%d" % [size.x, size.y])

func _sync_controls_from_settings() -> void:
	brightness_slider.set_value_no_signal(Settings.brightness)
	brightness_value.text = "%.2f" % Settings.brightness
	quality_option.selected = maxi(Settings.QUALITY_IDS.find(Settings.quality), 0)
	render_scale_option.selected = _render_scale_index(Settings.render_scale)
	window_size_option.selected = maxi(Settings.window_sizes.find(Settings.window_size), 0)
	fullscreen_toggle.set_pressed_no_signal(Settings.fullscreen)
	vsync_toggle.set_pressed_no_signal(Settings.vsync)
	motion_toggle.set_pressed_no_signal(Settings.camera_motion)
	breathing_toggle.set_pressed_no_signal(Settings.breathing)
	fps_toggle.set_pressed_no_signal(Settings.show_fps)

func _render_scale_index(value: float) -> int:
	for i in Settings.RENDER_SCALES.size():
		if absf(Settings.RENDER_SCALES[i] - value) < 0.001:
			return i
	return 0

func _on_breathing_toggled(toggled_on: bool) -> void:
	Settings.set_breathing(toggled_on)

func _on_motion_toggled(toggled_on: bool) -> void:
	Settings.set_camera_motion(toggled_on)
