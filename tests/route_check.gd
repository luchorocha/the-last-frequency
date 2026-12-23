extends SceneTree
## Play via the hall and via the workshop shortcut, the latter with Master muted.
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
	for muted in [false, true]:
		AudioServer.set_bus_mute(master, muted)
		change_scene_to_file("res://scenes/main/arrival.tscn")
		await scene_changed
		player = current_scene.get_node("Player")
		chapter = current_scene.get_node("ChapterOne")
		await physics_frame
		var start := Engine.get_physics_frames()
		await _play(muted)
		print("[route] muted=%s frames=%s recoveries=%s" % [
			muted, Engine.get_physics_frames() - start, chapter.recoveries])
		paused = false
		if not await AudioTeardown.drain(self, current_scene):
			quit(1)
			return
	AudioServer.set_bus_mute(master, was_muted)
	print("[route] PASS")
	quit()

func _play(shortcut: bool) -> void:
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
		await _use(current_scene.get_node("KitchenDoor"))
		await create_timer(.6).timeout
		await _walk(.6, -4.9)
		await _walk(.6, -6.9)
		await _walk(-1.8, -6.9)
	await _use(chapter.get_node("Fuse box"))
	await create_timer(1.3).timeout
	_caption("No deberías haber vuelto")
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
	await _walk(Layout.DOOR, -9.2)
	await _walk(.55, -9.2)
	await _use(chapter.get_node("Research notebook"))
	await _read_note(["papá", "mamá", "03:17", "88,7 MHz"])
	await _use(chapter.get_node("HiddenShortwaveRadio"))
	for step in 12:
		_check(chapter.radio_open, "Tuner closed before 88.7 MHz")
		_press(KEY_D)
		await physics_frame
	_check(chapter.radio_open and chapter.tuner.dial_tenths == 887 and chapter.state.heard_stations.is_empty(),
			"Sweeping past 88.5 started playback or skipped the wait at 88.7")
	for frame in 30:
		if not chapter.radio_open:
			break
		await physics_frame
	_check(not chapter.radio_open, "Tuner stayed open at 88.7 MHz")
	_check(not chapter.hidden_radio.dial_player.playing, "Tuning sound overlapped transmission")
	_caption("Brian...")

	await _walk(Layout.DOOR, -9.2)
	await _walk(Layout.DOOR, -5.15)
	await _use(chapter.get_node("Family photographs"))
	_check(chapter.photo_view.get_node("Action").text.contains("Mover"), "Missing frame action")
	_press(KEY_E)
	await create_timer(.8).timeout
	await _use(chapter.get_node("Hidden button"))
	await create_timer(.9).timeout
	await _read_note(["Ya no podemos", "apagarla"])
	await _walk(Layout.DOOR, -6.5)
	await _use(chapter.get_node("Passage note"))
	await _read_note(["apagarla"])
	await _walk(6.35, -6.5)
	await _use(chapter.get_node("Basement stair"))
	var ending := chapter.get_node("ChapterEnding")
	var labels := ending.find_children("*", "Label", true, false)
	_check(labels.any(func(label): return label.is_visible_in_tree() and label.text.contains(
			"NO DEBERÍAS HABER VUELTO")), "Missing warning at the foot of the stairs")
	await create_timer(8).timeout
	_check(paused and current_scene.get_node("PauseMenu").chapter_finished, "Missing ending")
	_check(chapter.recoveries == 0, "Player left the level")

func _walk(x: float, z: float) -> void:
	var goal := Vector3(x, 0, z)
	_look(goal + Vector3.UP * player.camera_height)
	# Release W just before the waypoint and let normal friction stop the body.
	var brake: float = player.walk_speed * player.walk_speed / (2 * player.deceleration)
	Input.action_press("move_forward")
	for frame in 360:
		await physics_frame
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
