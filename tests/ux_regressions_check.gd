extends SceneTree

## Checks first-scene props, spawn height, pause/resume and starting another run.
## Run: godot --headless --path . -s res://tests/ux_regressions_check.gd

const AudioTeardown = preload("res://scripts/audio_teardown.gd")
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
	await physics_frame
	if not is_zero_approx(player.position.y): errors.append("player spawn origin is not aligned to floor y=0")
	if chapter.get_node_or_null("Phone message") != null: errors.append("duplicate physical intro message prop still exists")
	if chapter.get_node_or_null("HiddenShortwaveRadio") == null: errors.append("desk radio is missing")
	if room.get_node_or_null("CorridorEndWall") != null: errors.append("corridor extension is blocked by the original end wall")
	if chapter.power_lights.size() < 6: errors.append("chapter rooms are missing practical light sources")
	for light: OmniLight3D in chapter.power_lights:
		if light.light_energy > 0.01: errors.append("chapter practical light was on before the fuse was replaced")
	var flashlight := player.get_node_or_null("CameraPivot/Camera3D/Flashlight") as SpotLight3D
	if flashlight == null or flashlight.visible: errors.append("flashlight already equipped on arrival")
	for path in ["CeilingLamp/Light", "LightingRig/WindowFill", "LightingRig/CorridorFill"]:
		var scene_light := main.get_node_or_null(path) as Light3D
		if scene_light != null and scene_light.light_energy > 0.01:
			errors.append("scene light %s was on before the fuse was replaced" % path)
	main.get_node("Door").interact(player)
	await create_timer(.6).timeout
	Input.action_press("move_forward")
	for _frame in range(108): await physics_frame
	Input.action_release("move_forward")
	if player.global_position.z > -3.4: errors.append("player could not walk from the bedroom into the hall")
	Input.action_press("move_forward")
	for _frame in range(20): await physics_frame
	Input.action_release("move_forward")
	main.get_node("KitchenDoor").interact(player)
	await create_timer(.6).timeout
	Input.action_press("move_left")
	for _frame in range(42): await physics_frame
	Input.action_release("move_left")
	if player.global_position.x > .95: errors.append("player could not enter the kitchen through the west opening")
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
	# Reach the ending through the same state transitions as the props.
	var run = chapter.state
	run.take_fuse()
	run.restore_power()
	run.hear_warning()
	run.read_notebook()
	run.receive_call(chapter.CHAPTER_TRANSMISSION)
	run.inspect_photo(true)
	run.move_frame()
	run.press_button()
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
	else:
		await _check_restart(run)
	if not await AudioTeardown.drain(self, current_scene):
		errors.append("Audio did not finish")
	if errors.is_empty():
		print("[ux-regressions] RESULT: PASS")
	else:
		for error in errors: push_error("[ux-regressions] " + error)
	quit(0 if errors.is_empty() else 1)

func _check_restart(previous: RefCounted) -> void:
	current_scene.play_button.pressed.emit()
	# Let both transition fades finish before sending the next input.
	await create_timer(1.0).timeout
	if current_scene == null or current_scene.scene_file_path != "res://scenes/cinematics/intro.tscn":
		errors.append("Play did not start the intro after returning to the menu")
		return
	_press_escape()
	await create_timer(1.0).timeout
	if current_scene == null or current_scene.scene_file_path != "res://scenes/main/arrival.tscn":
		errors.append("skipping the second intro did not reach the yard")
		return
	var chapter := current_scene.get_node("ChapterOne")
	if chapter.state == previous or chapter.entered_house or chapter.state.objective() != "fuse":
		errors.append("second run inherited chapter progress")
	if paused or has_group("modal_interaction") or not current_scene.get_node("Player").can_process():
		errors.append("second run did not restore player control")

func _press_escape() -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_ESCAPE
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)
