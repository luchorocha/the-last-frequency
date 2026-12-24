extends SceneTree
## Exercise the page animation, the modal input lock and optional reading.
const AudioTeardown = preload("res://scripts/audio_teardown.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, detail: String) -> void:
	if not ok:
		failures.append(detail)

func _press(code: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)

func _run() -> void:
	var settings := root.get_node("Settings")
	settings.set_camera_motion(true)
	change_scene_to_file("res://scenes/main/main.tscn")
	await scene_changed
	await physics_frame
	var chapter := current_scene.get_node("ChapterOne")
	var player := current_scene.get_node("Player") as CharacterBody3D
	var hud := player.get_node("UI")
	var book := chapter.get_node("Research notebook")
	chapter.get_node("Workshop flashlight").interact(player)
	chapter.get_node("Spare fuse").interact(player)
	book.interact(player)
	chapter.board.interact(chapter.state, player)
	var view := chapter.note_view as CanvasLayer
	_check(not view.readable and view.page.scale.x < 1 and view.ink.modulate.a == 0, "Skipped page lift")
	var start := player.position
	Input.action_press("move_forward")
	_press(KEY_F)
	await create_timer(.1).timeout
	paused = true
	var size: Vector2 = view.page.scale
	await create_timer(.6).timeout
	_check(not view.readable and view.page.scale == size, "Animation advanced during pause")
	paused = false
	await create_timer(1.1).timeout
	Input.action_release("move_forward")
	_check(view.readable and not chapter.state.research_note_read and chapter.state.plea_pending,
			"Pending warning interrupted reading or unlocked the dial")
	_check(start.is_equal_approx(player.position) and not player.camera_pivot.flashlight.visible
			and not player.interaction_ray.enabled and not hud.prompt_label.visible,
			"Movement, flashlight or interaction leaked into reading")
	_press(KEY_ESCAPE)
	_check(not paused and chapter.note_view == null and chapter.reveal != null, "No handoff to warning")
	_press(KEY_SPACE)
	book.interact(player)
	_check(hud.caption_label.is_visible_in_tree() and hud.caption_label.text.contains("abajo")
			and hud.get_node("Captions").layer > chapter.note_view.layer, "Note covered radio caption")
	_press(KEY_ESCAPE)
	await create_timer(.6).timeout
	_check(not paused and not chapter.flags.research_note_read and not has_group("modal_interaction"),
			"Cancelled lift counted as a reading")
	chapter.hidden_radio.voice_player.fade_out()
	chapter.state.complete_message(chapter.state.PLEA)
	hud.clear_caption()
	book.interact(player)
	await create_timer(.6).timeout
	view = chapter.note_view
	_check(view.readable and chapter.flags.research_note_read and player.thought_voice.playing,
			"Reading failed to record discovery or start the thought")
	var page: Rect2 = view.page.get_global_rect()
	var footer: Rect2 = view.get_node("Footer").get_global_rect()
	var caption: Rect2 = hud.caption_label.get_global_rect()
	_check(root.get_visible_rect().encloses(page) and page.end.y <= footer.position.y
			and footer.end.y <= caption.position.y and root.get_visible_rect().encloses(caption),
			"Notebook, controls or wrapped subtitles overlap or leave the viewport")
	_check(view.ink.get_children().filter(func(label): return label.text == "88,7 MHz").size() == 2,
			"Missing matching readings")
	_press(KEY_E)
	player.stop_thought()
	await physics_frame
	chapter.hint_elapsed = 42
	settings.set_camera_motion(false)
	book.interact(player)
	view = chapter.note_view
	_check(not view.readable and view.page.scale == Vector2.ONE and is_zero_approx(view.page.rotation)
			and view.ink.modulate.a == 0, "Reduced motion did not repeat the fade in place")
	await create_timer(.4).timeout
	chapter._process(90.0)
	_check(view.readable and not player.thought_voice.playing and chapter.hint_elapsed < 43,
			"Re-reading advanced hints or replayed the one-shot thought")
	_press(KEY_ENTER)
	await physics_frame
	await physics_frame
	_check(chapter.note_view == null and not paused and player.interaction_ray.enabled
			and hud.prompt_label.visible, "Did not return control after reading")
	# A pending animation must be owned by the scene being unloaded.
	book.interact(player)
	change_scene_to_file("res://scenes/main/arrival.tscn")
	await scene_changed
	await create_timer(.6).timeout
	_check(not has_group("modal_interaction") and not current_scene.get_node("ChapterOne").state.research_note_read,
			"Notebook state survived scene change")
	if not await AudioTeardown.drain(self, current_scene):
		failures.append("Audio did not drain")
	for failure in failures:
		push_error(failure)
	if failures.is_empty():
		print("[notes] PASS")
	quit(int(not failures.is_empty()))
