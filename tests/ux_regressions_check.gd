extends SceneTree
## Checks the first-scene props, spawn height, and pause/resume regression.
## Run: godot --headless --path . -s res://tests/ux_regressions_check.gd

const MAIN := "res://scenes/main/main.tscn"
var errors: Array[String] = []

func _initialize() -> void:
	var packed := load(MAIN) as PackedScene
	if packed == null:
		push_error("Could not load main scene")
		quit(1)
		return
	var main := packed.instantiate()
	root.add_child(main)
	current_scene = main
	await process_frame
	var player := main.get_node("Player") as CharacterBody3D
	var chapter := main.get_node("ChapterOne")
	var pause := main.get_node("PauseMenu")
	var room := main.get_node("Room")
	await _check_chapter_shell(main)
	if not is_zero_approx(player.position.y): errors.append("player spawn origin is not aligned to floor y=0")
	if chapter.get_node_or_null("Phone message") != null: errors.append("duplicate physical intro message prop still exists")
	if chapter.get_node_or_null("HiddenShortwaveRadio") == null: errors.append("desk radio is missing")
	if room.get_node_or_null("CorridorEndWall") != null: errors.append("corridor extension is blocked by the original end wall")
	if chapter.power_lights.size() < 8: errors.append("chapter rooms are missing practical light sources")
	for light: OmniLight3D in chapter.power_lights:
		if light.light_energy > 0.01: errors.append("chapter practical light was on before the fuse was replaced")
	var flashlight := player.get_node_or_null("CameraPivot/Camera3D/Flashlight") as SpotLight3D
	if flashlight == null or not flashlight.visible: errors.append("flashlight should start on")
	for path in ["CeilingLamp/Light", "LightingRig/WindowFill", "LightingRig/CorridorFill"]:
		var scene_light := main.get_node_or_null(path) as Light3D
		if scene_light != null and scene_light.light_energy > 0.01:
			errors.append("scene light %s was on before the fuse was replaced" % path)
	Input.action_press("move_forward")
	for _frame in range(180): await physics_frame
	Input.action_release("move_forward")
	if player.global_position.z > -9.0: errors.append("player could not walk from the bedroom into the hall")
	Input.action_press("move_forward")
	for _frame in range(30): await physics_frame
	Input.action_release("move_forward")
	Input.action_press("move_left")
	for _frame in range(75): await physics_frame
	Input.action_release("move_left")
	if player.global_position.x > 0.0: errors.append("player could not enter the kitchen through the west opening")
	var original_position := player.global_position
	player.velocity = Vector3(1.0, 0.0, 0.0)
	pause.open()
	if not paused: errors.append("pause did not freeze the tree")
	if player.velocity != Vector3.ZERO: errors.append("player velocity was not cleared on pause")
	pause.close()
	await process_frame
	if paused: errors.append("continue left the tree paused")
	if pause.visible: errors.append("pause menu stayed visible after continue")
	if not is_instance_valid(main) or not main.is_inside_tree(): errors.append("continue replaced the running scene")
	if player.global_position.distance_to(original_position) > 0.01: errors.append("player position changed across pause/resume")
	var position_after_resume := player.global_position
	Input.action_press("move_backward")
	for _frame in range(20): await physics_frame
	Input.action_release("move_backward")
	if player.global_position.distance_to(position_after_resume) < 0.1: errors.append("player did not regain movement after resume")
	if DisplayServer.get_name() != "headless" and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		errors.append("mouse was not recaptured on resume")
	if pause.has_node("Panel/Background") or not pause.get_node("Panel/Dim").material is ShaderMaterial:
		errors.append("pause must overlay the gameplay")
	for key in ["power_restored", "research_note_read", "correct_frequency_found", "photographs_examined", "hidden_access_revealed"]:
		chapter.flags[key] = true
	chapter.handle_prop("chapter_completed", "", "")
	await process_frame
	_press_escape()
	await process_frame
	if not paused or not pause.visible or chapter.get_node("ChapterEnding").layer >= pause.layer:
		errors.append("ending obscures pause")
	_press_escape()
	if paused: errors.append("Esc did not resume the ending")
	await create_timer(8.0).timeout
	var menu := pause.get_node("Panel/Center/ContentCenter/Box/MenuButton") as Button
	if not paused or not pause.visible or not menu.has_focus() or pause.continue_button.visible:
		errors.append("chapter end did not offer an exit (paused=%s, visible=%s, focus=%s, finished=%s)" % [paused, pause.visible, menu.has_focus(), pause.chapter_finished])
	_press_escape()
	await process_frame
	if not pause.visible: errors.append("Esc dismissed chapter exit controls")
	menu.pressed.emit()
	await create_timer(1.0).timeout
	if paused or current_scene == null or current_scene.scene_file_path != "res://scenes/menu/main_menu.tscn":
		errors.append("could not return to main menu after chapter end")
	if errors.is_empty():
		print("[ux-regressions] RESULT: PASS")
	else:
		for error in errors: push_error("[ux-regressions] " + error)
	quit(0 if errors.is_empty() else 1)

func _check_chapter_shell(main: Node3D) -> void:
	await physics_frame
	var space := main.get_world_3d().direct_space_state
	var floor_points := [
		Vector3(2.5, 1, -6.3), Vector3(2.5, 1, -8), Vector3(2.5, 1, -13), Vector3(2.5, 1, -18), Vector3(2.5, 1, -21.4),
		Vector3(0, 1, -11.5), Vector3(0, 1, -14), Vector3(0, 1, -16.8), Vector3(0, 1, -17.2),
		Vector3(0, 1, -17.3), Vector3(0, 1, -18), Vector3(-1.5, 1, -20.8),
		Vector3(4.02, 1, -11.8), Vector3(5.7, 1, -9), Vector3(5.7, 1, -12.3),
	]
	for point: Vector3 in floor_points:
		if not _ray_hits_at_y(space, point, Vector3(point.x, -0.5, point.z), 0.03):
			errors.append("floor coverage missing near (%0.1f, %0.1f)" % [point.x, point.z])
	var ceiling_points := [
		Vector3(2.5, 2.5, -6.3), Vector3(2.5, 2.5, -8), Vector3(2.5, 2.5, -15), Vector3(0, 2.5, -13),
		Vector3(0, 2.5, -19), Vector3(5.7, 2.5, -10),
	]
	for point: Vector3 in ceiling_points:
		if not _ray_hits_at_y(space, point, Vector3(point.x, 3.5, point.z), 2.98):
			errors.append("ceiling coverage missing near (%0.1f, %0.1f)" % [point.x, point.z])
	var wall_rays := [
		[Vector3(-4, 1.5, -12), Vector3(-3, 1.5, -12)],
		[Vector3(-4, 1.5, -19), Vector3(-3, 1.5, -19)],
		[Vector3(4.5, 1.5, -8), Vector3(3.5, 1.5, -8)],
		[Vector3(.5, 1.5, -6.5), Vector3(1.5, 1.5, -6.5)],
		[Vector3(4.5, 1.5, -15), Vector3(3.5, 1.5, -15)],
		[Vector3(4.5, 1.5, -20), Vector3(3.5, 1.5, -20)],
		[Vector3(8, 1.5, -10.5), Vector3(7, 1.5, -10.5)],
		[Vector3(4.5, 2.55, -11.25), Vector3(3.5, 2.55, -11.25)],
		[Vector3(-1.5, 1.5, -10), Vector3(-1.5, 1.5, -11)],
		[Vector3(-1.5, 1.5, -17), Vector3(-1.5, 1.5, -18)],
		[Vector3(-1.5, 1.5, -22.5), Vector3(-1.5, 1.5, -21)],
	]
	for ray: Array in wall_rays:
		if space.intersect_ray(PhysicsRayQueryParameters3D.create(ray[0], ray[1])).is_empty():
			errors.append("wall coverage missing between %s and %s" % [str(ray[0]), str(ray[1])])

func _ray_hits_at_y(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3, expected_y: float) -> bool:
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to))
	return not hit.is_empty() and absf((hit.position as Vector3).y - expected_y) <= 0.03

func _press_escape() -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_ESCAPE
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)
