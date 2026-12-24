extends SceneTree
## Run with --headless --fixed-fps 60 -s res://tests/storm_check.gd
const AudioTeardown = preload("res://scripts/audio_teardown.gd")
const Layout = preload("res://scripts/world/house_layout.gd")
const VOICE = preload("res://assets/audio/thoughts/return_home.wav")
var errors: Array[String] = []
var player: CharacterBody3D
var storm: Node3D
var steps: AudioStreamPlayer

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, reason: String) -> void:
	if not ok:
		errors.append(reason)

func _frames(count: int) -> void:
	for i in count:
		await physics_frame

func _walk(action: String, count: int) -> int:
	var sounds := 0
	Input.action_press(action)
	var last := steps.stream
	for i in count:
		await physics_frame
		if last != steps.stream:
			last = steps.stream
			sounds += 1
	Input.action_release(action)
	player.velocity = Vector3.ZERO
	await _frames(3)
	return sounds

func _run() -> void:
	var scene := (load("res://scenes/main/arrival.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	current_scene = scene
	player = scene.get_node("Player")
	storm = scene.get_node("Storm")
	steps = storm.get_node("Steps")
	var receiver := scene.get_node("ChapterOne").hidden_radio as Radio
	for name in ["Dialogue", "Ambience", "Effects"]:
		var index := AudioServer.get_bus_index(name)
		_check(index > 0 and AudioServer.get_bus_send(index) == &"Master", "Missing audio bus " + name)
	for speech in [player.thought_voice, receiver.voice_player]:
		_check(speech.bus == &"Dialogue", "Wrong voice bus for " + speech.name)
	_check(storm.yard.bus == &"OutdoorRain" and AudioServer.get_bus_send(AudioServer.get_bus_index("OutdoorRain")) == &"Ambience", "Rain route")
	for sound in [steps, storm.creak]:
		_check(sound.bus == &"Room" and AudioServer.get_bus_send(AudioServer.get_bus_index("Room")) == &"Effects", "Room route")
	for effect in [receiver.static_player]:
		_check(effect.bus == &"Effects", "Wrong effects bus for " + effect.name)
	for sound in [storm.roof, storm.thunder]:
		_check(sound.bus == &"Ambience", "Wrong ambience bus for " + sound.name)
	var settings := root.get_node("Settings")
	var quality: String = settings.quality
	await _frames(5)
	var exterior := scene.get_node("Exterior")
	_check(exterior.get_node("Puddles").visible and exterior.wind_materials.size() == 2, "Missing wet path or wind")
	var flash := player.get_node("CameraPivot/Camera3D/Flashlight") as PlayerFlashlight
	flash.set_enabled(true)
	flash.update_dust(2.0, 0.0)
	_check(not flash.dust.visible, "Dust outside the house")
	flash.set_enabled(false)
	for sound in [storm.yard, storm.roof]:
		_check(sound.playing and sound.stream.loop, "Missing continuous rain on " + sound.name)
	var panes: Array[ShaderMaterial] = []
	var glass: Array[AudioStreamPlayer3D] = []
	var clocks: Array[float] = []
	_check(storm.windows.size() == 6, "Storm did not reach all six windows")
	var rain_bounds: AABB = storm.rain.custom_aabb
	var rain_span: Vector2 = storm.rain.material_override.get_shader_parameter("rain_span")
	_check(rain_span.x > 0 and rain_span.y > 0, "Rain has no area around the player")
	for window: StaticBody3D in storm.windows:
		_check(rain_bounds.has_point(window.global_position + window.global_basis.x * 6),
				"Rain culled outside " + window.name)
		var sound := window.get_node("GlassRain") as AudioStreamPlayer3D
		glass.append(sound)
		_check(sound.bus == &"Ambience" and sound.playing and sound.stream.loop,
				"Missing glass ambience on " + window.name)
		_check(sound.max_distance < 7 and sound.global_position == window.global_position,
				"Detached or distant glass audio on " + window.name)
		var drops := window.get_node("Raindrops") as MeshInstance3D
		var material := drops.material_override as ShaderMaterial
		var size := (drops.mesh as QuadMesh).size
		_check(is_equal_approx(material.get_shader_parameter("pane_aspect"), size.y / size.x),
				"Distorted raindrops on " + window.name)
		var clock: float = material.get_shader_parameter("elapsed")
		_check(material not in panes and clock not in clocks, "Identical drops on " + window.name)
		panes.append(material)
		clocks.append(clock)
	settings.set_quality("low")
	var low: int = storm.rain.multimesh.visible_instance_count
	settings.set_quality("high")
	_check(low > 0 and low < storm.rain.multimesh.visible_instance_count, "Rain ignored quality")
	settings.set_quality(quality)
	var ambience := AudioServer.get_bus_effect(AudioServer.get_bus_index("Ambience"), 0) as AudioEffectAmplify
	var effects := AudioServer.get_bus_effect(AudioServer.get_bus_index("Effects"), 0) as AudioEffectAmplify
	var outdoors: float = storm.yard.volume_db
	_check(outdoors > storm.roof.volume_db, "Yard mix is muffled")
	storm.next_creak = 0.0
	_check(await _walk("move_forward", 24) == 1, "Expected one walking step")
	_check(steps.stream.resource_path.contains("step_stone"), "No stone on the front walk")
	player.position.x = 0.0
	Input.action_press("run")
	_check(await _walk("move_forward", 60) == 3, "Sprint cadence")
	Input.action_release("run")
	_check(steps.stream.resource_path.contains("step_earth"), "No earth on the lawn")
	_check(not storm.creak.playing and storm.next_creak == 0.0, "Creak in the yard")
	_check(player.thought_voice.playing and is_equal_approx(ambience.volume_db, -11.0)
			and is_equal_approx(effects.volume_db, -7.15), "Thought buried under rain or footsteps")
	_check(is_equal_approx(storm.yard.volume_db, outdoors) and steps.volume_db >= -10.0,
			"Speech attenuation applied again at a source")
	player.stop_thought()
	player.position = Vector3(Layout.DOOR, 0, 4.16)
	await _frames(60)
	_check(storm.yard.volume_db < outdoors, "No shelter on the porch")
	_check(await _walk("move_forward", 45) == 1, "Incorrect porch cadence")
	_check(steps.stream.resource_path.contains("step_wood"), "No wood on the porch")
	_check(await _walk("move_forward", 28) == 0, "Steps while pushing a closed door")

	storm.next_creak = 0.0
	player.position = Layout.START
	var radio := receiver.voice_player
	storm.thunder_delay = .02
	radio.stream = VOICE
	radio.play()
	await _frames(4)
	_check(storm.thunder_delay <= 0 and not storm.thunder.playing, "Queued thunder interrupted a line")
	_check(ambience.volume_db < 0 and ambience.volume_db > -11, "Abrupt mix change under radio")
	await _frames(14)
	_check(ambience.volume_db < -8 and not storm.creak.playing, "Radio did not take priority")
	radio.stop()
	await _frames(12)
	_check(ambience.volume_db < 0 and ambience.volume_db > -11, "Abrupt mix recovery")
	await _frames(48)
	_check(is_zero_approx(ambience.volume_db) and is_zero_approx(effects.volume_db), "Mix did not recover")
	_check(storm.creak.playing and storm.next_creak > 20.0, "Missing indoor creak or cooldown")
	storm.creak.stop()
	var closed: float = storm.yard.volume_db
	var shut_filter: float = storm._filter.cutoff_hz
	_check(closed < storm.roof.volume_db and closed < outdoors - 15, "Rain did not recede inside")
	scene.get_node("FrontDoor").interact(player)
	await _frames(10)
	var ajar: float = storm._filter.cutoff_hz
	await _frames(30)
	_check(shut_filter < ajar and ajar < storm._filter.cutoff_hz, "Rain filter did not track the door swing")
	_check(storm.yard.volume_db > closed + 6.0, "Open front door is inaudible")
	var previous := steps.stream
	_check(await _walk("move_forward", 21) == 1 and steps.stream != previous \
			and steps.stream.resource_path.contains("step_wood"), "Missing or repeated wood step")
	var modal := Node.new()
	scene.add_child(modal)
	modal.add_to_group("modal_interaction")
	_check(await _walk("move_forward", 40) == 0, "Steps during a modal")
	modal.queue_free()

	storm.next_flash = 0.0
	await _frames(10)
	_check(storm.lightning.visible and storm.thunder_delay > 0 and not storm.thunder.playing,
			"Lightning should precede thunder")
	_check(not scene.get_node("Exterior/PorchLight").visible, "Lightning restored power")
	scene.get_node("PauseMenu").open()
	var time: float = storm.elapsed
	var wind: float = exterior.wind_materials[0].get_shader_parameter("elapsed")
	_check(is_equal_approx(time, wind), "Wind and rain clocks disagree")
	for i in panes.size():
		var clock: float = panes[i].get_shader_parameter("elapsed")
		_check(clock > clocks[i] and panes[i].get_shader_parameter("flash") > 0.0,
				"Window did not follow moving rain and lightning")
		clocks[i] = clock
	await _frames(25)
	_check(time == storm.elapsed and storm.yard.stream_paused, "Paused storm advanced")
	_check(exterior.wind_materials[0].get_shader_parameter("elapsed") == wind, "Wind moved during pause")
	for i in panes.size():
		_check(glass[i].stream_paused and panes[i].get_shader_parameter("elapsed") == clocks[i],
				"Glass rain advanced while paused")
	scene.get_node("PauseMenu").close()
	await _frames(215)
	_check(not storm.lightning.visible and storm.thunder.playing and storm.next_flash > 18,
			"Missing delayed thunder or cooldown")
	_check(is_equal_approx(storm.environment.background_energy_multiplier, storm.sky_energy)
			and is_equal_approx(storm.environment.fog_light_energy, storm.fog_energy), "Night did not return")
	_check(not storm.yard.stream_paused and storm.yard.playing, "Failed to resume rain")
	for i in panes.size():
		_check(not glass[i].stream_paused and panes[i].get_shader_parameter("elapsed") > clocks[i],
				"Glass rain failed to resume")

	settings.set_quality("low")
	player.position = Vector3(1.8, 3.0, -15.5)
	storm.flash_left = 0.85
	await _frames(8)
	_check(not storm.lightning.visible and storm.environment.background_energy_multiplier > storm.sky_energy,
			"Unshadowed lightning leaked into the study")
	player.position = Layout.DESK + Vector3.BACK * 1.1
	await _frames(3)
	_check(storm.lightning.visible, "No lightning near the study window")
	player.position = Vector3(3.8, 0.0, -6.5)
	await _frames(3)
	_check(not storm.lightning.visible, "Hall window lit the enclosed stairwell")
	flash.set_enabled(true)
	flash.update_dust(2, 0)
	_check(not flash.dust.visible and flash.low_quality_beam.visible, "Low beam budget")
	settings.set_quality("medium")
	flash.update_dust(2, 0)
	_check(flash.dust.visible and flash.dust.multimesh.visible_instance_count == 192, "Indoor dust budget")
	flash.set_enabled(false)
	_check(not flash.dust.visible, "Dust stayed behind")
	settings.set_breathing(false)
	settings.reload()
	_check(not settings.breathing and settings.camera_motion, "Breathing setting tied to motion")
	storm._play_creak()
	await _frames(38)
	_check(not storm.breath.playing and storm._room.wet > .15, "Breathing disabled or stone reverb")
	settings.set_breathing(true)
	storm._play_creak()
	await _frames(36)
	_check(storm.breath.playing, "No response to creak")
	var mixer := scene.get_node("ChapterOne").mixer as DialogueMixer
	mixer.silence_room(1)
	await _frames(20)
	_check(not storm.breath.playing and ambience.volume_db < -50 and effects.volume_db < -50, "Room still audible")
	paused = true
	var remaining := mixer._silence_left
	await _frames(8)
	_check(remaining == mixer._silence_left, "Pause consumed silence")
	paused = false
	mixer.silence_room(0)
	await _frames(105)
	_check(is_zero_approx(ambience.volume_db) and is_zero_approx(effects.volume_db), "Silence did not clear")
	settings.set_quality(quality)
	if not await AudioTeardown.drain(self, scene):
		errors.append("Audio did not finish")
	for reason in errors:
		push_error(reason)
	if errors.is_empty():
		print("[storm] PASS")
	quit(int(not errors.is_empty()))
