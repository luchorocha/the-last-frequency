extends Control
## Main menu: the entry point of the game. Offers "Jugar" (start the
## prototype) and "Configuración" (brightness and resolution settings).

const GAME_SCENE := "res://scenes/main/main.tscn"

@onready var menu_panel: Control = $MenuPanel
@onready var config_panel: Control = $ConfigPanel
@onready var play_button: Button = $MenuPanel/MenuCenter/MenuBox/PlayButton
@onready var settings_button: Button = $MenuPanel/MenuCenter/MenuBox/SettingsButton
@onready var brightness_slider: HSlider = $ConfigPanel/ConfigBox/BrightnessRow/BrightnessSlider
@onready var brightness_value: Label = $ConfigPanel/ConfigBox/BrightnessRow/BrightnessValue
@onready var window_size_option: OptionButton = $ConfigPanel/ConfigBox/WindowRow/WindowSizeOption
@onready var internal_size_option: OptionButton = $ConfigPanel/ConfigBox/InternalRow/InternalSizeOption
@onready var fullscreen_toggle: CheckButton = $ConfigPanel/ConfigBox/FullscreenRow/FullscreenToggle
@onready var back_button: Button = $ConfigPanel/ConfigBox/BackButton

func _ready() -> void:
	_populate_resolution_options()
	_sync_controls_from_settings()
	play_button.grab_focus()

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(GAME_SCENE)

func _on_settings_pressed() -> void:
	menu_panel.visible = false
	config_panel.visible = true
	brightness_slider.grab_focus()

func _on_back_pressed() -> void:
	config_panel.visible = false
	menu_panel.visible = true
	settings_button.grab_focus()

func _on_brightness_changed(value: float) -> void:
	Settings.set_brightness(value)
	brightness_value.text = "%.2f" % value

func _on_window_size_selected(index: int) -> void:
	if index < 0 or index >= Settings.WINDOW_SIZES.size():
		return
	Settings.set_window_size(Settings.WINDOW_SIZES[index])

func _on_internal_size_selected(index: int) -> void:
	if index < 0 or index >= Settings.INTERNAL_SIZES.size():
		return
	Settings.set_internal_size(Settings.INTERNAL_SIZES[index])

func _on_fullscreen_toggled(toggled_on: bool) -> void:
	Settings.set_fullscreen(toggled_on)

func _populate_resolution_options() -> void:
	for size: Vector2i in Settings.WINDOW_SIZES:
		window_size_option.add_item("%dx%d" % [size.x, size.y])
	for size: Vector2i in Settings.INTERNAL_SIZES:
		internal_size_option.add_item("%dx%d" % [size.x, size.y])

func _sync_controls_from_settings() -> void:
	brightness_slider.value = Settings.brightness
	brightness_value.text = "%.2f" % Settings.brightness
	window_size_option.selected = maxi(Settings.WINDOW_SIZES.find(Settings.window_size), 0)
	internal_size_option.selected = maxi(Settings.INTERNAL_SIZES.find(Settings.internal_size), 0)
	fullscreen_toggle.button_pressed = Settings.fullscreen
