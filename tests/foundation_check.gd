extends SceneTree
## Check per-run discoveries, close-up ownership and restart in one process.
const AudioTeardown = preload("res://scripts/audio_teardown.gd")
const ChapterState = preload("res://scripts/world/chapter_state.gd")
const Plea = preload("res://resources/transmissions/plea.tres")
const Order = preload("res://resources/transmissions/order.tres")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, detail: String) -> void:
	if not ok:
		failures.append(detail)

func _press(code: Key) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.physical_keycode = code
	key.pressed = true
	root.push_input(key)
	key.pressed = false
	root.push_input(key)

func _check_call() -> void:
	_check(Plea.identifier == ChapterState.PLEA and Order.identifier == ChapterState.ORDER, "Message IDs")
	_check(Plea.subtitles.contains("abajo") and Order.subtitles.contains("retrato"), "Missing instructions")
	for recording: RecordedMessage in [Plea, Order]:
		var previous := -1.0
		for cue in recording.caption_cues:
			_check(cue.start_seconds > previous and cue.start_seconds < recording.clip.get_length()
					and not cue.text.is_empty() and not cue.text.contains("Mara"), "Invalid cue")
			previous = cue.start_seconds

func _check_state() -> void:
	var state := ChapterState.new()
	_check(state.objective() == "fuse" and not state.restore_power(), "Initial objective")
	_check(not state.read_notebook() and not state.complete_message(state.PLEA), "Early study visit")
	_check(not state.move_frame() and not state.press_button() and not state.end_demo(), "Premature access")
	_check(state.take_fuse() and not state.take_fuse() and state.objective() == "power", "Duplicate fuse")
	_check(state.restore_power() and state.plea_pending and state.objective().is_empty(), "Plea queued")
	_check(not state.complete_message(state.ORDER) and state.complete_message(state.PLEA), "Wrong order")
	_check(not state.complete_message(state.PLEA) and state.objective() == "receiver", "Early visit lost")
	_check(state.complete_message(state.ORDER) and not state.complete_message(state.ORDER), "Order repeated")
	_check(state.read_notebook() and state.objective() == "photo", "Late reading changed goal")
	state.powered = false
	state.inspect_photo(false)
	_check(not state.move_frame(), "Wrong photo moved")
	state.inspect_photo(true)
	_check(state.move_frame() and not state.move_frame() and state.objective() == "button", "Frame repeated")
	_check(state.press_button() and not state.press_button() and state.objective() == "stairs", "Panel repeated")
	_check(state.end_demo() and not state.end_demo() and state.objective().is_empty(), "Completion repeated")

func _run() -> void:
	_check_call()
	_check_state()
	change_scene_to_file("res://scenes/main/main.tscn")
	await scene_changed
	await physics_frame
	var chapter := current_scene.get_node("ChapterOne")
	var player := current_scene.get_node("Player") as CharacterBody3D
	var crosshair := player.hud.get_node("Crosshair") as Control
	var camera := player.camera as Camera3D
	var focus := Button.new()
	player.hud.add_child(focus)
	focus.grab_focus()
	var cursor := Input.mouse_mode
	chapter.get_node("Spare fuse").interact(player)
	chapter.get_node("Fuse box").interact(player)
	# The first warning must wait for an existing inspection to release control.
	chapter.get_node("Family photographs").interact(player)
	var position := player.position
	Input.action_press("move_forward")
	await create_timer(1.25).timeout
	Input.action_release("move_forward")
	_check(player.position.is_equal_approx(position) and not player.interaction_ray.enabled,
			"Movement during inspection")
	_check(not crosshair.visible and not player.hud.prompt_label.visible and not focus.has_focus(),
			"Gameplay UI obscured close-up")
	_check(chapter.state.plea_pending and chapter.reveal == null, "Warning overlapped photo")
	_press(KEY_ESCAPE)
	_check(not paused and chapter.photo_view == null and chapter.reveal.current,
			"Closing photo did not transfer control to reveal")
	_press(KEY_SPACE)
	await physics_frame
	_check(camera.current and not has_group("modal_interaction") and focus.has_focus(),
			"Reveal did not restore camera or focus")
	_check(Input.mouse_mode == cursor and crosshair.visible and player.hud.prompt_label.visible,
			"Cursor or prompts changed")
	# Unit-test the handoff separately from the real-time audio suite.
	chapter.hidden_radio.voice_player.fade_out()
	chapter.state.complete_message(ChapterState.PLEA)
	chapter.get_node("Research notebook").interact(player)
	await create_timer(.6).timeout
	_press(KEY_E)
	chapter.hidden_radio.interact(player)
	player.stop_thought()
	chapter.hidden_radio.voice_player.stop()
	player.hud.clear_message()
	player.hud.clear_caption()
	chapter._process(50.0)
	_check(chapter.radio_open and chapter.hint_level == 0, "Tuner did not suspend hints")
	var radio := chapter.hidden_radio as Radio
	var close_up := radio.tuning_camera
	var final_fov := close_up.fov
	_check(close_up.current and not camera.current and not crosshair.visible, "Missing receiver close-up")
	Input.action_press("move_forward")
	await create_timer(.08).timeout
	_check(close_up.fov > final_fov, "Missing camera approach")
	await create_timer(.25).timeout
	Input.action_release("move_forward")
	_check(is_equal_approx(close_up.fov, final_fov) and player.position.is_equal_approx(position)
			and not player.interaction_ray.enabled, "Camera did not settle or player moved while tuning")
	var viewport := root.get_visible_rect()
	var top: Rect2 = chapter.tuner.meter.get_global_rect()
	var bottom: Rect2 = chapter.tuner.instructions.get_global_rect()
	for part in [radio.tuning_window, radio.knob]:
		var bounds: AABB = part.get_aabb()
		for corner in 8:
			var point: Vector3 = part.to_global(bounds.get_endpoint(corner))
			var screen := close_up.unproject_position(point)
			_check(close_up.is_position_in_frustum(point) and viewport.has_point(screen)
					and top.end.y < screen.y and screen.y < bottom.position.y, "Dial obscured or off screen")
	_press(KEY_RIGHT)
	_check(chapter.tuner.readout.text == "88,7 MHz" and is_equal_approx(radio.needle.position.x, .0758),
			"Fixed frequency changed")
	_press(KEY_ESCAPE)
	_check(not chapter.radio_open and camera.current and focus.has_focus(), "Closing receiver lost focus")
	chapter.hidden_radio.interact(player)
	_press(KEY_ENTER)
	_check(radio.voice_player.current == Order, "No active message before restart")
	var previous: ChapterState = chapter.state
	# Unload with a modal still active, then start a second playthrough.
	change_scene_to_file("res://scenes/main/arrival.tscn")
	await scene_changed
	await physics_frame
	chapter = current_scene.get_node("ChapterOne")
	_check(chapter.state != previous and previous.research_note_read, "Reused previous run")
	_check(not chapter.entered_house and not chapter.state.plea_pending and not chapter.flags.power_restored,
			"New game inherited progress")
	_check(not has_group("modal_interaction") and not chapter.radio_open and chapter.photo_view == null
			and chapter.state.heard.is_empty(), "New game inherited close-up")
	_check(chapter.has_node("Spare fuse") and chapter.house.switch_handle.is_inside_tree()
			and not chapter.house.installed_fuse.visible and not chapter.house.hidden_button_body.visible,
			"Missing or incorrectly batched moving parts")
	if not await AudioTeardown.drain(self, current_scene):
		failures.append("Audio did not drain")
	for failure in failures:
		push_error(failure)
	if failures.is_empty():
		print("[foundation] PASS")
	quit(int(not failures.is_empty()))
