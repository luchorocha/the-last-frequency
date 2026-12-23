extends CanvasLayer
## In-game pause menu. Esc opens it and freezes the world (Continuar or
## Esc resumes), Menú principal discards the run and returns to the boot
## menu, Salir quits the game. Runs with PROCESS_MODE_ALWAYS so it keeps
## receiving input while the tree is paused.

const MENU_SCENE := "res://scenes/menu/main_menu.tscn"

var sounds := MenuSounds.new()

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
@onready var breathing_toggle: CheckButton = $Panel/SettingsCenter/SettingsBox/MotionRow/BreathingToggle
@onready var fps_toggle: CheckButton = $Panel/SettingsCenter/SettingsBox/FpsRow/FpsToggle
var graphics_controls := preload("res://scripts/menu/graphics_controls.gd").new()

var is_open := false
var chapter_finished := false

func _ready() -> void:
	_populate_settings_options()
	graphics_controls.setup($Panel/SettingsCenter/SettingsBox, quality_option)
	_sync_settings_controls()
	Settings.changed.connect(_sync_settings_controls)
	add_child(sounds)

func _input(event: InputEvent) -> void:
	if not is_open or not (event.is_action_pressed("cancel") or event.is_action_pressed("pause")):
		return
	sounds.confirm()
	if settings_content.visible:
		_on_settings_back_pressed()
	else:
		close()
	get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if not is_open and event.is_action_pressed("pause") and not get_tree().has_group("modal_interaction"):
		open()
		get_viewport().set_input_as_handled()

func show_chapter_end() -> void:
	chapter_finished = true
	$Panel/Center/ContentCenter/Box/Title.text = "Fin de la demo"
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
	for size: Vector2i in Settings.window_sizes:
		window_size_option.add_item("%dx%d" % [size.x, size.y])

func _sync_settings_controls() -> void:
	brightness_slider.set_value_no_signal(Settings.brightness)
	brightness_value.text = "%.2f" % Settings.brightness
	quality_option.select(maxi(Settings.QUALITY_IDS.find(Settings.quality), 0))
	render_scale_option.select(_render_scale_index(Settings.render_scale))
	window_size_option.select(maxi(Settings.window_sizes.find(Settings.window_size), 0))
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
	if index >= 0 and index < Settings.window_sizes.size():
		Settings.set_window_size(Settings.window_sizes[index])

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

func _on_breathing_toggled(toggled_on: bool) -> void:
	Settings.set_breathing(toggled_on)

func _on_motion_toggled(toggled_on: bool) -> void:
	Settings.set_camera_motion(toggled_on)
