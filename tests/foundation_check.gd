extends SceneTree
## Check per-run discoveries, close-up ownership and restart in one process.
const AudioTeardown = preload("res://scripts/audio_teardown.gd")
const ChapterState = preload("res://scripts/world/chapter_state.gd")
const Call = preload("res://resources/transmissions/chapter_one_call.tres")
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
	_check(Call.identifier == &"chapter_one_call" and is_equal_approx(Call.frequency_mhz, 88.7)
			and is_equal_approx(Call.tolerance_mhz, 0.08), "Chapter station changed")
	_check(Call.required_flags == PackedStringArray(["power_restored", "first_warning_heard", "research_note_read"])
			and Call.priority == 10 and Call.one_shot, "Chapter call requirements changed")
	_check(Call.subtitles == "Brian... en el pasillo todavía está la foto de ustedes tres. Mirá detrás del marco.",
			"Chapter call transcript changed")
	_check(Call.clip == preload("res://assets/audio/radio_call.wav"), "Missing chapter call audio")
	_check(Call.reception_width_mhz > Call.tolerance_mhz and is_equal_approx(Call.dwell_seconds, 0.4),
			"Invalid station reception settings")
	_check(Call.caption_cues.size() == 3, "Missing chapter call cues")
	var previous := -1.0
	for cue in Call.caption_cues:
		_check(cue.start_seconds > previous and cue.start_seconds < Call.clip.get_length()
				and not cue.text.is_empty(), "Invalid chapter call caption timing")
		previous = cue.start_seconds

func _check_state() -> void:
	var state := ChapterState.new()
	_check(state.objective() == "fuse" and not state.restore_power(), "Initial objective")
	_check(not state.read_notebook() and not state.receive_call(Call), "Early study visit")
	_check(not state.move_frame() and not state.press_button() and not state.finish(), "Premature access")
	_check(state.take_fuse() and not state.take_fuse() and state.objective() == "power", "Duplicate fuse")
	_check(state.restore_power() and state.warning_pending and state.objective().is_empty(), "Warning queued")
	_check(not state.restore_power() and state.hear_warning() and not state.warning_pending, "Power repeated")
	_check(not state.hear_warning() and state.objective() == "notes", "Early study not remembered")
	_check(state.read_notebook() and state.objective() == "tune", "Tuning gate")
	_check(state.receive_call(Call) and not state.receive_call(Call), "Call repeated")
	state.inspect_photo(false)
	_check(not state.move_frame(), "Wrong photo moved")
	state.inspect_photo(true)
	_check(state.move_frame() and not state.move_frame() and state.objective() == "button", "Frame repeated")
	_check(state.press_button() and not state.press_button() and state.objective() == "stairs", "Panel repeated")
	_check(state.finish() and not state.finish() and state.objective().is_empty(), "Completion repeated")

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
	_check(chapter.state.warning_pending and chapter.reveal == null, "Warning overlapped photo")
	_press(KEY_ESCAPE)
	_check(not paused and chapter.photo_view == null and chapter.reveal.current,
			"Closing photo did not transfer control to reveal")
	_press(KEY_SPACE)
	await physics_frame
	_check(camera.current and not has_group("modal_interaction") and focus.has_focus(),
			"Reveal did not restore camera or focus")
	_check(Input.mouse_mode == cursor and crosshair.visible and player.hud.prompt_label.visible,
			"Cursor or prompts changed")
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
	var dial := chapter.hidden_radio.dial_player as AudioStreamPlayer3D
	_press(KEY_LEFT)
	_check(chapter.tuner.dial_tenths == 875 and not dial.playing and dial.bus == &"Effects",
			"Lower dial limit moved or played a sound")
	chapter.tuned_frequency = 89.86
	_check(chapter.tuner.dial_tenths == 899, "MHz input was not rounded to a dial step")
	_press(KEY_RIGHT)
	dial.stop()
	_press(KEY_RIGHT)
	_check(chapter.tuner.dial_tenths == 900 and not dial.playing
			and chapter.tuner.readout.text.begins_with("90.0 MHz")
			and is_equal_approx(chapter.hidden_radio.needle.position.x, .12),
			"Upper dial limit, readout or needle drifted")
	chapter.tuned_frequency = 80.0
	chapter._update_radio_feedback()
	_check(chapter.tuner.readout.text.begins_with("87.5 MHz")
			and is_equal_approx(chapter.hidden_radio.needle.position.x, .035),
			"Lower dial limit lost its readout or needle")
	_press(KEY_RIGHT)
	_check(is_equal_approx(chapter.tuned_frequency, 87.6) and dial.playing, "Right arrow did not tune audibly")
	var pitch := dial.pitch_scale
	_press(KEY_A)
	_check(is_equal_approx(chapter.tuned_frequency, 87.5) and dial.playing and pitch != dial.pitch_scale,
			"A did not tune back audibly")
	_press(KEY_ENTER)
	_check(not chapter.radio_open and not paused and not dial.playing and camera.current and crosshair.visible,
			"Confirm did not silence and close tuner")
	var alternate := InputEventKey.new()
	alternate.keycode = KEY_K
	InputMap.action_erase_events("tune_right")
	InputMap.action_add_event("tune_right", alternate)
	chapter.hidden_radio.interact(player)
	_check(chapter.tuner.instructions.text.contains("K"), "Tuner ignored the current binding")
	_press(KEY_D)
	_check(is_equal_approx(chapter.tuned_frequency, 87.5), "Old key still tuned the radio")
	_press(KEY_K)
	_press(KEY_ESCAPE)
	_check(not chapter.radio_open and not paused and focus.has_focus() and not dial.playing
			and camera.current and Input.mouse_mode == cursor, "Esc left tuner active")
	chapter.hidden_radio.interact(player)
	_check(is_equal_approx(chapter.tuned_frequency, 87.6) and not dial.playing, "Dial changed on re-open")
	_press(KEY_K)
	var distant_level := dial.volume_db
	for i in 7: # 88.4 MHz, near the first fragment but still outside its lock range.
		_press(KEY_K)
	_check(dial.playing and dial.volume_db < distant_level and dial.pitch_scale < pitch, "Static ignored proximity")
	var previous: ChapterState = chapter.state
	# Unload with a modal still active, then start a second playthrough.
	change_scene_to_file("res://scenes/main/arrival.tscn")
	await scene_changed
	await physics_frame
	chapter = current_scene.get_node("ChapterOne")
	_check(chapter.state != previous and previous.research_note_read, "Reused previous run")
	_check(not chapter.entered_house and not chapter.state.warning_pending and not chapter.flags.power_restored,
			"New game inherited progress")
	_check(not has_group("modal_interaction") and not chapter.radio_open and chapter.photo_view == null
			and is_equal_approx(chapter.tuned_frequency, 87.5), "New game inherited close-up")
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
