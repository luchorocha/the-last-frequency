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
	await process_frame
	var player := main.get_node("Player") as CharacterBody3D
	var chapter := main.get_node("ChapterOne")
	var pause := main.get_node("PauseMenu")
	if not is_zero_approx(player.position.y): errors.append("player spawn origin is not aligned to floor y=0")
	if chapter.get_node_or_null("Phone message") != null: errors.append("duplicate physical intro message prop still exists")
	if main.get_node_or_null("Radio") == null: errors.append("desk radio is missing")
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
	if player.global_position != original_position: errors.append("player position changed across pause/resume")
	if DisplayServer.get_name() != "headless" and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		errors.append("mouse was not recaptured on resume")
	if errors.is_empty():
		print("[ux-regressions] RESULT: PASS")
	else:
		for error in errors: push_error("[ux-regressions] " + error)
	quit(0 if errors.is_empty() else 1)
