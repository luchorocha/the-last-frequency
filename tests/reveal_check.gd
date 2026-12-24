extends SceneTree

const AudioTeardown = preload("res://scripts/audio_teardown.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	create_timer(20).timeout.connect(func(): quit(1))
	var settings := root.get_node("Settings")
	var original: bool = settings.camera_motion
	for skip in [true, false]:
		settings.set_camera_motion(skip)
		settings.reload()
		assert(settings.camera_motion == skip)
		var scene := (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
		root.add_child(scene)
		await physics_frame
		var chapter := scene.get_node("ChapterOne")
		var camera := scene.get_node("Player/CameraPivot/Camera3D")
		var flash := camera.get_node("Flashlight")
		chapter.get_node("Workshop flashlight").interact(scene.get_node("Player"))
		assert(not flash.visible)
		flash.toggle()
		assert(flash.visible)
		Input.action_press("move_forward")
		Input.action_press("run")
		for frame in 40: await physics_frame
		Input.action_release("run")
		Input.action_release("move_forward")
		assert((camera.fov > 75) == skip and flash.light_energy > 0)
		assert(skip or camera.position == Vector3.ZERO)
		var moon := scene.get_node("LightingRig/Moonlight") as Light3D
		var fill := scene.get_node("LightingRig/WindowFill") as Light3D
		var night := Vector2(moon.light_energy, fill.light_energy)
		assert(night.x > 0 and night.y > 0)
		var environment: Environment = scene.get_node("WorldEnvironment").environment
		assert(environment.ambient_light_energy > 0 and environment.ambient_light_energy < .18)
		chapter.handle_prop("fuse_found", "", "")
		chapter.handle_prop("fuse_box", "", "")
		await create_timer(1.25).timeout
		assert(chapter.state.plea_pending and chapter.reveal.current)
		assert(has_group("modal_interaction") and not camera.current)
		assert(is_equal_approx(environment.ambient_light_energy, .18))
		assert(night == Vector2(moon.light_energy, fill.light_energy))
		var hud := scene.get_node("Player/UI")
		assert(hud.caption_label.text.contains("estoy abajo"))
		var remaining: float = hud.caption_timer.time_left
		paused = true
		var pose: Transform3D = chapter.reveal.transform
		await create_timer(.2).timeout
		assert(chapter.reveal.transform == pose)
		assert(is_equal_approx(hud.caption_timer.time_left, remaining))
		paused = false
		if skip:
			var key := InputEventKey.new()
			key.keycode = KEY_SPACE
			key.pressed = true
			root.push_input(key)
		else:
			await create_timer(2.0).timeout
		await process_frame
		assert(camera.current and not has_group("modal_interaction"))
		assert(is_equal_approx(chapter.hidden_radio.needle.position.x, .0758))
		if skip:
			# Interrupt the power-on burst and moving needle together.
			chapter.hidden_radio.power_on()
			chapter.sequences.start_reveal()
			await create_timer(.12).timeout
			assert(chapter.hidden_radio.static_player.playing and chapter.reveal.current)
			chapter.state.powered = false
			await create_timer(.2).timeout
			assert(camera.current and not has_group("modal_interaction"))
			assert(not chapter.hidden_radio.static_player.playing and not chapter.hidden_radio.voice_player.playing)
			assert(not chapter.hidden_radio.display_material.emission_enabled and not hud.caption_label.visible)
		scene.queue_free()
		await process_frame
	settings.set_camera_motion(original)
	if not await AudioTeardown.drain(self):
		quit(1)
		return
	print("[reveal] PASS")
	quit()
