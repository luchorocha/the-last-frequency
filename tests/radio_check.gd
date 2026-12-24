extends SceneTree
## Fixed receiver, input isolation and memory review, independent of frame rate.
const AudioTeardown = preload("res://scripts/audio_teardown.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, detail: String) -> void:
	if not condition:
		failures.append(detail)

func _key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)

func _run() -> void:
	change_scene_to_file("res://scenes/main/main.tscn")
	await scene_changed
	await physics_frame
	var chapter := current_scene.get_node("ChapterOne")
	var player = chapter.player_body
	var radio := chapter.hidden_radio as Radio
	var view := chapter.tuner as CanvasLayer
	var state = chapter.state
	var needle := radio.needle.position
	var angle := radio.knob.basis
	state.take_fuse()
	state.restore_power()
	await create_timer(.4).timeout
	state.powered = false
	await create_timer(.7).timeout
	_check(not chapter.reveal and not radio.voice_player.playing, "Cancelled warmup ran")
	state.restore_power()
	await create_timer(1.2).timeout
	_check(radio.voice_player.current == chapter.PLEA and chapter.reveal.current, "Missing plea")
	_key(KEY_SPACE)
	_check(not chapter.reveal and radio.voice_player.current == chapter.PLEA, "Skip cancelled plea")
	for layer in [radio.reception.noise, radio.reception.hum]:
		_check(layer.playing and layer.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD, "Missing reception loop")
	state.powered = false
	await create_timer(.25).timeout
	_check(not radio.voice_player.playing and not radio.reception.hum.playing and state.heard.is_empty(),
			"Interrupted plea consumed")
	state.restore_power()
	state.complete_message(state.PLEA)
	radio.interact(player)
	_check(view.visible and not view.transcript.visible and view.play_button.has_focus(), "No pending action")
	for code in [KEY_A, KEY_D, KEY_LEFT, KEY_RIGHT]:
		_key(code)
	_check(needle == radio.needle.position and angle == radio.knob.basis, "Legacy key changed dial")
	view.history_button.pressed.emit()
	_check(view.transcript.text.contains("abajo") and not view.transcript.text.contains("retrato"),
			"History leaked the order")
	view.play_button.pressed.emit()
	_check(not view.transcript.visible and radio.voice_player.current == chapter.ORDER, "Lost message")
	var interrupted: Callable = radio.voice_player._finish
	_key(KEY_ESCAPE)
	_check(not view.visible and player.camera.current and not paused and not state.heard.has(state.ORDER),
			"Cancel advanced or stranded the player")
	radio.interact(player)
	_key(KEY_ENTER)
	interrupted.call()
	_check(not state.heard.has(state.ORDER), "Late completion committed the retry")
	_check(radio.voice_player.current == chapter.ORDER, "Immediate retry failed")
	state.powered = false
	_check(not view.visible and not player.hud.caption_label.visible, "Loss of power left overlay")
	state.restore_power()
	state.complete_message(state.ORDER)
	state.inspect_photo(true)
	state.move_frame()
	radio.interact(player)
	_check(view.transcript.visible and not view.play_button.visible, "No review after moving frame")
	view.history_button.pressed.emit()
	_check(view.transcript.text.contains("retrato") and not radio.voice_player.current, "Review replayed")
	paused = true
	await create_timer(.15).timeout
	paused = false
	var alternate := InputEventKey.new()
	alternate.keycode = KEY_K
	InputMap.action_erase_events("cancel")
	InputMap.action_add_event("cancel", alternate)
	_key(KEY_K)
	_check(not view.visible and not paused and state.heard.size() == 2, "Remapped dismissal")
	radio.interact(player)
	await process_frame
	var tap := InputEventScreenTouch.new()
	tap.position = view.close_button.get_global_rect().get_center()
	tap.pressed = true
	root.push_input(tap, true)
	tap.pressed = false
	root.push_input(tap, true)
	await process_frame
	_check(not view.visible and player.camera.current, "Touch close failed")
	if not await AudioTeardown.drain(self, current_scene):
		failures.append("Audio teardown")
	for detail in failures:
		push_error(detail)
	if failures.is_empty():
		print("[radio] PASS")
	quit(int(not failures.is_empty()))
