extends SceneTree
## Sprint 01 acceptance check (runs headless, no window needed):
##
##   godot --headless --path . --fixed-fps 60 -s res://tests/phase1_check.gd
##
## Verifies: the game boots into the main menu (Jugar/Configuración) with a
## working configuration screen (brightness, graphics quality, 3D render
## scale, window resolution, fullscreen), the settings manager applies,
## validates, persists and migrates every setting, the Graphics controller
## applies viewport/environment quality presets, the game scene pauses on Esc
## with resume/main-menu/quit actions and an F11 fullscreen hotkey, the main
## scene loads with no missing resources, the modular player scene matches
## the spec, the radio interactable honors the interaction contract, every
## input action is bound, and the existing controls work (WASD movement,
## sprint, flashlight toggle, E interaction).
## Exits with code 0 when every check passes, 1 otherwise.

const MAIN_SCENE := "res://scenes/main/main.tscn"
const MENU_SCENE := "res://scenes/menu/main_menu.tscn"
const PLAYER_SCENE := "res://scenes/player/player.tscn"
const RADIO_SCENE := "res://scenes/interactables/radio.tscn"
const RADIO_MESSAGE := "No deberías haber vuelto."
const SETTINGS_SCRIPT := "res://scripts/settings.gd"
const REQUIRED_ACTIONS: Array[String] = [
	"move_forward", "move_backward", "move_left", "move_right",
	"run", "interact", "flashlight", "ui_cancel", "fullscreen",
]

const WALK_FRAMES := 60
const SETTLE_FRAMES := 15
const SPRINT_FRAMES := 60
const MIN_WALK_DIST := 1.0
const SPRINT_RATIO := 1.3

var failures: Array[String] = []
var main: Node3D
var player: CharacterBody3D
var radio: Node3D
var camera: Camera3D
var flashlight: SpotLight3D
var ray: RayCast3D

var phase := 0
var frames := 0
var setup_done := false
var ready_wait := 0
var settings_checked := false
var menu_phase := 0
var menu_node: Control
var player_scene_node: Node3D
var player_scene_phase := 0
var radio_scene_node: Node3D
var radio_scene_phase := 0

## Stands in for the HUD so the radio's message dispatch can be asserted
## without a full player in the scene.
class MessageSpy extends Node:
	var messages: Array[String] = []
	var durations: Array[float] = []

	func show_message(text: String, duration: float = -1.0) -> void:
		messages.append(text)
		durations.append(duration)

var walk_from := Vector2.ZERO
var walk_dist := 0.0
var sprint_dist := 0.0
var flashlight_original := true
var radio_activation_baseline := 0

func _initialize() -> void:
	var packed: Resource = load(MAIN_SCENE)
	if packed == null or not (packed is PackedScene):
		failures.append("main.tscn failed to load (missing resource or parse error)")
		_finish()
		return
	main = packed.instantiate()
	root.add_child(main)
	print("[phase1] main scene instantiated")

func _process(_delta: float) -> bool:
	if not settings_checked:
		settings_checked = true
		_verify_settings()
		return false
	if menu_phase == 0:
		_start_menu_check()
		return false
	if menu_phase == 1:
		# _ready has run by now (deferred one frame after entering the tree).
		_verify_menu()
		if menu_node != null:
			menu_node.queue_free()
		menu_phase = 2
		return false
	if player_scene_phase == 0:
		_start_player_scene_check()
		return false
	if player_scene_phase == 1:
		# _ready has run by now (deferred one frame after entering the tree).
		_verify_player_scene()
		player_scene_node.queue_free()
		player_scene_phase = 2
		return false
	if player_scene_phase == 2:
		if radio_scene_phase == 0:
			_start_radio_scene_check()
		else:
			if radio_scene_node != null:
				_verify_radio_scene()
				radio_scene_node.queue_free()
			player_scene_phase = 3
		return false
	if not setup_done:
		# The main scene builds its nodes in _ready, which is deferred until
		# the tree has processed at least once.
		player = main.get_node_or_null("Player") as CharacterBody3D
		if player == null:
			ready_wait += 1
			if ready_wait > 30:
				failures.append("Player (CharacterBody3D) never appeared in main scene")
				_finish()
				return true
			return false
		_run_setup()
		return false
	if phase == 0:
		return false

	frames += 1
	match phase:
		1: # WASD walk for WALK_FRAMES frames
			if frames >= WALK_FRAMES:
				walk_dist = walk_from.distance_to(Vector2(player.position.x, player.position.z))
				_hold("move_forward", false)
				print("[phase1] walk distance over ", WALK_FRAMES, " frames = ", snappedf(walk_dist, 0.001), " m")
				if walk_dist < MIN_WALK_DIST:
					failures.append("Movement too small while holding W: %0.3f m (expected >= %0.1f m)" % [walk_dist, MIN_WALK_DIST])
				phase = 2
				frames = 0
		2: # let the controller decelerate
			if frames >= SETTLE_FRAMES:
				walk_from = Vector2(player.position.x, player.position.z)
				_hold("run", true)
				_hold("move_forward", true)
				phase = 3
				frames = 0
		3: # sprint for SPRINT_FRAMES frames
			if frames >= SPRINT_FRAMES:
				sprint_dist = walk_from.distance_to(Vector2(player.position.x, player.position.z))
				_hold("move_forward", false)
				_hold("run", false)
				print("[phase1] sprint distance over ", SPRINT_FRAMES, " frames = ", snappedf(sprint_dist, 0.001), " m")
				if sprint_dist < walk_dist * SPRINT_RATIO:
					failures.append("Sprint not faster than walk: sprint=%0.3f m walk=%0.3f m (expected ratio >= %0.1f)" % [sprint_dist, walk_dist, SPRINT_RATIO])
				phase = 4
				frames = 0
		4: # flashlight toggle with F
			if frames >= 5:
				_tap_key(KEY_F)
				phase = 5
				frames = 0
		5:
			if frames >= 5:
				if flashlight.visible == flashlight_original:
					failures.append("Flashlight did not toggle on F press (visible=%s)" % str(flashlight.visible))
				else:
					print("[phase1] flashlight toggled by F: visible=", flashlight.visible)
				_tap_key(KEY_F) # restore original state
				phase = 6
				frames = 0
		6: # place the player in front of the radio
			if frames >= 5:
				_setup_radio_interaction()
				phase = 7
				frames = 0
		7: # contextual prompt must appear while aimed at the radio
			if frames >= 5:
				_assert_prompt_in_range()
				_press_key(KEY_E) # key stays held for the rest of the test
				# stop() in the same frame as play(): the stream is only
				# registered with the audio server on the next physics step,
				# and the headless dummy driver never completes removals,
				# which would leak the WAV + playback pair at exit.
				var sp := radio.get_node_or_null("StaticPlayer") as AudioStreamPlayer3D
				if sp != null:
					sp.stop()
				phase = 8
				frames = 0
		8: # first interaction: the narrative message must be on screen
			if frames >= 5:
				_assert_radio_message()
				phase = 9
				frames = 0
		9: # E has been held for over a second: must not activate a second time
			if frames >= 65:
				var radio_obj := radio as Radio
				if radio_obj == null or radio_obj.activation_count != radio_activation_baseline + 1:
					failures.append("Radio re-triggered while E held: %s activations (expected %d)" % [
							str(radio_obj.activation_count) if radio_obj != null else "n/a",
							radio_activation_baseline + 1])
				else:
					print("[phase1] single activation while E held for 65 frames")
				_release_key(KEY_E)
				_press_key(KEY_ESCAPE) # open the pause menu
				phase = 10
				frames = 0
		10: # Esc must open the pause menu and freeze the world
			if frames >= 3:
				_assert_pause_open()
				_press_key(KEY_F11) # hotkey must work while the tree is paused
				_release_key(KEY_ESCAPE)
				_press_key(KEY_ESCAPE) # close the menu again
				phase = 11
				frames = 0
		11: # F11 toggled fullscreen while paused; a second Esc resumes
			if frames >= 3:
				var settings := root.get_node_or_null("Settings")
				if settings == null or settings.get("fullscreen") != true:
					failures.append("F11 did not toggle fullscreen while paused")
				else:
					print("[phase1] F11 toggled fullscreen while paused")
					settings.call("set_fullscreen", false) # leave defaults behind
				_release_key(KEY_F11)
				_assert_pause_closed()
				_release_key(KEY_ESCAPE)
				phase = 12
				frames = 0
		12:
			_finish()
			return true
	return false

func _start_menu_check() -> void:
	var packed: Resource = load(MENU_SCENE)
	if packed == null or not (packed is PackedScene):
		failures.append("main_menu.tscn failed to load (missing resource or parse error)")
		menu_phase = 2
		return
	menu_node = packed.instantiate()
	root.add_child(menu_node)
	menu_phase = 1

## Main menu: boots the game, opens the configuration screen, and drives
## the Settings manager from its controls.
func _verify_menu() -> void:
	# The game must boot into the menu, not straight into the room.
	var boot: String = ProjectSettings.get_setting("application/run/main_scene", "")
	if boot != MENU_SCENE:
		failures.append("main_scene is '%s' (expected the menu '%s')" % [boot, MENU_SCENE])

	var settings: Node = root.get_node_or_null("Settings")
	if settings == null:
		failures.append("Settings autoload missing while checking the menu")
		return
	if menu_node == null:
		return

	var menu_panel: Control = menu_node.get_node_or_null("MenuPanel")
	var config_panel: Control = menu_node.get_node_or_null("ConfigPanel")
	var play: Button = menu_node.get_node_or_null("MenuPanel/MenuBox/PlayButton")
	var settings_btn: Button = menu_node.get_node_or_null("MenuPanel/MenuBox/SettingsButton")
	var back: Button = menu_node.get_node_or_null("ConfigPanel/ConfigBox/BackButton")
	var slider: HSlider = menu_node.get_node_or_null("ConfigPanel/ConfigBox/BrightnessRow/BrightnessSlider")
	var value_label: Label = menu_node.get_node_or_null("ConfigPanel/ConfigBox/BrightnessRow/BrightnessValue")
	var win_opt: OptionButton = menu_node.get_node_or_null("ConfigPanel/ConfigBox/WindowRow/WindowSizeOption")
	var quality_opt: OptionButton = menu_node.get_node_or_null("ConfigPanel/ConfigBox/QualityRow/QualityOption")
	var render_opt: OptionButton = menu_node.get_node_or_null("ConfigPanel/ConfigBox/RenderRow/RenderScaleOption")
	var fs_toggle: CheckButton = menu_node.get_node_or_null("ConfigPanel/ConfigBox/FullscreenRow/FullscreenToggle")
	if menu_panel == null or config_panel == null or play == null or settings_btn == null \
			or back == null or slider == null or value_label == null \
			or win_opt == null or quality_opt == null or render_opt == null \
			or fs_toggle == null:
		failures.append("main_menu.tscn is missing menu or configuration controls")
		return

	# Boot state: main menu visible, configuration hidden.
	if not menu_panel.visible:
		failures.append("Main menu panel hidden at boot")
	if config_panel.visible:
		failures.append("Configuration panel visible at boot")

	# Spanish UI labels.
	if play.text != "Jugar":
		failures.append("Play button label wrong (got '%s')" % play.text)
	if settings_btn.text != "Configuración":
		failures.append("Settings button label wrong (got '%s')" % settings_btn.text)
	if back.text != "Volver":
		failures.append("Back button label wrong (got '%s')" % back.text)

	# Brightness slider range and preset-driven resolution/quality options.
	if slider.min_value != 0.5 or slider.max_value != 1.5:
		failures.append("Brightness slider range wrong (%s..%s)" % [str(slider.min_value), str(slider.max_value)])
	var settings_constants: Dictionary = (load(SETTINGS_SCRIPT) as Script).get_script_constant_map()
	var window_sizes: Array = settings_constants.get("WINDOW_SIZES", [])
	var render_scales: Array = settings_constants.get("RENDER_SCALES", [])
	var quality_ids: Array = settings_constants.get("QUALITY_IDS", [])
	if win_opt.item_count != window_sizes.size():
		failures.append("Window resolution options %d (expected %d)" % [win_opt.item_count, window_sizes.size()])
	if render_opt.item_count != render_scales.size():
		failures.append("3D resolution options %d (expected %d)" % [render_opt.item_count, render_scales.size()])
	if quality_opt.item_count != quality_ids.size():
		failures.append("Quality options %d (expected %d)" % [quality_opt.item_count, quality_ids.size()])
	if win_opt.selected != 1:
		failures.append("Default window resolution not preselected (got index %d)" % win_opt.selected)
	if render_opt.selected != 0 or render_opt.get_item_text(0) != "Nativa (100%)":
		failures.append("Default render scale not native (index %d text '%s')" % [
				render_opt.selected, render_opt.get_item_text(0) if render_opt.item_count > 0 else ""])
	if quality_opt.selected != 1 or quality_opt.get_item_text(1) != "Media":
		failures.append("Default quality not 'Media' (index %d text '%s')" % [
				quality_opt.selected, quality_opt.get_item_text(1) if quality_opt.item_count > 1 else ""])

	# Every control is wired to the menu script.
	if play.pressed.get_connections().is_empty():
		failures.append("Jugar button is not wired")
	if settings_btn.pressed.get_connections().is_empty():
		failures.append("Configuración button is not wired")
	if back.pressed.get_connections().is_empty():
		failures.append("Volver button is not wired")
	if slider.value_changed.get_connections().is_empty():
		failures.append("Brightness slider is not wired")
	if win_opt.item_selected.get_connections().is_empty():
		failures.append("Window resolution option is not wired")
	if quality_opt.item_selected.get_connections().is_empty():
		failures.append("Quality option is not wired")
	if render_opt.item_selected.get_connections().is_empty():
		failures.append("3D resolution option is not wired")
	if fs_toggle.toggled.get_connections().is_empty():
		failures.append("Fullscreen toggle is not wired")
	if fs_toggle.button_pressed:
		failures.append("Fullscreen toggle not synced to the default (windowed)")

	# Jugar must point at the real game scene.
	var menu_constants: Dictionary = (menu_node.get_script() as Script).get_script_constant_map()
	if menu_constants.get("GAME_SCENE", "") != MAIN_SCENE:
		failures.append("GAME_SCENE is '%s' (expected '%s')" % [str(menu_constants.get("GAME_SCENE", "")), MAIN_SCENE])

	# Navigation: Configuración opens the configuration screen.
	settings_btn.pressed.emit()
	if menu_panel.visible or not config_panel.visible:
		failures.append("Configuración button did not open the configuration screen")

	# Brightness: slider -> Settings -> world environment -> persistence.
	slider.value_changed.emit(1.3)
	if absf(float(settings.get("brightness")) - 1.3) > 0.001:
		failures.append("Brightness slider did not update Settings (got %s)" % str(settings.get("brightness")))
	if value_label.text != "1.30":
		failures.append("Brightness value label wrong (got '%s')" % value_label.text)
	var env := _world_environment()
	if env == null or env.environment == null:
		failures.append("No WorldEnvironment to receive menu brightness")
	elif absf(env.environment.adjustment_brightness - 1.3) > 0.001:
		failures.append("Menu brightness not applied to world (got %s)" % str(env.environment.adjustment_brightness))

	# Graphics quality: option -> Settings -> viewport/environment profile.
	quality_opt.item_selected.emit(2)
	if settings.get("quality") != "high":
		failures.append("Quality option did not update Settings (got %s)" % str(settings.get("quality")))
	if root.msaa_3d != Viewport.MSAA_2X or root.positional_shadow_atlas_size != 8192:
		failures.append("Quality option did not reach the viewport (msaa=%d atlas=%d)" % [
				root.msaa_3d, root.positional_shadow_atlas_size])

	# 3D resolution: option -> Settings -> root viewport scaling, never the UI.
	render_opt.item_selected.emit(2)
	if settings.get("render_scale") != 0.5:
		failures.append("Render scale option did not update Settings (got %s)" % str(settings.get("render_scale")))
	if not is_equal_approx(root.scaling_3d_scale, 0.5):
		failures.append("Render scale option did not scale 3D (got %s)" % str(root.scaling_3d_scale))
	if not is_equal_approx(root.content_scale_size.x, 1280.0) or not is_equal_approx(root.content_scale_size.y, 720.0):
		failures.append("3D render scale altered the UI reference size (got %s)" % str(root.content_scale_size))

	# Window resolution: option -> Settings -> OS window.
	win_opt.item_selected.emit(0)
	if settings.get("window_size") != Vector2i(960, 540):
		failures.append("Window option did not update Settings (got %s)" % str(settings.get("window_size")))
	if DisplayServer.window_get_size() != Vector2i(960, 540):
		failures.append("Window option did not resize the OS window (got %s)" % str(DisplayServer.window_get_size()))

	# Fullscreen: toggle -> Settings -> persistence.
	fs_toggle.toggled.emit(true)
	if settings.get("fullscreen") != true:
		failures.append("Fullscreen toggle did not update Settings (got %s)" % str(settings.get("fullscreen")))
	var fs_cfg := ConfigFile.new()
	if fs_cfg.load("user://settings.cfg") != OK or bool(fs_cfg.get_value("video", "fullscreen", false)) != true:
		failures.append("Fullscreen not persisted from the configuration screen")

	# Navigation: Volver returns to the main menu.
	back.pressed.emit()
	if not menu_panel.visible or config_panel.visible:
		failures.append("Volver button did not return to the main menu")

	# Leave defaults behind for the rest of the run and the next boot.
	settings.call("reset_to_defaults")
	if settings.get("brightness") != 1.0 or settings.get("window_size") != Vector2i(1280, 720) \
			or settings.get("render_scale") != 1.0 or settings.get("quality") != "medium" \
			or settings.get("fullscreen") != false:
		failures.append("Menu checks did not restore default settings")
	if DisplayServer.window_get_size() != Vector2i(1280, 720):
		failures.append("Menu checks did not restore the OS window size")
	if not is_equal_approx(root.scaling_3d_scale, 1.0):
		failures.append("Menu checks did not restore native 3D rendering")
	if env != null and env.environment != null and absf(env.environment.adjustment_brightness - 1.0) > 0.001:
		failures.append("Menu checks did not restore world brightness")
	print("[phase1] menu checks done (boot scene, navigation, quality/render/window controls)")

## Settings autoload + Graphics controller: brightness must reach the world
## environment, quality presets must reach the viewport/environment/probe/
## post-FX, 3D render scale must stay independent, and everything must
## survive save/load and migrate from the old fixed-resolution config.
func _verify_settings() -> void:
	var settings: Node = root.get_node_or_null("Settings")
	if settings == null:
		failures.append("Settings autoload missing (expected Settings=\"*%s\")" % SETTINGS_SCRIPT)
		return
	var graphics: Node = root.get_node_or_null("Graphics")
	if graphics == null:
		failures.append("Graphics autoload missing (expected Graphics=\"*res://scripts/graphics/graphics.gd\")")
		return
	# Start from known defaults: persistence must not leak between runs.
	settings.call("reset_to_defaults")
	if settings.get("quality") != "medium" or settings.get("render_scale") != 1.0:
		failures.append("Default quality/render scale wrong (quality=%s render=%s)" % [
				str(settings.get("quality")), str(settings.get("render_scale"))])

	# Brightness applies to the game world and is persisted.
	settings.call("set_brightness", 1.3)
	var env := _world_environment()
	if env == null or env.environment == null:
		failures.append("Main scene has no WorldEnvironment to receive brightness")
	else:
		if not env.environment.adjustment_enabled:
			failures.append("Graphics did not enable environment adjustment")
		if absf(env.environment.adjustment_brightness - 1.3) > 0.001:
			failures.append("Brightness not applied to world environment (got %s)" % str(env.environment.adjustment_brightness))
	var cfg := ConfigFile.new()
	if cfg.load("user://settings.cfg") != OK:
		failures.append("settings.cfg was not written")
	elif absf(float(cfg.get_value("video", "brightness", -1.0)) - 1.3) > 0.001:
		failures.append("Brightness not persisted (got %s)" % str(cfg.get_value("video", "brightness", -1.0)))

	# A WorldEnvironment added later (the game scene after the menu) must
	# pick up the current brightness and quality switches.
	settings.call("set_brightness", 1.4)
	var late_env := WorldEnvironment.new()
	late_env.environment = Environment.new()
	main.add_child(late_env)
	if absf(late_env.environment.adjustment_brightness - 1.4) > 0.001:
		failures.append("Late WorldEnvironment did not receive brightness (got %s)" % str(late_env.environment.adjustment_brightness))
	if not late_env.environment.ssao_enabled or not late_env.environment.glow_enabled:
		failures.append("Late WorldEnvironment did not receive the quality profile")
	late_env.queue_free()

	# 3D render scale changes viewport 3D scaling only, never the UI layout
	# or the quality preset.
	settings.call("set_render_scale", 0.75)
	if settings.get("render_scale") != 0.75:
		failures.append("render_scale not stored (got %s)" % str(settings.get("render_scale")))
	if not is_equal_approx(root.scaling_3d_scale, 0.75):
		failures.append("Render scale not applied to the viewport (got %s)" % str(root.scaling_3d_scale))
	if settings.get("quality") != "medium":
		failures.append("Changing render scale altered the quality preset (got %s)" % str(settings.get("quality")))
	if not is_equal_approx(root.content_scale_size.x, 1280.0) or not is_equal_approx(root.content_scale_size.y, 720.0):
		failures.append("Render scale altered the UI reference size (got %s)" % str(root.content_scale_size))
	cfg.load("user://settings.cfg")
	if absf(float(cfg.get_value("video", "render_scale", -1.0)) - 0.75) > 0.001:
		failures.append("render_scale not persisted (got %s)" % str(cfg.get_value("video", "render_scale", -1.0)))

	# Low quality: disable expensive features but keep the same resolution.
	settings.call("set_quality", "low")
	var probe := main.get_node_or_null("LightingRig/ReflectionProbe") as ReflectionProbe
	var post_material := _post_fx_material()
	if root.msaa_3d != Viewport.MSAA_DISABLED or root.positional_shadow_atlas_size != 2048:
		failures.append("Low quality viewport profile wrong (msaa=%d atlas=%d)" % [
				root.msaa_3d, root.positional_shadow_atlas_size])
	if env != null and env.environment != null:
		if env.environment.ssao_enabled or env.environment.glow_enabled or env.environment.volumetric_fog_enabled:
			failures.append("Low quality left expensive environment effects enabled")
	if probe == null:
		failures.append("Main scene is missing the reflection probe")
	elif probe.visible:
		failures.append("Low quality left the reflection probe visible")
	if post_material == null:
		failures.append("PostFX overlay shader material missing")
	elif absf(float(post_material.get_shader_parameter("grain_strength"))) > 0.0001:
		failures.append("Low quality did not disable film grain")
	if settings.get("render_scale") != 0.75 or not is_equal_approx(root.scaling_3d_scale, 0.75):
		failures.append("Low quality silently changed the 3D resolution")
	cfg.load("user://settings.cfg")
	if str(cfg.get_value("video", "quality", "")) != "low":
		failures.append("quality not persisted (got '%s')" % str(cfg.get_value("video", "quality", "")))

	# High quality: more MSAA/shadow resolution, all effects back on.
	settings.call("set_quality", "high")
	if root.msaa_3d != Viewport.MSAA_2X or root.positional_shadow_atlas_size != 8192:
		failures.append("High quality viewport profile wrong (msaa=%d atlas=%d)" % [
				root.msaa_3d, root.positional_shadow_atlas_size])
	if env != null and env.environment != null:
		if not env.environment.ssao_enabled or not env.environment.glow_enabled \
				or not env.environment.volumetric_fog_enabled:
			failures.append("High quality did not enable all environment effects")
	if probe != null and not probe.visible:
		failures.append("High quality did not enable the reflection probe")
	if post_material != null and float(post_material.get_shader_parameter("grain_strength")) <= 0.0:
		failures.append("High quality did not configure film grain")
	if not is_equal_approx(root.scaling_3d_scale, 0.75):
		failures.append("Quality change silently altered the 3D resolution")

	# Invalid values are sanitized instead of corrupting state.
	settings.call("set_quality", "ultra")
	if settings.get("quality") != "medium":
		failures.append("Invalid quality was not sanitized (got %s)" % str(settings.get("quality")))
	settings.call("set_render_scale", 0.33)
	if settings.get("render_scale") != 1.0:
		failures.append("Invalid render scale was not sanitized (got %s)" % str(settings.get("render_scale")))
	if not is_equal_approx(root.scaling_3d_scale, 1.0):
		failures.append("Sanitized render scale not applied (got %s)" % str(root.scaling_3d_scale))

	# Window resolution reaches the OS window.
	settings.call("set_window_size", Vector2i(960, 540))
	if settings.get("window_size") != Vector2i(960, 540):
		failures.append("window_size not stored (got %s)" % str(settings.get("window_size")))
	if DisplayServer.window_get_size() != Vector2i(960, 540):
		failures.append("Window resolution not applied (got %s)" % str(DisplayServer.window_get_size()))

	# Fullscreen flag is stored and persisted. The headless DisplayServer
	# cannot observe the real window mode (verified windowed instead).
	settings.call("set_fullscreen", true)
	if settings.get("fullscreen") != true:
		failures.append("fullscreen flag not stored (got %s)" % str(settings.get("fullscreen")))
	if cfg.load("user://settings.cfg") != OK or bool(cfg.get_value("video", "fullscreen", false)) != true:
		failures.append("fullscreen not persisted to settings.cfg")

	# Version-1 configuration migration: keep display preferences, discard
	# the old fixed internal resolution and start on native/medium.
	settings.call("reset_to_defaults")
	var old_cfg := ConfigFile.new()
	old_cfg.set_value("video", "version", 1)
	old_cfg.set_value("video", "brightness", 1.25)
	old_cfg.set_value("video", "window_size", Vector2i(1600, 900))
	old_cfg.set_value("video", "internal_size", Vector2i(426, 240))
	old_cfg.set_value("video", "fullscreen", false)
	if old_cfg.save("user://settings.cfg") != OK:
		failures.append("Could not write legacy settings fixture")
	settings.call("reload")
	if settings.get("brightness") != 1.25:
		failures.append("Migration lost brightness (got %s)" % str(settings.get("brightness")))
	if settings.get("window_size") != Vector2i(1600, 900):
		failures.append("Migration lost window size (got %s)" % str(settings.get("window_size")))
	if settings.get("render_scale") != 1.0 or settings.get("quality") != "medium":
		failures.append("Migration did not reset to native/medium (render=%s quality=%s)" % [
				str(settings.get("render_scale")), str(settings.get("quality"))])
	var migrated := ConfigFile.new()
	if migrated.load("user://settings.cfg") != OK:
		failures.append("Migrated settings.cfg was not written")
	else:
		if int(migrated.get_value("video", "version", 0)) != 2:
			failures.append("Migration did not write config version 2")
		if migrated.has_section_key("video", "internal_size"):
			failures.append("Migration left the obsolete internal_size key behind")

	# Restore defaults so the rest of the run (and the next boot) is clean.
	settings.call("reset_to_defaults")
	if settings.get("brightness") != 1.0:
		failures.append("reset_to_defaults did not restore brightness")
	if settings.get("window_size") != Vector2i(1280, 720):
		failures.append("reset_to_defaults did not restore window size")
	if settings.get("render_scale") != 1.0:
		failures.append("reset_to_defaults did not restore native 3D rendering")
	if settings.get("quality") != "medium":
		failures.append("reset_to_defaults did not restore medium quality")
	if settings.get("fullscreen") != false:
		failures.append("reset_to_defaults did not restore windowed mode")
	if DisplayServer.window_get_size() != Vector2i(1280, 720):
		failures.append("reset_to_defaults did not restore the OS window size")
	if not is_equal_approx(root.scaling_3d_scale, 1.0):
		failures.append("reset_to_defaults did not restore viewport 3D scaling")
	if env != null and env.environment != null and absf(env.environment.adjustment_brightness - 1.0) > 0.001:
		failures.append("reset_to_defaults did not restore world brightness")
	print("[phase1] settings checks done (brightness, 3D scale, quality, window, migration)")

## Shader material on the finishing overlay of the main scene's PostFX layer.
func _post_fx_material() -> ShaderMaterial:
	var post := main.get_node_or_null("PostFX")
	if post == null:
		return null
	var overlay := post.get_node_or_null("Overlay") as ColorRect
	if overlay == null:
		return null
	return overlay.material as ShaderMaterial

func _world_environment() -> WorldEnvironment:
	var nodes: Array[Node] = main.find_children("*", "WorldEnvironment", true, false)
	if nodes.is_empty():
		return null
	return nodes[0] as WorldEnvironment

func _start_player_scene_check() -> void:
	var packed: Resource = load(PLAYER_SCENE)
	if packed == null or not (packed is PackedScene):
		failures.append("player.tscn failed to load (missing resource or parse error)")
		player_scene_phase = 3
		return
	player_scene_node = packed.instantiate()
	root.add_child(player_scene_node)
	player_scene_phase = 1

## Phase 2 acceptance: modular player scene with the spec's initial values.
func _verify_player_scene() -> void:
	var p := player_scene_node
	print("[phase1] player.tscn instantiated: ", p.get_child_count(), " children")

	var ctrl := p as PlayerController
	if ctrl == null:
		failures.append("player.tscn root is missing player_controller.gd")
		return

	# Spec initial configuration, all exported.
	if not is_equal_approx(ctrl.walk_speed, 3.0):
		failures.append("walk_speed != 3.0 (got %s)" % str(ctrl.walk_speed))
	if not is_equal_approx(ctrl.sprint_speed, 4.8):
		failures.append("sprint_speed != 4.8 (got %s)" % str(ctrl.sprint_speed))
	if not is_equal_approx(ctrl.acceleration, 12.0):
		failures.append("acceleration != 12.0 (got %s)" % str(ctrl.acceleration))
	if not is_equal_approx(ctrl.deceleration, 14.0):
		failures.append("deceleration != 14.0 (got %s)" % str(ctrl.deceleration))
	if not is_equal_approx(ctrl.player_height, 1.7):
		failures.append("player_height != 1.7 (got %s)" % str(ctrl.player_height))
	if not is_equal_approx(ctrl.camera_height, 1.58):
		failures.append("camera_height != 1.58 (got %s)" % str(ctrl.camera_height))

	# Scene hierarchy: Player > CollisionShape3D, CameraPivot > Camera3D >
	# {InteractionRay, Flashlight}, plus the UI CanvasLayer.
	if p.get_node_or_null("CollisionShape3D") == null:
		failures.append("player.tscn missing CollisionShape3D")
	var capsule_shape := p.get_node_or_null("CollisionShape3D") as CollisionShape3D
	if capsule_shape != null:
		var capsule := capsule_shape.shape as CapsuleShape3D
		if capsule == null or not is_equal_approx(capsule.height, 1.7):
			failures.append("capsule height != 1.7")

	var pivot := p.get_node_or_null("CameraPivot") as PlayerCamera
	if pivot == null:
		failures.append("player.tscn missing CameraPivot with player_camera.gd")
		return
	if not is_equal_approx(pivot.mouse_sensitivity, 0.002):
		failures.append("mouse_sensitivity != 0.002 (got %s)" % str(pivot.mouse_sensitivity))
	if not is_equal_approx(pivot.position.y, 1.58):
		failures.append("CameraPivot height != 1.58 (got %s)" % str(pivot.position.y))
	if not is_equal_approx(pivot.camera.fov, 75.0):
		failures.append("camera FOV != 75 (got %s)" % str(pivot.camera.fov))

	var ray := pivot.camera.get_node_or_null("InteractionRay") as RayCast3D
	if ray == null:
		failures.append("player.tscn missing InteractionRay under Camera3D")
	elif not is_equal_approx(ray.target_position.z, -2.5):
		failures.append("interaction ray length != 2.5 m")

	var flash := pivot.camera.get_node_or_null("Flashlight") as PlayerFlashlight
	if flash == null:
		failures.append("player.tscn missing Flashlight under Camera3D")

	var hud := p.get_node_or_null("UI") as PlayerHud
	if hud == null:
		failures.append("player.tscn missing UI HUD")
	elif not hud.is_in_group("message_ui"):
		failures.append("HUD is not registered in the message_ui group")
	else:
		print("[phase1] player rig OK: fov=", pivot.camera.fov,
				" sens=", pivot.mouse_sensitivity, " ray=", ray.target_position.z,
				" flashlight=", flash != null, " hud_group=ok")

func _start_radio_scene_check() -> void:
	var packed: Resource = load(RADIO_SCENE)
	if packed == null or not (packed is PackedScene):
		failures.append("radio.tscn failed to load (missing resource or parse error)")
		radio_scene_phase = 1
		return
	radio_scene_node = packed.instantiate()
	root.add_child(radio_scene_node)
	radio_scene_phase = 1

## Phase 2 acceptance: radio scene implements the interaction contract and
## shows the narrative message through the message_ui group.
func _verify_radio_scene() -> void:
	var r := radio_scene_node
	print("[phase1] radio.tscn instantiated: ", r.get_child_count(), " children")

	if not (r is Radio):
		failures.append("radio.tscn root is missing radio.gd (Radio)")
		return
	var radio_node := r as Radio
	if radio_node.interaction_text != "Escuchar la transmisión":
		failures.append("radio interaction_text != 'Escuchar la transmisión' (got '%s')" % radio_node.interaction_text)
	if r.get_node_or_null("CollisionShape3D") == null:
		failures.append("radio.tscn missing CollisionShape3D")
	var audio := r.get_node_or_null("StaticPlayer") as AudioStreamPlayer3D
	if audio == null:
		failures.append("radio.tscn missing StaticPlayer (AudioStreamPlayer3D)")
	elif audio.stream == null:
		failures.append("radio placeholder audio stream was not built")

	# One interaction must dispatch exactly one message to the message_ui group.
	var spy := MessageSpy.new()
	root.add_child(spy)
	spy.add_to_group("message_ui")
	radio_node.interact(r)
	if spy.messages.size() != 1:
		failures.append("radio.interact() dispatched %d messages (expected 1)" % spy.messages.size())
	elif spy.messages[0] != RADIO_MESSAGE:
		failures.append("radio message != '%s' (got '%s')" % [RADIO_MESSAGE, spy.messages[0]])
	elif spy.durations[0] <= 0.0 or spy.durations[0] > 10.0:
		failures.append("radio message duration not 'a few seconds' (got %s)" % str(spy.durations[0]))
	else:
		print("[phase1] radio contract OK: message='", spy.messages[0],
				"' duration=", spy.durations[0], "s audio=", audio != null and audio.stream != null)
	spy.queue_free()

func _run_setup() -> void:
	setup_done = true

	if _find_by_type(player, "CollisionShape3D") == null:
		failures.append("Player is missing CollisionShape3D")
	if _find_by_type(player, "Camera3D") == null:
		failures.append("Player is missing Camera3D")
	if _find_by_type(player, "RayCast3D") == null:
		failures.append("Player is missing InteractionRay (RayCast3D)")
	if _find_by_type(player, "SpotLight3D") == null:
		failures.append("Player is missing Flashlight (SpotLight3D)")

	camera = _find_by_type(player, "Camera3D")
	flashlight = _find_by_type(player, "SpotLight3D")
	ray = _find_by_type(player, "RayCast3D")

	radio = main.get_node_or_null("Radio") as Node3D
	if radio == null:
		failures.append("Radio node not found in main scene")
	elif not radio.has_method("interact"):
		failures.append("Radio does not expose interact()")
	elif not (radio is Radio):
		failures.append("Radio node does not use scripts/interactables/radio.gd")

	for action in REQUIRED_ACTIONS:
		if not InputMap.has_action(action):
			failures.append("InputMap is missing action: " + action)

	if not failures.is_empty():
		_finish()
		return

	flashlight_original = flashlight.visible
	walk_from = Vector2(player.position.x, player.position.z)
	print("[phase1] spawn=", player.position, " flashlight_visible=", flashlight.visible)
	_hold("move_forward", true)
	phase = 1

func _setup_radio_interaction() -> void:
	var radio_obj := radio as Radio
	if radio_obj != null:
		radio_activation_baseline = radio_obj.activation_count
	player.velocity = Vector3.ZERO
	player.position = Vector3(radio.position.x, player.position.y, radio.position.z + 1.5)
	player.velocity = Vector3.ZERO
	camera.look_at(radio.global_position)
	ray.force_raycast_update()
	print("[phase1] aimed at radio; ray colliding=", ray.is_colliding(),
			" collider=", ray.get_collider() if ray.is_colliding() else "none")
	if not ray.is_colliding() or ray.get_collider() != radio:
		failures.append("Interaction ray does not reach the radio from 1.5 m")

## First HUD in the message_ui group (the player's), or null.
func _hud() -> PlayerHud:
	for node in get_nodes_in_group("message_ui"):
		var hud := node as PlayerHud
		if hud != null:
			return hud
	return null

func _assert_prompt_in_range() -> void:
	var hud := _hud()
	if hud == null:
		failures.append("No PlayerHud found in main scene")
		return
	if hud.prompt_label.text != "[E] Escuchar la transmisión":
		failures.append("Interaction prompt wrong while aiming at radio: '%s'" % hud.prompt_label.text)
	else:
		print("[phase1] prompt in range: ", hud.prompt_label.text)

func _assert_radio_message() -> void:
	var hud := _hud()
	if hud == null:
		failures.append("No PlayerHud found in main scene")
		return
	if not hud.message_label.visible or hud.message_label.text != RADIO_MESSAGE:
		failures.append("Radio message not displayed (visible=%s text='%s')" % [
				str(hud.message_label.visible), hud.message_label.text])
		return
	var radio_obj := radio as Radio
	if radio_obj == null:
		failures.append("Radio node does not use scripts/interactables/radio.gd")
		return
	if radio_obj.activation_count != radio_activation_baseline + 1:
		failures.append("Expected exactly 1 radio activation, got %d" % radio_obj.activation_count)
	else:
		print("[phase1] radio message shown: '", hud.message_label.text,
				"' activation=", radio_obj.activation_count)

## Pause menu must be on screen with the world frozen and all three
## actions wired. Mouse state is not observable under the headless runner.
func _assert_pause_open() -> void:
	var pause := main.get_node_or_null("PauseMenu")
	if pause == null:
		failures.append("PauseMenu missing from main scene")
		return
	if not pause.visible:
		failures.append("Pause menu not visible after Esc")
	if not paused:
		failures.append("Tree not paused when the pause menu opened")
	if pause.process_mode != Node.PROCESS_MODE_ALWAYS:
		failures.append("Pause menu process_mode != ALWAYS (input dies while paused)")
	var cont := pause.get_node_or_null("Panel/Center/Box/ContinueButton") as Button
	var menu_btn := pause.get_node_or_null("Panel/Center/Box/MenuButton") as Button
	var quit_btn := pause.get_node_or_null("Panel/Center/Box/QuitButton") as Button
	if cont == null or menu_btn == null or quit_btn == null:
		failures.append("Pause menu is missing buttons")
		return
	if cont.text != "Continuar" or menu_btn.text != "Menú principal" or quit_btn.text != "Salir":
		failures.append("Pause menu labels wrong ('%s' / '%s' / '%s')" % [
				cont.text, menu_btn.text, quit_btn.text])
	if cont.pressed.get_connections().is_empty() \
			or menu_btn.pressed.get_connections().is_empty() \
			or quit_btn.pressed.get_connections().is_empty():
		failures.append("Pause menu buttons not wired")
	var constants: Dictionary = (pause.get_script() as Script).get_script_constant_map()
	if constants.get("MENU_SCENE", "") != MENU_SCENE:
		failures.append("Pause menu MENU_SCENE is '%s' (expected '%s')" % [
				str(constants.get("MENU_SCENE", "")), MENU_SCENE])
	print("[phase1] pause menu open: world frozen, controls wired")

func _assert_pause_closed() -> void:
	var pause := main.get_node_or_null("PauseMenu")
	if pause == null:
		failures.append("PauseMenu missing from main scene")
		return
	if pause.visible:
		failures.append("Pause menu still visible after second Esc")
	if paused:
		failures.append("Tree still paused after closing the pause menu")
	print("[phase1] pause menu closed: game resumed")

func _hold(action: StringName, pressed: bool) -> void:
	if pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)

func _press_key(code: Key) -> void:
	var down := InputEventKey.new()
	# Carry both codes: built-in actions (ui_cancel) bind the logical
	# keycode while project actions bind the physical one.
	down.keycode = code
	down.physical_keycode = code
	down.pressed = true
	Input.parse_input_event(down)
	Input.flush_buffered_events()

func _release_key(code: Key) -> void:
	var up := InputEventKey.new()
	up.keycode = code
	up.physical_keycode = code
	up.pressed = false
	Input.parse_input_event(up)
	Input.flush_buffered_events()

func _tap_key(code: Key) -> void:
	_press_key(code)
	_release_key(code)

func _find_by_type(node: Node, type_name: String) -> Variant:
	if node.get_class() == type_name:
		return node
	for child in node.get_children():
		var found: Variant = _find_by_type(child, type_name)
		if found != null:
			return found
	return null

func _finish() -> void:
	phase = 0
	if failures.is_empty():
		print("[phase1] RESULT: PASS (all checks green)")
		quit(0)
	else:
		for failure in failures:
			print("[phase1] FAIL: ", failure)
		print("[phase1] RESULT: FAIL (", failures.size(), " problem(s))")
		quit(1)
