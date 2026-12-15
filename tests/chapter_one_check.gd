extends SceneTree
## Headless state-flow check: godot --headless --path . -s res://tests/chapter_one_check.gd
const MAIN := "res://scenes/main/main.tscn"
var errors: Array[String] = []

func _initialize() -> void:
	var packed:=load(MAIN) as PackedScene
	if packed == null:
		quit(1)
		return
	var scene:=packed.instantiate()
	root.add_child(scene)
	await process_frame
	var chapter:=scene.get_node("ChapterOne")
	for required in ["original_message_heard", "first_warning_heard", "hall_explored", "fuse_found", "power_restored", "study_discovered", "documents_examined", "cassette_played", "radio_tuning_unlocked", "correct_frequency_found", "photographs_examined", "hidden_access_revealed", "chapter_completed"]:
		if not chapter.flags.has(required): errors.append("missing progression flag: " + required)
	chapter.handle_prop("fuse_box", "", "")
	if chapter.flags.power_restored: errors.append("power restored without spare fuse")
	chapter.handle_prop("photographs_examined", "", "")
	if chapter.flags.photographs_examined: errors.append("photographs were readable before the lights came on")
	chapter.handle_prop("fuse_found", "", "")
	chapter.handle_prop("fuse_box", "", "")
	if not chapter.flags.power_restored: errors.append("fuse did not restore power")
	for light: OmniLight3D in chapter.power_lights:
		if light.light_energy < 2.0: errors.append("practical lights stayed off after replacing the fuse")
	chapter.handle_prop("photographs_examined", "", "")
	if not chapter.flags.photographs_examined or not chapter.flags.hidden_access_revealed:
		errors.append("powered photographs did not reveal the stair access")
	for key in ["document_1", "document_2", "document_3"]: chapter.handle_prop(key, "", "")
	if not chapter.flags.documents_examined: errors.append("three documents did not complete investigation")
	chapter.handle_prop("cassette_played", "", "")
	chapter._open_radio()
	chapter.tuned_frequency=88.7
	chapter._update_radio_feedback()
	if not chapter.flags.correct_frequency_found: errors.append("target frequency did not trigger transmission")
	chapter.handle_prop("hidden_access_revealed", "", "")
	if not chapter.flags.hidden_access_revealed: errors.append("panel did not reveal after photo inspection")
	chapter.handle_prop("chapter_completed", "", "")
	if not chapter.flags.chapter_completed: errors.append("chapter ending did not trigger")
	if errors.is_empty(): print("[chapter1] RESULT: PASS")
	else:
		for error in errors: push_error("[chapter1] " + error)
	quit(0 if errors.is_empty() else 1)
