extends SceneTree
## Phase 1 acceptance check (runs headless, no window needed):
##
##   godot --headless --path . --fixed-fps 60 -s res://tests/phase1_check.gd
##
## Verifies: main scene loads with no missing resources, the player rig and
## radio exist, every input action is bound, and the existing controls work
## (WASD movement, sprint, flashlight toggle, E interaction).
## Exits with code 0 when every check passes, 1 otherwise.

const MAIN_SCENE := "res://scenes/main.tscn"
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
var walk_from := Vector2.ZERO
var walk_dist := 0.0
var sprint_dist := 0.0
var flashlight_original := true
var radio_text_original := ""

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
		6: # place the player in front of the radio and interact with E
			if frames >= 5:
				_setup_radio_interaction()
				phase = 7
				frames = 0
		7:
			if frames >= 5:
				_tap_key(KEY_E)
				phase = 8
				frames = 0
		8:
			if frames >= 5:
				var after := str(radio.get("interaction_text"))
				if after == radio_text_original:
					failures.append("E press did not trigger radio.interact() (interaction_text unchanged)")
				else:
					print("[phase1] radio interacted via E: interaction_text = ", after)
				_finish()
				return true
	return false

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
	else:
		radio_text_original = str(radio.get("interaction_text"))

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
	player.velocity = Vector3.ZERO
	player.position = Vector3(radio.position.x, player.position.y, radio.position.z + 1.5)
	player.velocity = Vector3.ZERO
	camera.look_at(radio.global_position)
	ray.force_raycast_update()
	print("[phase1] aimed at radio; ray colliding=", ray.is_colliding(),
			" collider=", ray.get_collider() if ray.is_colliding() else "none")
	if not ray.is_colliding() or ray.get_collider() != radio:
		failures.append("Interaction ray does not reach the radio from 1.5 m")

func _hold(action: StringName, pressed: bool) -> void:
	if pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)

func _tap_key(code: Key) -> void:
	var down := InputEventKey.new()
	down.physical_keycode = code
	down.pressed = true
	Input.parse_input_event(down)
	var up := InputEventKey.new()
	up.physical_keycode = code
	up.pressed = false
	Input.parse_input_event(up)
	Input.flush_buffered_events()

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
