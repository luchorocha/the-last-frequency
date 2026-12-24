extends Node3D
## One storm across the yard and house. All clocks inherit the scene's pause.
const Layout = preload("res://scripts/world/house_layout.gd")
const Quality = preload("res://scripts/graphics/quality_profiles.gd")
const RAIN_TILE := Rect2(-11, -5, 22, 27)
const THUNDER := [
	preload("res://assets/audio/storm/thunder_0.ogg"),
	preload("res://assets/audio/storm/thunder_1.ogg"),
]
const CREAKS := [
	preload("res://assets/audio/storm/creak_0.wav"),
	preload("res://assets/audio/storm/creak_1.wav"),
]

@onready var player: PlayerController = $"../Player"
@onready var chapter = $"../ChapterOne"
@onready var door: Node3D = $"../FrontDoor"
@onready var yard: AudioStreamPlayer = $Yard
@onready var roof: AudioStreamPlayer = $Roof
@onready var windows: Array[StaticBody3D] = [$"../Window", $"../FrontWindow"]
@onready var creak: AudioStreamPlayer3D = $Creak
@onready var breath: AudioStreamPlayer = $Breath
@onready var thunder: AudioStreamPlayer = $Thunder
@onready var lightning: DirectionalLight3D = $Lightning
@onready var environment: Environment = $"../WorldEnvironment".environment
@onready var sky_energy := environment.background_energy_multiplier
@onready var fog_energy := environment.fog_light_energy
@onready var rain: MultiMeshInstance3D = $Rain
@onready var materials: Array[ShaderMaterial] = [rain.material_override]

var _previous_room := Rect2()
var _last_board := Vector3.ZERO
var _breath_delay := 0.0
var _room: AudioEffectReverb
var _filter: AudioEffectLowPassFilter
var rain_seed := 317
var elapsed := 0.0
var next_flash := randf_range(6.0, 10.0)
var flash_left := 0.0
var thunder_delay := 0.0
var next_creak := randf_range(10.0, 18.0)
var _last_flash := -1.0

func _set_roof(parameter: StringName, bounds: Rect2) -> void:
	materials[0].set_shader_parameter(parameter, Vector4(bounds.position.x, bounds.position.y,
			bounds.end.x, bounds.end.y))

func _ready() -> void:
	_set_roof(&"workshop_bounds", Layout.WORKSHOP.grow(Layout.WORKSHOP_OVERHANG))
	_set_roof(&"service_bounds", Layout.SERVICE_ROOF)
	materials[0].set_shader_parameter("rain_span", RAIN_TILE.size)
	var drops := MultiMesh.new()
	drops.transform_format = MultiMesh.TRANSFORM_3D
	drops.mesh = QuadMesh.new()
	drops.instance_count = Quality.PROFILES[Quality.HIGH].rain_streaks
	var rng := RandomNumberGenerator.new()
	rng.seed = rain_seed
	for i in drops.instance_count:
		var seed_point := Vector3(rng.randf_range(RAIN_TILE.position.x, RAIN_TILE.end.x), rng.randf(),
				rng.randf_range(RAIN_TILE.position.y, RAIN_TILE.end.y))
		drops.set_instance_transform(i, Transform3D(Basis.IDENTITY, seed_point))
	rain.multimesh = drops
	Graphics.profile_applied.connect(_apply_quality)
	_apply_quality()
	_start_window_rain()
	_room = AudioServer.get_bus_effect(AudioServer.get_bus_index("Room"), 0)
	_filter = AudioServer.get_bus_effect(AudioServer.get_bus_index("OutdoorRain"), 0)
	creak.volume_db = -7.0
	_mix_rain()
	yard.play()
	roof.play()

func _start_window_rain() -> void:
	windows.append_array(chapter.house.windows)
	for i in windows.size():
		var window := windows[i]
		var drops_on_glass := window.get_node("Raindrops") as MeshInstance3D
		var size := (drops_on_glass.mesh as QuadMesh).size
		var material := drops_on_glass.material_override as ShaderMaterial
		material.set_shader_parameter("pane_aspect", size.y / size.x)
		materials.append(material)
		# Keep the smaller rooms local and stagger impacts on adjacent panes.
		var sound := window.get_node("GlassRain") as AudioStreamPlayer3D
		sound.volume_db = -6.0 if window == $"../Window" else -9.0
		if window in chapter.house.windows:
			sound.max_distance = 4.0
		sound.play(fmod(i * 5.4, sound.stream.get_length()))

func _apply_quality() -> void:
	rain.multimesh.visible_instance_count = Graphics.profile.rain_streaks

## Lock the yard and every pane before the first frame of a fixed-pose capture.
func freeze_weather(seconds: float) -> void:
	set_process(false)
	elapsed = seconds
	_update_lightning(0.0, true)

func _physics_process(_delta: float) -> void:
	$Steps.advance(player)

func _process(delta: float) -> void:
	elapsed += delta
	var quiet: bool = chapter.state.plea_pending or chapter.mixer.needs_quiet() \
			or player.hud.caption_priority >= PlayerHud.Caption.RECAP
	_mix_rain()
	_room_mix(delta)
	_update_lightning(delta, quiet)
	if quiet or not Settings.breathing or not Layout.inside(player.position):
		_breath_delay = 0.0
		if breath.playing:
			breath.stop()
	elif _breath_delay > 0:
		_breath_delay -= delta
		if _breath_delay <= 0:
			breath.pitch_scale = randf_range(.86, .97)
			breath.play()
	if not quiet and Layout.inside(player.position) and not thunder.playing and thunder_delay <= 0.0:
		next_creak -= delta
		if next_creak <= 0.0:
			_play_creak()

func _room_mix(delta: float) -> void:
	var p := player.position
	var zone := Layout.room_at(p)
	if zone != _previous_room:
		if _previous_room.has_area() and zone.has_area():
			var center := _previous_room.get_center()
			var y := Layout.UPPER.y if _previous_room == Layout.STUDY else 0.0
			_last_board = Vector3(center.x, y, center.y)
			if _previous_room == Layout.STAIR:
				_last_board.y = Layout.stair_height(center.y)
			next_creak = minf(next_creak, randf_range(3,7))
		_previous_room = zone
	var stone := zone == Layout.SERVICE
	var wet := .19 if stone else (.12 if zone == Layout.KITCHEN else .07)
	_room.wet = move_toward(_room.wet, wet if zone.has_area() else 0.0, delta*.45)
	_room.room_size = move_toward(_room.room_size, .65 if stone else .28, delta)
	_room.damping = move_toward(_room.damping, .25 if zone == Layout.KITCHEN else .64, delta)

func _mix_rain() -> void:
	var p := Vector2(player.position.x, player.position.z)
	var outside := smoothstep(2.28, 2.65, p.y)
	var exposed := outside * maxf(smoothstep(4.4, 5.4, p.y), smoothstep(3.1, 3.8, absf(p.x)))
	var distance := p.distance_to(Layout.THRESHOLD.get_center())
	var room := Layout.room_at(player.position)
	# Sound reaches the hall and workshop via their openings into the entry.
	var path_gain := 1.0
	if room == Layout.HALL or room == Layout.WORKSHOP:
		var portal := Vector2(Layout.DOOR, -2.375) if room == Layout.HALL else Vector2(-3.125, Layout.WORKSHOP_ENTRY_Z)
		distance = portal.distance_to(Layout.THRESHOLD.get_center()) + p.distance_to(portal)
		path_gain = .35
	elif room != Layout.ENTRY and room.has_area():
		path_gain = .1
	var opening := absf(sin(door.rotation.y)) * path_gain * (1.0 - smoothstep(0.0, 8.5, distance))
	var air := maxf(exposed, maxf(outside, opening) * 0.55)
	# Only the yard bed crosses this filter. Roof and individual panes stay local.
	var cutoff := lerpf(360.0 + path_gain * 310.0, 19000.0, maxf(outside, opening * .8))
	_filter.cutoff_hz = cutoff
	yard.volume_db = lerpf(-35.0, -10.0, sqrt(air))
	roof.volume_db = lerpf(-18.0, -36.0, exposed)
	thunder.volume_db = lerpf(-13.0, -7.0, air)

func _update_lightning(delta: float, quiet: bool) -> void:
	if thunder_delay > 0.0:
		thunder_delay -= delta
		# The player may have opened a close-up or started a line since the flash.
		if thunder_delay <= 0.0 and not quiet:
			thunder.stream = THUNDER.pick_random()
			thunder.pitch_scale = randf_range(0.9, 1.04)
			thunder.play()
	next_flash -= delta
	if next_flash <= 0.0 and not quiet and not creak.playing:
		next_flash = randf_range(24.0, 52.0)
		flash_left = 0.85
		thunder_delay = randf_range(1.2, 3.4)
	var flash := 0.0
	if flash_left > 0.0:
		flash_left = maxf(0.0, flash_left - delta)
		flash = smoothstep(0.0, 0.7, flash_left) * (1.0 - smoothstep(0.7, 0.85, flash_left))
		if not Settings.camera_motion:
			flash *= 0.25
		lightning.light_energy = flash * 2.4 * _lightning_exposure()
		lightning.visible = lightning.light_energy > 0.0
		environment.background_energy_multiplier = sky_energy * (1.0 + 5.0 * flash)
		environment.fog_light_energy = fog_energy * (1.0 + 2.8 * flash)
	var update_flash := not is_equal_approx(flash, _last_flash)
	_last_flash = flash
	for leaves: ShaderMaterial in $"../Exterior".wind_materials:
		leaves.set_shader_parameter("elapsed", elapsed)
	for i in materials.size():
		materials[i].set_shader_parameter("elapsed", elapsed + i * 6.7)
		if update_flash:
			materials[i].set_shader_parameter("flash", flash)

func _lightning_exposure() -> float:
	# On Low, walls cannot cast shadows. Only admit light from openings
	# in the player's room, even beside a window on an adjoining wall.
	if lightning.shadow_enabled or not Layout.inside(player.position):
		return 1.0
	var room := Layout.room_at(player.position)
	if not room.has_area():
		return 0.0
	var eye := player.camera.global_position
	var reach := 3.6 if room == Layout.ENTRY else 3.0
	var walls := room.grow(.13)
	var distance := reach
	for window in windows:
		var center := window.global_position
		if walls.has_point(Vector2(center.x, center.z)):
			distance = minf(distance, eye.distance_to(center))
	var window_light := 1.0 - smoothstep(0.5, reach, distance)
	if room != Layout.ENTRY:
		return window_light * 0.45
	var door_light := absf(sin(door.rotation.y)) * (1.0 - smoothstep(0.0, 3.0,
			player.global_position.distance_to(door.global_position)))
	return maxf(window_light * 0.45, door_light)

func _play_creak() -> void:
	# Choose a nearby board, keeping its source within the house.
	var angle := randf_range(0.0, TAU)
	var offset := Vector3(cos(angle), 0, sin(angle)) * randf_range(1.6, 3.5)
	var source := player.position + offset
	if not Layout.inside(source):
		source = player.position - offset
	if not Layout.inside(source):
		source = player.position + Vector3.UP * Layout.HEIGHT
	if _last_board != Vector3.ZERO:
		source = _last_board
		_last_board = Vector3.ZERO
	creak.position = source
	creak.stream = CREAKS.pick_random()
	creak.pitch_scale = randf_range(0.81, 1.12)
	creak.play()
	_breath_delay = .55
	next_creak = randf_range(25.0, 55.0)

func _exit_tree() -> void:
	if _filter:
		_filter.cutoff_hz = 19000
	if _room:
		_room.wet = 0
