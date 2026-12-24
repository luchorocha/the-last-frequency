extends SceneTree
## Run with --headless --fixed-fps 60 -s res://tests/arrival_check.gd

const AudioTeardown = preload("res://scripts/audio_teardown.gd")
const Layout = preload("res://scripts/world/house_layout.gd")
var errors: Array[String] = []
var player: CharacterBody3D
var door: StaticBody3D
var ray: RayCast3D

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, message: String) -> void:
	if not ok:
		errors.append("%s at %s" % [message,player.position])

func _check_porch(powered: bool) -> void:
	var lamp := current_scene.get_node("Exterior/PorchLight") as OmniLight3D
	var glass := current_scene.get_node("Exterior/PorchGlass").material_override as StandardMaterial3D
	_check(lamp.visible == powered and is_equal_approx(lamp.light_energy, 2.1 if powered else 0.0),
			"Porch light does not match the fuse box")
	_check(glass.emission_enabled == powered and is_equal_approx(glass.emission_energy_multiplier, 3.0 if powered else 0.0),
			"Lantern glass does not match the fuse box")

func _frames(count: int) -> void:
	for i in count:
		await physics_frame
		if not Layout.playable(player.position):
			_check(false,"Outside playable footprint")
			return

func _walk(action: String, count: int) -> void:
	Input.action_press(action)
	Input.action_press("run")
	await _frames(count)
	Input.action_release(action)
	Input.action_release("run")
	player.velocity = Vector3.ZERO

func _use_door(expected: String, frames := 55) -> void:
	var leaf := door.get_node("CollisionShape3D") as CollisionShape3D
	ray.look_at(leaf.global_position)
	ray.force_raycast_update()
	_check(ray.get_collider() == door, "Door out of reach")
	_check(door.get("interaction_text").begins_with(expected),"Wrong door prompt")
	var event := InputEventAction.new()
	event.action = "interact"
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)
	ray.rotation = Vector3.ZERO
	await _frames(frames)

func _run() -> void:
	var intro = load("res://scripts/menu/intro_cinematic.gd")
	intro.recap_pending = true
	var scene := (load("res://scenes/main/arrival.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	current_scene = scene
	player = scene.get_node("Player")
	ray = player.get_node("CameraPivot/Camera3D/InteractionRay")
	door = scene.get_node("FrontDoor")
	var chapter := scene.get_node("ChapterOne")
	await _frames(60)
	_check(player.position.z > 14 and player.is_on_floor(),"Arrival spawn")
	_check_porch(false)
	_check(not chapter.entered_house and intro.recap_pending and chapter.hint_elapsed == 0,"Premature chapter")
	_check(get_nodes_in_group("player_voice").size() == 1,"Duplicate player")
	var hud := player.get_node("UI")
	_check(hud.prompt_label.text.is_empty(), "Movement tip before a hesitation")
	paused = true
	await _frames(180)
	_check(hud.prompt_label.text.is_empty(), "Movement tip advanced during pause")
	paused = false
	await _frames(165)
	_check(hud.prompt_label.text.contains("W A S D") and hud.prompt_label.text.contains("puerta")
			and hud.prompt_label.text.contains("Mouse"), "Stationary start gave no way to find door")
	player.get_node("CameraPivot").apply_look(Vector2(12, 0))
	await _frames(2)
	_check(not hud.prompt_label.text.contains("Mouse") and hud.prompt_label.text.contains("W A S D"),
			"Mouse tip stuck or movement tip cleared early")
	player.get_node("CameraPivot").apply_look(Vector2(-12, 0))
	# Test the entire playable fence including the two returns to the facade.
	chapter.safeguards = false
	for guard in get_nodes_in_group("perimeter"):
		guard.collision_layer = 0
		guard.collision_mask = 0
	for normal: Vector2 in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
		var along := normal.orthogonal()
		var length := absf(along.dot(Layout.YARD.size))
		for i in roundi(length*10)+1:
			var offset := clampf(.1*i,.31,length-.31)-length*.5
			var p := Layout.YARD.get_center()+normal*(absf(normal.dot(Layout.YARD.size))*.5-.45)+along*offset
			var pose := Transform3D(Basis.IDENTITY,Vector3(p.x,.03,p.y))
			_check(player.test_move(pose,Vector3(normal.x,0,normal.y)*.85),"Unsealed fence or facade at %s" % p)
	for guard in get_nodes_in_group("perimeter"):
		guard.collision_layer = 1
		guard.collision_mask = 1
	chapter.safeguards = true
	await _walk("move_forward",20)
	_check(hud.prompt_label.text.is_empty(), "Flashlight hint shown before entering the house")
	await _walk("move_forward",170)
	_check(player.position.z > 2.65 and player.position.z < 2.8,"Closed front door")
	_check(hud.prompt_label.text == "[E] " + door.interaction_text, "Missing door prompt on path")
	await _use_door("Abrir")
	await _walk("move_forward",39)
	_check(chapter.entered_house and not intro.recap_pending and player.position.z < 1,"First entry")
	_check(player.get_node("UI").caption_label.text.contains("mujer"),"Missing intro recap")
	_check(not hud.message_label.visible and not hud.prompt_label.text.contains("linterna"),
			"Controls lingered over first entry")
	await _frames(520)
	_check(not hud.caption_label.visible, "Recap did not finish")
	_check(hud.prompt_label.text.contains("No hay luz") and hud.prompt_label.text.contains("linterna"),
			"Missing flashlight suggestion after entering the dark house")
	await _use_door("Cerrar")
	await _walk("move_backward",60)
	_check(player.position.z < 2.1,"Closed from inside")
	await _use_door("Abrir")
	chapter.handle_prop("fuse_box","","")
	_check_porch(false)
	chapter.handle_prop("fuse_found","","")
	_check_porch(false)
	chapter.handle_prop("fuse_box","","")
	await _frames(210)
	_check_porch(true)
	_check(chapter.hidden_radio.voice_player.current == chapter.PLEA,"Missing distress call")
	player.hud.set_interaction_prompt("")
	_check(not hud.prompt_label.text.contains("linterna"), "Flashlight hint lingered after power returned")
	chapter.handle_prop("research_note_read","","")
	await _frames(34)
	var close := InputEventAction.new()
	close.action = "cancel"
	close.pressed = true
	root.push_input(close)
	close.pressed = false
	root.push_input(close)
	var flash := player.get_node("CameraPivot/Camera3D/Flashlight")
	chapter.get_node("Workshop flashlight").interact(player)
	_check(not flash.visible, "Pickup turned the flashlight on")
	_check(not hud.prompt_label.text.contains("linterna"), "Flashlight hint lingered after pickup")
	flash.toggle()
	_check(flash.visible, "Toggle did not turn the flashlight on")
	await _walk("move_backward",80)
	_check(player.position.z > 6,"Exit to yard")
	_check_porch(true)
	var elapsed: float = chapter.hint_elapsed
	await _frames(120)
	_check(chapter.hint_elapsed == elapsed,"Indoor hints advanced in yard")
	await _walk("move_forward",86)
	_check(player.position.z < 2.25,"Re-entry")
	_check(chapter.flags.research_note_read and chapter.flags.power_restored and chapter.flags.flashlight_found and flash.visible,"Lost progress")
	_check(not chapter.has_node("Spare fuse") and scene.get_node("CeilingLamp/Light").visible,"Lost room state")
	_check(not player.get_node("UI").caption_label.text.contains("mujer"),"Repeated recap")
	# Try closing while standing in the sweep. The leaf must return to open.
	player.position = Vector3(Layout.DOOR,0,2.375)
	await _frames(3)
	await _use_door("Cerrar")
	_check(absf(door.rotation.y)>1.5,"Door trapped player")
	await _walk("move_backward",230)
	_check(player.position.z > 17 and player.position.z < Layout.YARD.end.y,"Far fence")
	await _walk("move_forward",220)
	_check(player.position.z < 2.25,"Return from far fence")
	_check(chapter.recoveries == 0 and current_scene == scene,"Recovery or reload crossing threshold")
	# Start another game without skipping the film. Hold forward through
	# the opening animation, including a pause while the leaf is moving.
	scene.queue_free()
	await process_frame
	scene = (load("res://scenes/main/arrival.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	current_scene = scene
	player = scene.get_node("Player")
	ray = player.get_node("CameraPivot/Camera3D/InteractionRay")
	door = scene.get_node("FrontDoor")
	chapter = scene.get_node("ChapterOne")
	await _frames(60)
	_check(player.get_node("UI").caption_label.text.contains("volver a esta casa"),"Missing arrival thought")
	_check_porch(false)
	await _walk("move_forward",185)
	Input.action_press("move_forward")
	await _use_door("Abrir",8)
	var angle := door.rotation.y
	scene.get_node("PauseMenu").open()
	await _frames(15)
	_check(angle > .1 and angle < 1.5 and is_equal_approx(door.rotation.y,angle),"Pause during swing")
	scene.get_node("PauseMenu").close()
	await _frames(67)
	Input.action_release("move_forward")
	_check(player.position.z < 1 and chapter.entered_house and chapter.recoveries == 0,"Continuous entry")
	_check(not player.get_node("UI").caption_label.text.contains("mujer"),"Unrequested recap")
	if not await AudioTeardown.drain(self, scene):
		quit(1)
		return
	for error in errors: push_error(error)
	if errors.is_empty(): print("[arrival] PASS")
	quit(int(not errors.is_empty()))
