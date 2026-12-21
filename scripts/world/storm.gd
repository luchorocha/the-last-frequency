extends Node3D
## One storm across the yard and house. All clocks inherit the scene's pause.
const Layout = preload("res://scripts/world/house_layout.gd")
const Quality = preload("res://scripts/graphics/quality_profiles.gd")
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
@onready var glass: AudioStreamPlayer3D = $"../Window/GlassRain"
@onready var front_glass: AudioStreamPlayer3D = $"../FrontWindow/GlassRain"
@onready var creak: AudioStreamPlayer3D = $Creak
@onready var thunder: AudioStreamPlayer = $Thunder
@onready var lightning: DirectionalLight3D = $Lightning
@onready var environment: Environment = $"../WorldEnvironment".environment
@onready var sky_energy := environment.background_energy_multiplier
@onready var fog_energy := environment.fog_light_energy
@onready var rain: MultiMeshInstance3D = $Rain
@onready var materials: Array[ShaderMaterial] = [
	rain.material_override, $"../Window/Raindrops".material_override,
	$"../FrontWindow/Raindrops".material_override,
]

var rain_seed := 317
var elapsed := 0.0
var next_flash := randf_range(6.0, 10.0)
var flash_left := 0.0
var thunder_delay := 0.0
var next_creak := randf_range(10.0, 18.0)

func _ready() -> void:
	var roof_bounds := Layout.WORKSHOP.grow(Layout.WORKSHOP_OVERHANG)
	materials[0].set_shader_parameter("workshop_bounds", Vector4(roof_bounds.position.x,
			roof_bounds.position.y, roof_bounds.end.x, roof_bounds.end.y))
	var drops := MultiMesh.new()
	drops.transform_format = MultiMesh.TRANSFORM_3D
	drops.mesh = QuadMesh.new()
	drops.instance_count = Quality.PROFILES[Quality.HIGH].rain_streaks
	var rng := RandomNumberGenerator.new()
	rng.seed = rain_seed
	for i in drops.instance_count:
		var seed_point := Vector3(rng.randf_range(-11, 11), rng.randf(), rng.randf_range(-5, 22))
		drops.set_instance_transform(i, Transform3D(Basis.IDENTITY, seed_point))
	rain.multimesh = drops
	Graphics.profile_applied.connect(_apply_quality)
	_apply_quality()
	glass.volume_db = -6.0
	front_glass.volume_db = -9.0
	creak.volume_db = -7.0
	_mix_rain()
	yard.play()
	roof.play()
	glass.play()
	front_glass.play(5.4)

func _apply_quality() -> void:
	rain.multimesh.visible_instance_count = Graphics.profile.rain_streaks

## Lock all three rain shaders before the first frame of a fixed-pose capture.
func freeze_weather(seconds: float) -> void:
	set_process(false)
	elapsed = seconds
	_update_lightning(0.0, true)

func _physics_process(_delta: float) -> void:
	$Steps.advance(player)

func _process(delta: float) -> void:
	elapsed += delta
	var quiet: bool = chapter.state.warning_pending or chapter.mixer.needs_quiet() \
			or player.hud.caption_priority >= PlayerHud.Caption.RECAP
	_mix_rain()
	_update_lightning(delta, quiet)
	if not quiet and Layout.inside(player.position) and not thunder.playing and thunder_delay <= 0.0:
		next_creak -= delta
		if next_creak <= 0.0:
			_play_creak()

func _mix_rain() -> void:
	var p := Vector2(player.position.x, player.position.z)
	var outside := smoothstep(2.28, 2.65, p.y)
	var exposed := outside * maxf(smoothstep(4.4, 5.4, p.y), smoothstep(3.1, 3.8, absf(p.x)))
	var distance := p.distance_to(Layout.THRESHOLD.get_center())
	var opening := absf(sin(door.rotation.y)) * (1.0 - smoothstep(0.0, 4.5, distance))
	var air := maxf(exposed, maxf(outside, opening) * 0.55)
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
	for i in materials.size():
		materials[i].set_shader_parameter("elapsed", elapsed + i * 6.7)
		materials[i].set_shader_parameter("flash", flash)

func _lightning_exposure() -> float:
	# On Low the walls cannot cast shadows. Fade direct light away from
	# openings so a flash outside doesn't light the kitchen or the study.
	if lightning.shadow_enabled or not Layout.inside(player.position):
		return 1.0
	var eye := player.camera.global_position
	var distance := minf(eye.distance_to(glass.global_position), eye.distance_to(front_glass.global_position))
	var window_light := 1.0 - smoothstep(0.5, 3.6, distance)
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
	creak.position = source
	creak.stream = CREAKS.pick_random()
	creak.pitch_scale = randf_range(0.81, 1.12)
	creak.play()
	next_creak = randf_range(25.0, 55.0)
