extends SceneTree
## Use real time so the Theora decoder and the audio clock stay together.
const AudioTeardown = preload("res://scripts/audio_teardown.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	create_timer(42.0).timeout.connect(func(): quit(1))
	# Skip on the first frame, while the menu transition still owns the fade.
	change_scene_to_file("res://scenes/menu/main_menu.tscn")
	await scene_changed
	current_scene.play_button.pressed.emit()
	await scene_changed
	assert(current_scene.scene_file_path == "res://scenes/cinematics/intro.tscn")
	assert(root.get_node("SceneTransition").transitioning)
	_press_space()
	_press_space()
	await scene_changed
	assert(current_scene.scene_file_path == "res://scenes/main/arrival.tscn")
	await root.get_node("SceneTransition").transition_finished
	var ambience := AudioServer.get_bus_effect(AudioServer.get_bus_index("Ambience"), 0) as AudioEffectAmplify
	for skip in [true, false]:
		if skip:
			change_scene_to_file("res://scenes/menu/main_menu.tscn")
			await scene_changed
			var rain := current_scene.get_node("Rain") as AudioStreamPlayer
			await create_timer(.95).timeout
			assert(rain.playing and rain.volume_db > -20)
			current_scene.play_button.pressed.emit()
			await create_timer(.18).timeout
			assert(rain.volume_db < -25)
			await scene_changed
			assert(not is_instance_valid(rain))
		else:
			change_scene_to_file("res://scenes/cinematics/intro.tscn")
			await scene_changed
		var intro := current_scene
		var voice := intro.get_node("PhoneVoice") as AudioStreamPlayer
		var video := intro.get_node("VideoPlayer") as VideoStreamPlayer
		var caption := intro.get_node("Subtitle") as Label
		assert(voice.bus == &"Dialogue" and video.bus == &"Ambience")
		await create_timer(8.0).timeout
		assert(not voice.playing and not caption.visible)
		await create_timer(2.5).timeout
		assert(voice.playing and caption.visible and is_zero_approx(video.volume_db)
				and is_equal_approx(ambience.volume_db, -8.0))
		var bounds := caption.get_global_rect()
		assert(caption.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER
				and caption.vertical_alignment == VERTICAL_ALIGNMENT_BOTTOM
				and is_equal_approx(bounds.get_center().x, root.get_visible_rect().get_center().x)
				and bounds.end.y >= root.get_visible_rect().end.y * .9
				and not bounds.intersects(intro.get_node("SkipHint").get_global_rect()))
		if skip:
			_press_space()
			assert(not voice.playing and not caption.visible and not intro.is_processing() and intro.recap_pending)
		else:
			await create_timer(8.6).timeout
			assert(not voice.playing and not caption.visible and intro.next_cue == 4)
		await scene_changed
		assert(current_scene.scene_file_path == "res://scenes/main/arrival.tscn")
		assert(is_zero_approx(ambience.volume_db))
		await create_timer(.7).timeout
	if not await AudioTeardown.drain(self, current_scene):
		quit(1)
		return
	print("[intro-voice] PASS")
	quit()

func _press_space() -> void:
	var key := InputEventKey.new()
	key.keycode = KEY_SPACE
	key.pressed = true
	root.push_input(key)
