extends SceneTree
## Run in real time. Fixed FPS advances SceneTree timers independently of audio.
const AudioTeardown = preload("res://scripts/audio_teardown.gd")
var failures: Array[String] = []

func _initialize() -> void:
	Engine.max_fps = 120
	_run.call_deferred()

func _check(ok: bool, message: String) -> void:
	if not ok:
		failures.append(message)

func _run() -> void:
	create_timer(120.0).timeout.connect(func(): quit(1))
	var master := AudioServer.get_bus_index("Master")
	var original := AudioServer.is_bus_mute(master)
	for muted in [false, true]:
		AudioServer.set_bus_mute(master, muted)
		change_scene_to_file("res://scenes/main/main.tscn")
		await scene_changed
		await _check_call(current_scene.get_node("ChapterOne"), muted)
		if not await AudioTeardown.drain(self, current_scene):
			quit(1)
			return
	AudioServer.set_bus_mute(master, original)
	for failure in failures:
		push_error(failure)
	if failures.is_empty():
		print("[radio-audio] PASS")
	quit(int(not failures.is_empty()))

func _check_call(chapter: Node, muted: bool) -> void:
	var state = chapter.state
	var radio := chapter.hidden_radio as Radio
	var voice := radio.voice_player
	var label := chapter.hud.caption_label as Label
	state.take_fuse()
	state.restore_power()
	await create_timer(1.2).timeout
	_check(voice.current == chapter.PLEA and not state.heard.has(state.PLEA), "Missing plea")
	paused = true
	var frozen := voice.get_playback_position()
	await create_timer(.45).timeout
	_check(absf(voice.get_playback_position() - frozen) < .08, "Pause advanced audio")
	paused = false
	await _follow(voice, label, chapter.PLEA, muted)
	_check(state.heard.size() == 1 and state.heard.has(state.PLEA), "Plea did not finish")
	state.inspect_photo(true)
	# Interrupt on the last line, then restore power during the fade.
	radio.interact(null)
	chapter.tuner.play_button.pressed.emit()
	var last: RadioCaption = chapter.ORDER.caption_cues.back()
	while voice.current and voice.get_playback_position() < last.start_seconds + .08:
		await process_frame
	_check(not state.can_move_frame() and label.text == last.text, "Frame available during last phrase")
	state.powered = false
	_check(not chapter.radio_open and not label.visible and not state.can_move_frame(), "Lost last line")
	state.restore_power()
	radio.interact(null)
	chapter.tuner.play_button.pressed.emit()
	_check(not state.can_move_frame(), "Old attempt committed on restart")
	await _follow(voice, label, chapter.ORDER, muted)
	_check(state.can_move_frame() and state.heard.size() == 2, "Order not committed")
	state.powered = false
	state.restore_power()
	radio.interact(null)
	chapter.tuner.history_button.pressed.emit()
	_check(chapter.tuner.transcript.text.contains("retrato") and not voice.playing, "No completed transcript")

func _follow(voice: AudioStreamPlayer3D, label: Label, message: RecordedMessage, muted: bool) -> void:
	for cue in message.caption_cues:
		while voice.current and label.text != cue.text and voice.get_playback_position() < cue.start_seconds + .2:
			await process_frame
		var pos := voice.get_playback_position()
		print("[radio-audio] %s muted=%s %.3f s" % [message.identifier, muted, pos])
		_check(label.visible and label.text == cue.text and (cue.start_seconds == 0 or absf(pos - cue.start_seconds) < .12),
				"Wrong caption timing at %s" % cue.start_seconds)
	while voice.current:
		await process_frame
