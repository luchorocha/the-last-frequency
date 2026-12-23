extends SceneTree
## Menu, persistence and controls carried forward from the original prototype.
## Intro and arrival now precede Main. The radio is in the study and its first
## warning follows the fuse repair. Graphics and chapter tests cover those
## preset and story transitions separately.

const AudioTeardown = preload("res://scripts/audio_teardown.gd")
const MENU := "res://scenes/menu/main_menu.tscn"
const ARRIVAL := "res://scenes/main/arrival.tscn"
const ACTIONS := [
	"move_forward", "move_backward", "move_left", "move_right",
	"run", "interact", "flashlight", "fullscreen", "toggle_fps",
	"tune_left", "tune_right", "confirm", "cancel", "inspect", "skip", "pause",
	"rotate_left", "rotate_right", "zoom_in", "zoom_out",
]

var settings: Node
var failures: Array[String] = []

func _initialize() -> void:
	settings = root.get_node("Settings")
	# Captures call reset before _ready too. Never create a legacy fixture in
	# the real profile even if isolation regresses.
	if settings.config_path.is_empty() or settings.config_path == "user://settings.cfg" \
			or FileAccess.file_exists(settings.config_path):
		push_error("Tests require a fresh settings path before autoload startup")
		quit(1)
		return
	var old := ConfigFile.new()
	old.set_value("video", "version", 1)
	old.set_value("video", "brightness", 1.25)
	old.set_value("video", "window_size", Vector2i(1600, 900))
	old.set_value("video", "internal_size", Vector2i(426, 240))
	_check(old.save(settings.config_path) == OK, "Could not create migration fixture")
	_run.call_deferred()

func _run() -> void:
	_check_migration()
	await _check_menu()
	await process_frame
	var scene := (load(ARRIVAL) as PackedScene).instantiate()
	root.add_child(scene)
	await physics_frame
	await physics_frame
	await _check_controls(scene)
	if not await AudioTeardown.drain(self, scene):
		failures.append("Audio mixer did not advance")
	for detail in failures:
		push_error(detail)
	if failures.is_empty():
		print("[phase1] PASS")
	quit(int(not failures.is_empty()))

func _check_migration() -> void:
	_check(settings.brightness == 1.25 and settings.window_size == Vector2i(1600, 900),
			"Migration lost display preferences")
	_check(settings.render_scale == 1.0 and settings.quality == "medium",
			"Migration did not select native 3D and Medium")
	var saved := ConfigFile.new()
	_check(saved.load(settings.config_path) == OK and saved.get_value("video", "version") == 2
			and not saved.has_section_key("video", "internal_size"), "Migration was not persisted")
	settings.set_render_scale(0.33)
	settings.set_quality("ultra")
	settings.set_brightness(8.0)
	_check(settings.render_scale == 1.0 and settings.quality == "medium"
			and settings.brightness == 1.5, "Invalid video settings not sanitized")
	settings.reset_to_defaults()

func _check_menu() -> void:
	_check(ProjectSettings.get_setting("application/run/main_scene") == MENU, "Wrong boot scene")
	var menu := (load(MENU) as PackedScene).instantiate()
	_check(menu.get_node("Background").texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR,
			"Main menu background must keep linear filtering")
	root.add_child(menu)
	_check(menu.rain.playing and menu.rain.stream.loop and menu.rain.bus == &"Ambience",
			"Missing menu rain loop")
	_check(menu.play_button.pressed.is_connected(menu._on_play_pressed)
			and menu.INTRO_SCENE == "res://scenes/cinematics/intro.tscn", "Play must launch the intro")
	_check(menu.menu_panel.visible and not menu.config_panel.visible
			and menu.play_button.has_focus(), "Initial menu visibility and focus")
	var sounds := menu.sounds as AudioStreamPlayer
	_check(not sounds.playing and sounds.bus == &"Effects", "Menu made noise while loading settings")
	await process_frame
	_check(not sounds.playing, "Idle cursor triggered navigation")
	_tap(KEY_DOWN)
	await process_frame
	_check(menu.settings_button.has_focus() and sounds.playing and sounds.stream == sounds.MOVE,
			"Missing keyboard navigation sound")
	sounds.stop()
	var pointer := InputEventMouseMotion.new()
	pointer.position = menu.settings_button.get_global_rect().get_center()
	pointer.relative = Vector2(0, 15)
	root.push_input(pointer, true)
	_check(sounds.playing and sounds.stream == sounds.MOVE, "Missing pointer navigation sound")
	_tap(KEY_UP)
	await process_frame
	sounds.stop()
	_tap(KEY_DOWN)
	await process_frame
	_check(sounds.playing and sounds.stream == sounds.MOVE,
			"Stationary pointer silenced keyboard selection underneath it")
	var click := InputEventMouseButton.new()
	click.position = pointer.position
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	root.push_input(click, true)
	click.pressed = false
	root.push_input(click, true)
	await process_frame
	_check(sounds.playing and sounds.stream == sounds.SELECT and sounds.stream != sounds.MOVE,
			"Focus transfer masked selection sound")
	_check(menu.config_panel.visible and menu.quality_option.has_focus(),
			"Opening configuration did not transfer focus")
	_check(menu.quality_option.item_count == settings.QUALITY_IDS.size()
			and menu.quality_option.selected == settings.QUALITY_IDS.find(settings.quality)
			and menu.render_scale_option.item_count == settings.RENDER_SCALES.size()
			and menu.render_scale_option.selected == settings.RENDER_SCALES.find(settings.render_scale)
			and menu.window_size_option.item_count == settings.window_sizes.size()
			and menu.window_size_option.selected == settings.window_sizes.find(settings.window_size),
			"Configuration did not reflect the available settings and defaults")
	await process_frame
	sounds.stop()
	menu.brightness_slider.value = 1.3
	_check(sounds.playing and sounds.stream == sounds.MOVE, "Slider did not tick")
	menu.quality_option.item_selected.emit(2)
	_check(sounds.stream == sounds.SELECT, "Missing option selection sound")
	menu.render_scale_option.item_selected.emit(1)
	menu.window_size_option.item_selected.emit(0)
	menu.fullscreen_toggle.button_pressed = true
	# Discard the in-memory values without invoking setters to test a real reload.
	settings.brightness = 1.0
	settings.quality = "low"
	settings.render_scale = 1.0
	settings.window_size = Vector2i(1280, 720)
	settings.fullscreen = false
	settings.reload()
	_check(is_equal_approx(settings.brightness, 1.3) and menu.brightness_value.text == "1.30"
			and settings.quality == "high" and settings.render_scale == 0.75
			and settings.window_size == settings.window_sizes[0] and settings.fullscreen,
			"Configuration controls did not persist display preferences")
	_check(root.scaling_3d_scale == 0.75 and root.content_scale_size == Vector2i(1280, 720),
			"3D scale changed the UI reference size")
	_check(root.positional_shadow_atlas_size == 4096 and root.msaa_3d == Viewport.MSAA_DISABLED
			and root.screen_space_aa == Viewport.SCREEN_SPACE_AA_SMAA,
			"Menu selection did not reach the viewport")
	var advanced: Dictionary = menu.graphics_controls.controls
	_check(advanced.volumetric_fog.button_pressed and advanced.relief.selected == 2
			and advanced.rain_streaks.selected == 5, "High preset did not update advanced controls")
	advanced.volumetric_fog.button_pressed = false
	advanced.relief.item_selected.emit(0)
	settings.reload()
	var graphics := root.get_node("Graphics")
	_check(not graphics.profile.volumetric_fog and graphics.profile.relief == 0,
			"Manual overrides did not persist")
	menu.quality_option.item_selected.emit(2)
	_check(graphics.profile.volumetric_fog and graphics.profile.relief == 2,
			"Reselecting High did not clear overrides")
	_check_layout(menu.graphics_controls, menu.back_button)
	_tap(KEY_ESCAPE)
	_check(menu.rain.playing, "Rain interrupted by settings")
	_check(menu.menu_panel.visible and menu.settings_button.has_focus(), "Returning to settings button")
	settings.reset_to_defaults()
	menu.queue_free()

func _check_layout(columns: Control, back: Button) -> void:
	_check(back.get_parent().get_child(-1) == back and back.global_position.y >= columns.get_global_rect().end.y,
			"Volver must follow both settings columns")
	_check(root.get_visible_rect().encloses(back.get_global_rect()), "Volver is outside the viewport")

func _check_controls(scene: Node) -> void:
	for action in ACTIONS:
		_check(InputMap.has_action(action) and not InputMap.action_get_events(action).is_empty(),
				"Missing binding for " + action)
	var player := scene.get_node("Player") as CharacterBody3D
	var pivot := player.get_node("CameraPivot") as Node3D
	var ray := player.interaction_ray as RayCast3D
	_check(is_equal_approx(player.collision_shape.shape.height, player.player_height)
			and is_equal_approx(pivot.position.y, player.camera_height), "Incorrect body dimensions")
	_check(is_equal_approx(ray.target_position.length(), 2.5) and player.hud.is_in_group("message_ui"),
			"Interaction reach or message channel changed")
	pivot.apply_look(Vector2(200, -10000))
	_check(is_equal_approx(pivot.rotation.x, deg_to_rad(pivot.pitch_limit_degrees))
			and is_equal_approx(player.rotation.y, -200 * pivot.mouse_sensitivity),
			"Mouse look did not separate yaw from clamped pitch")
	pivot.apply_look(Vector2(-200, pivot.rotation.x / pivot.mouse_sensitivity))
	var walk := await _distance(player, false)
	var sprint := await _distance(player, true)
	_check(walk > 1.0 and sprint > walk * 1.3, "Unexpected walk/sprint distances")
	var prop := scene.get_node("ChapterOne/Workshop flashlight")
	var lens := prop.get_node("Lens") as MeshInstance3D
	var lens_material := lens.material_override as StandardMaterial3D
	_check(prop.find_children("*", "Light3D", true, false).is_empty()
			and lens_material != null and not lens_material.emission_enabled,
			"Workshop flashlight is lit before the player turns it on")
	var flash := player.get_node("CameraPivot/Camera3D/Flashlight")
	_tap(KEY_F)
	_check(not flash.visible, "Flashlight available before pickup")
	prop.interact(player)
	_check(not flash.visible and player.hud.active_message_text.contains("[F]"),
			"Pickup did not leave the flashlight off and show its tip")
	_tap(KEY_F)
	_check(flash.visible and not player.hud.message_label.visible,
			"F did not turn on the light and clear the tip")
	_tap(KEY_F)
	_check(not flash.visible, "F did not turn off the flashlight")
	_tap(KEY_ESCAPE)
	var pause := scene.get_node("PauseMenu")
	_check(paused and pause.continue_button.has_focus(), "Esc did not pause")
	await process_frame
	_tap(KEY_DOWN)
	await process_frame
	_check(pause.settings_button.has_focus() and pause.sounds.playing
			and pause.sounds.stream == pause.sounds.MOVE, "Silent pause menu navigation")
	pause.settings_button.pressed.emit()
	await process_frame
	await process_frame
	_check_layout(pause.graphics_controls, pause.settings_content.get_node("SettingsBox/SettingsBackButton"))
	pause.quality_option.item_selected.emit(0)
	_check(not pause.graphics_controls.controls.shadows.button_pressed and not root.get_node("Graphics").profile.shadows,
			"Paused preset did not update controls and renderer")
	pause.quality_option.item_selected.emit(1)
	_tap(KEY_ESCAPE)
	_check(paused and pause.settings_button.has_focus() and not pause.settings_content.visible,
			"Esc should return to the pause menu")
	settings.set_fullscreen(false)
	_tap(KEY_F11)
	_tap(KEY_F3)
	_check(settings.fullscreen and settings.show_fps and player.hud.fps_label.visible,
			"Display hotkeys stopped while paused")
	_tap(KEY_F11)
	_tap(KEY_F3)
	pause.continue_button.pressed.emit()
	_check(pause.sounds.stream == pause.sounds.SELECT, "Missing resume sound")
	_check(not paused and not settings.fullscreen and not settings.show_fps,
			"Resume or display hotkey restoration failed")

	var radio := scene.get_node("ChapterOne/HiddenShortwaveRadio") as Radio
	player.position = Vector3(.65, 0, -9.25)
	player.velocity = Vector3.ZERO
	ray.look_at(radio.get_node("CollisionShape3D").global_position)
	await physics_frame
	await physics_frame
	await physics_frame
	_check(ray.get_collider() == radio and player.hud.prompt_label.text == "[E] " + radio.interaction_text,
			"Missing in-range prompt for the study radio")
	# A changed binding must update an already visible interaction prompt.
	var original := InputMap.action_get_events("interact")
	var alternate := InputEventKey.new()
	alternate.keycode = KEY_G
	InputMap.action_erase_events("interact")
	InputMap.action_add_event("interact", alternate)
	await physics_frame
	_check(player.hud.prompt_label.text == "[G] " + radio.interaction_text, "Stale interaction key")
	InputMap.action_erase_events("interact")
	for event in original:
		InputMap.action_add_event("interact", event)
	_key(KEY_E, true)
	_key(KEY_E, true, true)
	for frame in 65:
		await physics_frame
	_key(KEY_E, false)
	_check(radio.activation_count == 1 and player.hud.active_message_text.contains("apagado"),
			"Held interaction must examine the unpowered radio only once")

func _distance(player: CharacterBody3D, sprint: bool) -> float:
	var start := player.position
	if sprint:
		Input.action_press("run")
	Input.action_press("move_forward")
	for frame in 60:
		await physics_frame
	Input.action_release("move_forward")
	Input.action_release("run")
	var distance := start.distance_to(player.position)
	for frame in 30:
		await physics_frame
	return distance

func _key(code: Key, down: bool, echo := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	event.echo = echo
	root.push_input(event)

func _tap(code: Key) -> void:
	_key(code, true)
	_key(code, false)

func _check(ok: bool, detail: String) -> void:
	if not ok:
		failures.append(detail)
