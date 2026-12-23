extends SceneTree
## Run in real time. Fixed FPS advances SceneTree timers independently of audio.
const AudioTeardown = preload("res://scripts/audio_teardown.gd")
const Call = preload("res://resources/transmissions/chapter_one_call.tres")
var failures: Array[String] = []

func _initialize() -> void:
	Engine.max_fps = 120
	_run.call_deferred()

func _check(ok: bool, message: String) -> void:
	if not ok:
		failures.append(message)

func _run() -> void:
	create_timer(30.0).timeout.connect(func(): quit(1))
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

func _check_interference(chapter: Node) -> void:
	var radio := chapter.hidden_radio as Radio
	var voice := radio.voice_player
	var label := chapter.hud.caption_label as Label
	chapter.tuned_frequency = 89.0
	radio.interact(chapter.player_body)
	await create_timer(.55).timeout
	_check(voice.playing and voice.stream == Call.filtered_clip and voice.stream != Call.clip
			and label.text == "Brian...", "Weak reception exposed the full call or lost the filtered words")
	var weak := voice.volume_linear
	var hiss := radio.reception.noise.volume_linear
	var signal_level: float = chapter.tuner.meter.value
	chapter.tuned_frequency = 88.9
	chapter._update_radio_feedback()
	await create_timer(.22).timeout
	chapter.tuned_frequency = 88.8
	chapter._update_radio_feedback()
	await create_timer(.25).timeout
	_check(not voice.playing and not label.visible, "Moving within a station inherited the previous wait")
	await create_timer(.3).timeout
	_check(voice.playing and voice.volume_linear > weak and radio.reception.noise.volume_linear < hiss
			and chapter.tuner.meter.value > signal_level and chapter.tuner.reception.text == "INTERFERENCIA",
			"Strength meter and mix did not follow the same station")
	await create_timer(1.0).timeout
	_check(not voice.playing and label.text == "Brian..." and chapter.state.heard_stations.is_empty(),
			"Filtered audio repeated, advanced the story or showed a later cue")

func _check_call(chapter: Node, muted: bool) -> void:
	var radio := chapter.hidden_radio as Radio
	var voice := radio.voice_player
	var label := chapter.hud.caption_label as Label
	chapter.state.take_fuse()
	chapter.state.restore_power()
	chapter.state.hear_warning()
	chapter.state.read_notebook()
	radio.finish_start()
	await _check_interference(chapter)
	chapter.tuned_frequency = 88.7
	chapter._update_radio_feedback()
	await create_timer(.55).timeout
	_check(not chapter.radio_open and voice.stream == Call.clip and voice.playing, "Missing call after lock")
	_check(label.text == "Brian..." and label.visible, "The first cue revealed later words")
	radio.interact(chapter.player_body)
	_check(not chapter.hud.message_label.visible, "Interaction revealed the full transcript during speech")
	paused = true
	var frozen := voice.get_playback_position()
	await create_timer(1.05).timeout
	_check(label.text == "Brian..." and absf(voice.get_playback_position() - frozen) < .08,
			"Audio or caption advanced while paused")
	paused = false
	for i in range(1, Call.caption_cues.size()):
		var previous := Call.caption_cues[i - 1] as RadioCaption
		var cue := Call.caption_cues[i] as RadioCaption
		while voice.playing and label.text == previous.text:
			await process_frame
		var seconds := voice.get_playback_position()
		print("[radio-audio] muted=%s cue=%s at %.3f s" % [muted, i, seconds])
		_check(label.visible and label.text == cue.text and absf(seconds - cue.start_seconds) < .10,
				"Cue %s drifted from the clip (muted=%s)" % [i, muted])
	while voice.playing:
		await process_frame
	radio.interact(chapter.player_body)
	_check(chapter.hud.message_label.text.contains("marco") and not voice.playing,
			"Finished transmission could not be reviewed without replaying it")
