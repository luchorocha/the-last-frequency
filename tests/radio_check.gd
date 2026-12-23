extends SceneTree
## Run with tools/test.sh radio. Catalog selection should be independent of file order.
const AudioTeardown = preload("res://scripts/audio_teardown.gd")
const ChapterState = preload("res://scripts/world/chapter_state.gd")
const Catalog = preload("res://resources/transmissions/chapter_one.tres")
const Call = preload("res://resources/transmissions/chapter_one_call.tres")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, message: String) -> void:
	if not ok:
		failures.append(message)

func _key(code: Key, pressed: bool, echo := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	event.echo = echo
	root.push_input(event)

func _press(code: Key) -> void:
	_key(code, true)
	_key(code, false)

func _mouse(point: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = point
	event.pressed = pressed
	root.push_input(event, true)

func _move(point: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = point
	event.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(event, true)

func _touch(id: int, point: Vector2, pressed: bool, canceled := false) -> void:
	var event := InputEventScreenTouch.new()
	event.index = id
	event.position = point
	event.pressed = pressed
	event.canceled = canceled
	root.push_input(event, true)

func _swipe(id: int, point: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = id
	event.position = point
	root.push_input(event, true)

func _check_touch(chapter: Node, player: Node) -> void:
	var radio := chapter.hidden_radio as Radio
	var camera := radio.tuning_camera
	var tuner := chapter.tuner as CanvasLayer
	var scale := radio.tuning_window.global_position
	var low := camera.unproject_position(scale - Vector3.RIGHT * .0425)
	var high := camera.unproject_position(scale + Vector3.RIGHT * .0425)
	var knob := camera.unproject_position(radio.knob.global_position)
	_touch(2, knob, true)
	_touch(3, high, true)
	_swipe(3, high)
	_touch(3, high, false)
	_check(tuner.dial_tenths == 875, "Second finger stole a drag")
	_swipe(2, knob + Vector2((high.x - low.x) * .23, 0))
	_touch(2, knob, false, true)
	_swipe(2, low)
	_check(tuner.dial_tenths == 878, "Touch drag or cancellation failed")
	_touch(0, high, true)
	_check(tuner.dial_tenths == 900, "Tapping the scale missed the upper stop")
	_swipe(0, low)
	_touch(0, low, false)
	_check(tuner.dial_tenths == 875, "Dragging the scale missed the lower stop")
	_touch(0, tuner.close_button.get_global_rect().get_center(), true)
	_check(not chapter.radio_open and player.camera.current and not paused, "Touch failed to close the receiver")
	radio.interact(player)

func _check_mouse(chapter: Node, player: Node) -> void:
	var radio := chapter.hidden_radio as Radio
	var camera := radio.tuning_camera
	var tuner := chapter.tuner as CanvasLayer
	var scale := radio.tuning_window.global_position
	var low := camera.unproject_position(scale - Vector3.RIGHT * .0425)
	var high := camera.unproject_position(scale + Vector3.RIGHT * .0425)
	var call := camera.unproject_position(scale - Vector3.RIGHT * .0017)
	var knob := camera.unproject_position(radio.knob.global_position)
	_mouse(Vector2(24, 24), true)
	_move(high)
	_mouse(high, false)
	_check(tuner.dial_tenths == 875, "Dragging the background moved the dial")
	_mouse(call, true)
	_check(tuner.dial_tenths == 887 and tuner.reception.text == "SINTONIZANDO…", "Scale click missed 88.7")
	_move(high + Vector2(200, 0))
	_mouse(high, false)
	_check(tuner.dial_tenths == 900, "Scale drag exceeded the upper stop")
	_mouse(knob, true)
	_check(tuner.dial_tenths == 900, "Grabbing the knob changed the frequency")
	_move(knob - Vector2((high.x - low.x) * .23, 0))
	_check(tuner.dial_tenths == 897, "Knob drag did not tune in fine steps")
	_press(KEY_ESCAPE)
	radio.interact(player)
	_move(low)
	_mouse(low, false)
	_check(tuner.dial_tenths == 897, "Reopening inherited a drag")
	_mouse(high, true)
	_move(low)
	_mouse(low, false)
	_move(call)
	await process_frame
	_check(tuner.dial_tenths == 875, "Releasing the mouse did not stop the drag")
	var close: Vector2 = tuner.close_button.get_global_rect().get_center()
	_mouse(close, true)
	_mouse(close, false)
	_check(not chapter.radio_open and player.camera.current and not paused, "Close button did not return control")
	radio.interact(player)
	await create_timer(.45).timeout
	_check(chapter.state.heard_stations.is_empty(), "Scale drag left a pending call")

func _check_held_input(chapter: Node, player: Node) -> void:
	var tuner := chapter.tuner as CanvasLayer
	_key(KEY_D, true)
	_key(KEY_D, true, true)
	await create_timer(.2).timeout
	_check(tuner.dial_tenths == 876, "Key echo or early repeat moved the dial")
	await create_timer(.45).timeout
	_check(tuner.dial_tenths in [880, 881], "Held input did not repeat at the expected rate")
	_key(KEY_LEFT, true)
	_key(KEY_D, false)
	await create_timer(.34).timeout
	_key(KEY_LEFT, false)
	var stopped: int = tuner.dial_tenths
	await create_timer(.35).timeout
	_check(stopped in [878, 879] and tuner.dial_tenths == stopped, "Reverse or release failed")
	_key(KEY_RIGHT, true)
	await create_timer(2.8).timeout
	_check(tuner.dial_tenths == 900 and chapter.state.heard_stations.is_empty(),
			"Held sweep missed the upper stop or locked a station")
	_key(KEY_RIGHT, false)
	_key(KEY_A, true)
	_press(KEY_ESCAPE)
	chapter.hidden_radio.interact(player)
	await create_timer(.45).timeout
	_check(tuner.dial_tenths == 899, "Reopening inherited a held key")
	_key(KEY_A, false)
	_key(KEY_A, true)
	await create_timer(2.9).timeout
	_key(KEY_A, false)
	_check(tuner.dial_tenths == 875 and chapter.state.heard_stations.is_empty(),
			"Reverse sweep missed the lower stop or locked a station")

func _check_reception(chapter: Node, player: Node) -> void:
	var radio := chapter.hidden_radio as Radio
	var noise := radio.reception.noise
	var hum := radio.reception.hum
	var burst := radio.static_player.stream as AudioStreamWAV
	_check(burst.loop_mode == AudioStreamWAV.LOOP_DISABLED and is_equal_approx(burst.get_length(), 1.0),
			"Power-on burst was replaced by a loop")
	await create_timer(.18).timeout
	for layer in [noise, hum]:
		var loop := layer.stream as AudioStreamWAV
		_check(layer.playing and layer.bus == &"Effects" and loop.loop_mode == AudioStreamWAV.LOOP_FORWARD
				and loop.loop_begin == 0 and loop.loop_end * 2 == loop.data.size(), "Missing continuous reception")
	var playing := noise.get_stream_playback()
	var initial := noise.volume_linear
	var buzz := hum.volume_linear
	for step in 9:
		_press(KEY_D)
	_check(is_equal_approx(initial, noise.volume_linear), "A dial step changed gain abruptly")
	await create_timer(.18).timeout
	_check(noise.volume_linear < initial and hum.volume_linear < buzz
			and noise.get_stream_playback() == playing, "Tuning restarted or failed to soften the loops")
	_press(KEY_ESCAPE)
	_check(noise.playing and hum.playing, "Closing the dial skipped the fade")
	radio.interact(player)
	await create_timer(.18).timeout
	_check(noise.playing and hum.playing, "Old fade stopped a reopened receiver")
	_press(KEY_ESCAPE)
	await create_timer(.18).timeout
	_check(not noise.playing and not hum.playing, "Reception continued outside the dial")
	radio.interact(player)
	for step in 9:
		_press(KEY_A)

func _check_power_loss(chapter: Node, player: Node) -> void:
	var radio := chapter.hidden_radio as Radio
	chapter.tuned_frequency = 88.7
	chapter._update_radio_feedback()
	await create_timer(.2).timeout
	chapter.state.powered = false
	_check(not chapter.radio_open and player.camera.current and not radio.display_material.emission_enabled,
			"Power loss left the dial lit or the player trapped")
	await create_timer(.45).timeout
	_check(chapter.state.heard_stations.is_empty() and not radio.reception.hum.playing,
			"Power loss left a pending lock or a hum")
	chapter.state.restore_power()
	radio.interact(player)
	_press(KEY_RIGHT)
	await create_timer(.55).timeout
	_check(radio.voice_player.playing and chapter.hud.caption_label.visible, "No interference after restoring power")
	chapter.state.powered = false
	_check(not chapter.hud.caption_label.visible and radio.voice_player.playing, "Skipped voice fade on power loss")
	await create_timer(.17).timeout
	_check(not radio.voice_player.playing and not radio.reception.noise.playing, "Powered-off receiver still audible")
	chapter.state.restore_power()
	chapter.tuned_frequency = 87.5
	radio.interact(player)

func _check_catalog() -> void:
	var run := ChapterState.new()
	run.take_fuse()
	run.restore_power()
	run.hear_warning()
	for station in Catalog.stations:
		_check(not run.can_receive(station), "Station available before the notebook")
		_check(station.clip != null and not station.subtitles.is_empty(), "Missing voice or caption")
	run.read_notebook()
	_check(Catalog.nearest(875, run.can_receive) == null, "Static selected a distant signal")
	var fragment := Catalog.nearest(885, run.can_receive)
	_check(fragment.identifier == &"name_fragment", "Priority overrode distance")
	_check(Catalog.nearest(886, run.can_receive) == Call, "Priority did not break a tie")
	_check(run.receive_call(fragment) and run.can_receive(fragment) and run.objective() == "tune",
			"Optional fragment advanced the chapter or blocked replay")
	_check(run.receive_call(Call) and Catalog.nearest(887, run.can_receive) == fragment,
			"Already heard one-shot masked an eligible signal")
	var next_run := ChapterState.new()
	_check(next_run.heard_stations.is_empty(), "Station history leaked across runs")

	var tied := RadioCatalog.new()
	var other := fragment.duplicate() as RadioTransmission
	other.identifier = &"another"
	other.frequency_mhz = 88.7
	tied.stations.assign([fragment, other])
	_check(tied.nearest(886, run.can_receive) == other, "Stable ID lost a tie")
	tied.stations.reverse()
	_check(tied.nearest(886, run.can_receive) == other, "File order changed the winner")
	other.required_flags = PackedStringArray(["hidden_access_revealed"])
	_check(tied.nearest(887, run.can_receive) == fragment, "Unmet requirement masked a signal")

func _run() -> void:
	_check_catalog()
	change_scene_to_file("res://scenes/main/main.tscn")
	await scene_changed
	var chapter := current_scene.get_node("ChapterOne")
	var player := current_scene.get_node("Player")
	var radio := chapter.hidden_radio as Radio
	var played: Array[StringName] = []
	chapter.tuner.locked.connect(func(station): played.append(station.identifier))
	chapter.state.take_fuse()
	chapter.state.restore_power()
	chapter.state.hear_warning()
	radio.finish_start()
	radio.interact(player)
	_check(not chapter.radio_open, "Dial opened without reading the notebook")
	chapter.state.read_notebook()
	root.get_node("Settings").set_camera_motion(false)
	var camera := radio.tuning_camera
	var pose := camera.transform
	var fov := camera.fov
	radio.interact(player)
	_check(chapter.tuner.station == null and chapter.tuner.meter.value == 0, "No static at 87.5")
	await _check_reception(chapter, player)
	await _check_power_loss(chapter, player)
	await _check_held_input(chapter, player)
	await _check_mouse(chapter, player)
	_check_touch(chapter, player)
	var index := radio.knob.get_node("Index") as Node3D
	var dim := radio.display_material.emission_energy_multiplier
	_check(radio.knob.is_in_group("no_batch") and index.global_position.x < radio.knob.global_position.x,
			"Tuning knob was batched or does not point to the low end")
	for step in 9:
		_press(KEY_D)
	var strength: float = chapter.tuner.meter.value
	_check(absf(strength - 100 * (1 - smoothstep(0, .35, .1))) < 1, "Wrong reception curve")
	var near_signal := radio.display_material.emission_energy_multiplier
	_check(near_signal > dim and is_equal_approx(radio.needle.position.x, .035 + 9 * .0034),
			"Backlight or needle did not follow the dial")
	_press(KEY_D)
	await create_timer(.2).timeout
	_check(camera.current and camera.transform == pose and camera.fov == fov
			and chapter.tuner.reception.text == "SINTONIZANDO…", "Reduced motion moved or hid the tuner")
	paused = true
	await create_timer(.5).timeout
	_check(played.is_empty(), "Dwell advanced while paused")
	paused = false
	chapter.tuner.refresh()
	await create_timer(.24).timeout
	_check(chapter.radio_open and radio.voice_player.playing and chapter.hud.caption_label.text == "Brian...",
			"Name fragment closed the dial or lost its caption")
	_check(chapter.tuner.reception.text == "SEÑAL" and chapter.hud.get_node("Captions").layer > chapter.tuner.layer
			and chapter.tuner.instructions.get_global_rect().end.y <= chapter.hud.caption_label.get_global_rect().position.y,
			"Signal or controls obscured the fragment caption")
	_check(radio.display_material.emission_energy_multiplier > near_signal and chapter.tuner.meter.value == 100,
			"Playback reset the tuned backlight or meter")
	chapter.tuner.refresh()
	await create_timer(.45).timeout
	_check(played == [&"name_fragment"], "A stationary dial replayed a fragment")
	var level := radio.voice_player.volume_linear
	_press(KEY_D)
	_check(radio.voice_player.playing and not chapter.hud.caption_label.visible,
			"Retuning cut the voice abruptly or kept the old caption")
	await create_timer(.04).timeout
	_check(radio.voice_player.volume_linear < level and radio.voice_player.volume_linear > 0,
			"Fragment gain did not fade")
	await create_timer(.1).timeout
	_check(not radio.voice_player.playing, "Retuning left the fragment active")
	# Sweep past the required station without unlocking the photo.
	for step in 12:
		_press(KEY_D)
		await physics_frame
	await create_timer(.45).timeout
	_check(chapter.radio_open and chapter.hud.caption_label.text == "Nunca supe..."
			and played == [&"name_fragment", &"future_echo"]
			and not chapter.state.correct_frequency_found, "Sweep failed to reach the echo")
	_check(index.global_position.x > radio.knob.global_position.x, "Knob did not turn clockwise")
	_press(KEY_ESCAPE)
	_check(radio.voice_player.playing and not chapter.hud.caption_label.visible and not paused,
			"Dismissal skipped the fade or kept the old caption")
	await create_timer(.15).timeout
	_check(not radio.voice_player.playing, "Dismissal left the fragment active")

	radio.interact(player)
	for step in 11:
		_press(KEY_A)
		await physics_frame
	await create_timer(.2).timeout
	_press(KEY_LEFT)
	await create_timer(.3).timeout
	_check(chapter.radio_open and played.size() == 2, "Retuning left a pending lock")
	_press(KEY_RIGHT)
	await create_timer(.25).timeout
	_press(KEY_ENTER)
	await create_timer(.45).timeout
	_check(not chapter.radio_open and played.size() == 2, "Closing the dial left a pending lock")

	radio.interact(player)
	_check(chapter.tuner.dial_tenths == 887, "Reopening changed the frequency")
	await create_timer(.36).timeout
	_check(chapter.radio_open and played.size() == 2, "Reopening inherited dwell time")
	await create_timer(.09).timeout
	_check(not chapter.radio_open and player.camera.current and chapter.state.correct_frequency_found
			and played == [&"name_fragment", &"future_echo", &"chapter_one_call"],
			"Stable reception did not deliver the call exactly once")
	await create_timer(.18).timeout
	_check(not radio.static_player.playing and not radio.reception.noise.playing
			and not radio.reception.hum.playing, "Clean call replayed the burst or retained noise")
	chapter.state.powered = false
	await create_timer(.2).timeout
	_check(not radio.voice_player.playing and not radio.voice_player.is_processing()
			and not chapter.hud.caption_label.visible, "Interrupted call kept audio or pending captions")
	if not await AudioTeardown.drain(self, current_scene):
		failures.append("Audio did not drain")
	for failure in failures:
		push_error(failure)
	if failures.is_empty():
		print("[radio] PASS")
	quit(int(not failures.is_empty()))
