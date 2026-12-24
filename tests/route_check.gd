extends SceneTree
## Exercise both ways through the house independently of notebook reading and mute.
## Run with --headless --fixed-fps 60 -s res://tests/route_check.gd

const AudioTeardown = preload("res://scripts/audio_teardown.gd")
const Layout = preload("res://scripts/world/house_layout.gd")
var player: CharacterBody3D
var chapter: Node

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var master := AudioServer.get_bus_index("Master")
	var was_muted := AudioServer.is_bus_mute(master)
	for route in [[false, false, ""], [true, true, ""], [true, false, "before"], [false, true, "after"]]:
		var muted: bool = route[1]
		AudioServer.set_bus_mute(master, muted)
		change_scene_to_file("res://scenes/main/arrival.tscn")
		await scene_changed
		player = current_scene.get_node("Player")
		chapter = current_scene.get_node("ChapterOne")
		# Speed up WAV playback only for route traversal. radio_audio checks real-time cues.
		chapter.hidden_radio.voice_player.pitch_scale = 6.0
		await physics_frame
		var start := Engine.get_physics_frames()
		await _play(route[0], route[2])
		print("[route] muted=%s frames=%s recoveries=%s" % [
			muted, Engine.get_physics_frames() - start, chapter.recoveries])
		paused = false
		if not await AudioTeardown.drain(self, current_scene):
			quit(1)
			return
	AudioServer.set_bus_mute(master, was_muted)
	print("[route] PASS")
	quit()

func _play(shortcut: bool, reading: String) -> void:
	await _walk(Layout.DOOR, 3.7)
	await _use(current_scene.get_node("FrontDoor"))
	await create_timer(.6).timeout
	await _walk(Layout.DOOR, .1)
	await _walk(Layout.DOOR, Layout.WORKSHOP_ENTRY_Z)
	await _walk(-1.8, Layout.WORKSHOP_ENTRY_Z)
	await _use(current_scene.get_node("WorkshopEntryDoor"))
	await create_timer(.6).timeout
	await _walk(-4.35, Layout.WORKSHOP_ENTRY_Z)
	var light := player.camera_pivot.flashlight as SpotLight3D
	_check(not light.visible and not chapter.state.flashlight_found, "Inherited flashlight")
	await _use(chapter.get_node("Workshop flashlight"))
	_check(not light.visible and chapter.state.flashlight_found, "Pickup should leave the light off")
	_press(KEY_F)
	_check(light.visible, "Could not turn picked-up light on")
	_press(KEY_F)
	_check(not light.visible, "Could not turn picked-up light off")
	_press(KEY_F)
	await _use(chapter.get_node("Spare fuse"))
	_message("repuesto")

	if shortcut:
		if reading == "before":
			await _walk(-4.35, -3.45)
			await _use(chapter.get_node("Autodialer"))
			_press(KEY_F)
			_check(chapter.photo_view.caption.text.contains("88,7"), "Workshop link to receiver")
			_press(KEY_ESCAPE)
		await _walk(-4.35, Layout.WORKSHOP_KITCHEN_Z)
		await _use(current_scene.get_node("WorkshopKitchenDoor"))
		await create_timer(.6).timeout
		await _walk(-2.31, Layout.WORKSHOP_KITCHEN_Z)
		await _walk(-2.31, -6.6)
	else:
		await _walk(Layout.DOOR, Layout.WORKSHOP_ENTRY_Z)
		await _use(current_scene.get_node("Door"))
		await create_timer(.6).timeout
		await _walk(Layout.DOOR, -4.9)
		if reading == "after":
			await _use(chapter.get_node("Family photographs"))
			_check(not chapter.photo_view.can_move_frame, "Early portrait could move")
			_press(KEY_ESCAPE)
		await _use(current_scene.get_node("KitchenDoor"))
		await create_timer(.6).timeout
		await _walk(.6, -4.9)
		await _walk(.6, -6.9)
		await _walk(-1.8, -6.9)
	await _use(chapter.get_node("Fuse box"))
	await create_timer(1.3).timeout
	_caption("estoy abajo")
	if shortcut:
		_press(KEY_SPACE)
		_check(not chapter.reveal and chapter.hidden_radio.voice_player.current == chapter.PLEA,
				"Skipping the camera behind closed doors dropped the plea")
	await create_timer(2.9).timeout
	await _walk(.6, -6.9)
	await _walk(.6, -4.9)
	if shortcut:
		await _use(current_scene.get_node("KitchenDoor"))
		await create_timer(.6).timeout
	await _walk(Layout.DOOR, -4.9)

	await _walk(Layout.DOOR, -6.25)
	await _use(current_scene.get_node("StudyDoor"))
	await create_timer(.6).timeout
	await _walk(Layout.DOOR, -15.7)
	_check(Layout.in_study(player.position), "Failed to climb stairs")
	await _walk(.55, -15.7)
	await _wait_for_message(chapter.state.PLEA)
	if reading == "before":
		await _read_book()
	await _use(chapter.hidden_radio)
	_check(chapter.radio_open and chapter.tuner.play_button.has_focus(), "Receiver did not open")
	_press(KEY_ENTER)
	_caption("policía")
	await _wait_for_message(chapter.state.ORDER)
	_press(KEY_ESCAPE)
	if reading == "after":
		await _read_book()
	_check(chapter.state.research_note_read == (reading != "") and chapter.state.objective() == "photo", "Notebook gate")
	await _walk(Layout.DOOR, -15.7)
	await _walk(Layout.DOOR, -5.15)
	await _use(chapter.get_node("Family photographs"))
	_check(chapter.photo_view.can_move_frame, "Missing frame action")
	_press(KEY_E)
	await create_timer(.8).timeout
	await _use(chapter.get_node("Hidden button"))
	await create_timer(.9).timeout
	_check(chapter.photo_view.visible and chapter.photo_view.caption.text.contains("Parlante auxiliar"), "Missing service label")
	_press(KEY_F)
	_check(chapter.photo_view.caption.text.contains("Subsuelo"), "Speaker line missing")
	_press(KEY_ESCAPE)
	await _walk(Layout.DOOR, -6.5)
	await _use(chapter.get_node("Passage note"))
	_check(chapter.photo_view.caption.text.contains("Banco de trabajo"), "Could not revisit service label")
	_press(KEY_E)
	await _walk(6.35, -6.5)
	await _use(chapter.get_node("Basement stair"))
	var ending := chapter.get_node("ChapterEnding")
	var labels := ending.find_children("*", "Label", true, false)
	_check(labels.any(func(label): return label.is_visible_in_tree() and label.text.contains(
			"Fin de la demo")), "Missing demo end at the foot of the stairs")
	await create_timer(8).timeout
	_check(paused and current_scene.get_node("PauseMenu").chapter_finished, "Missing ending")
	_check(chapter.recoveries == 0, "Player left the level")

func _wait_for_message(id: StringName) -> void:
	var deadline := Time.get_ticks_msec() + 18000
	while not chapter.state.heard.has(id):
		if Time.get_ticks_msec() > deadline:
			_check(false, "Message %s stalled, current %s" % [id, chapter.hidden_radio.voice_player.current])
			return
		OS.delay_msec(10)
		await process_frame

func _read_book() -> void:
	await _use(chapter.get_node("Research notebook"))
	await _read_note(["papá", "mamá", "22:10", "03:17", "88,7 MHz"])

func _walk(x: float, z: float) -> void:
	var goal := Vector3(x, Layout.stair_height(z), z)
	_look(goal + Vector3.UP * player.camera_height)
	# Release W just before the waypoint and let normal friction stop the body.
	Input.action_press("move_forward")
	for frame in 360:
		await physics_frame
		# Short approaches after inspecting an object may never reach walking speed.
		var brake: float = player.velocity.slide(Vector3.UP).length_squared() / (2 * player.deceleration)
		if (goal - player.position).slide(Vector3.UP).length() <= brake:
			break
	Input.action_release("move_forward")
	await create_timer(.3).timeout
	_check((goal - player.position).slide(Vector3.UP).length() < .1, "Blocked walking to %s" % goal)

func _look(target: Vector3) -> void:
	# Headless Godot cannot capture the pointer. Feed the same mouse deltas
	# through the camera's pitch limiter and independent player yaw.
	var pivot := player.camera_pivot as Node3D
	var direction := pivot.global_position.direction_to(target)
	var yaw := atan2(-direction.x, -direction.z)
	var offset := Vector2(angle_difference(yaw, player.rotation.y), pivot.rotation.x - asin(direction.y))
	pivot.apply_look(offset / pivot.mouse_sensitivity)

func _use(target: Node3D) -> void:
	var shape := target.get_node("CollisionShape3D") as CollisionShape3D
	_look(shape.global_position)
	# Wait for physics to refresh the ray and the player to update the HUD.
	for frame in 4:
		await physics_frame
	_check(player.interaction_ray.get_collider() == target, "Cannot aim at %s" % target.name)
	_check(not player.hud.prompt_label.text.is_empty(), "Missing prompt for %s" % target.name)
	_press(KEY_E)
	await physics_frame

func _press(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)

func _message(fragment: String) -> void:
	var label := player.hud.message_label as Label
	_check(label.visible and label.text.contains(fragment), "Missing message %s" % fragment)

func _read_note(fragments: Array) -> void:
	await create_timer(.6).timeout
	var view := chapter.note_view as CanvasLayer
	_check(view != null and view.readable and view.visible, "Note did not open")
	var labels := view.find_children("*", "Label", true, false)
	for fragment in fragments:
		_check(labels.any(func(label): return label.is_visible_in_tree() and label.text.contains(fragment)),
				"Missing note text %s" % fragment)
	_press(KEY_E)
	await physics_frame
	_check(chapter.note_view == null and not paused, "Note did not close")

func _caption(fragment: String) -> void:
	var label := player.hud.caption_label as Label
	_check(label.visible and label.text.contains(fragment), "Missing caption %s" % fragment)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("[route] %s at %s" % [message, player.position])
		quit(1)
