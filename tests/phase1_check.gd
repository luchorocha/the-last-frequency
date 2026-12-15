extends SceneTree
## Sprint 01 acceptance check (runs headless, no window needed):
##
##   godot --headless --path . --fixed-fps 60 -s res://tests/phase1_check.gd
##
## Verifies: main scene loads with no missing resources, the modular player
## scene matches the spec, the radio interactable honors the interaction
## contract, every input action is bound, and the existing controls work
## (WASD movement, sprint, flashlight toggle, E interaction).
## Exits with code 0 when every check passes, 1 otherwise.

const MAIN_SCENE := "res://scenes/main/main.tscn"
const PLAYER_SCENE := "res://scenes/player/player.tscn"
const RADIO_SCENE := "res://scenes/interactables/radio.tscn"
const RADIO_MESSAGE := "No deberías haber vuelto."
const REQUIRED_ACTIONS: Array[String] = [
	"move_forward", "move_backward", "move_left", "move_right",
	"run", "interact", "flashlight", "ui_cancel",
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
				_finish()
				return true
	return false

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

func _hold(action: StringName, pressed: bool) -> void:
	if pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)

func _press_key(code: Key) -> void:
	var down := InputEventKey.new()
	down.physical_keycode = code
	down.pressed = true
	Input.parse_input_event(down)
	Input.flush_buffered_events()

func _release_key(code: Key) -> void:
	var up := InputEventKey.new()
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
