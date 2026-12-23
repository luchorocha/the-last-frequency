class_name Radio
extends Interactable
## Hidden shortwave receiver. Its first warning plays automatically when power
## returns; player interaction is then routed to Chapter One's tuner.

const RadioReception = preload("res://scripts/interactables/radio_reception.gd")
const RadioVoice = preload("res://scripts/interactables/radio_voice.gd")
static var _cached_static_stream: AudioStreamWAV

const SCALE_LEFT := .035
const SCALE_RIGHT := .12
const BACKLIGHT := .55

@onready var reception: RadioReception = $Reception
@onready var static_player: AudioStreamPlayer3D = $StaticPlayer
@onready var dial_player: AudioStreamPlayer3D = $DialPlayer
@onready var voice_player: RadioVoice = $VoicePlayer
@onready var power_indicator: MeshInstance3D = $UVCorrection/PowerIndicator
@onready var tuning_window: MeshInstance3D = $UVCorrection/TuningWindow
@onready var tuning_camera: Camera3D = $TuningCamera
@onready var needle: MeshInstance3D = $UVCorrection/ScaleNeedle
@onready var knob: MeshInstance3D = $UVCorrection/TuningKnob

## Times interact() has run; lets tests prove a held key does not re-trigger.
var activation_count := 0
var indicator_material: StandardMaterial3D
var display_material: StandardMaterial3D
var _burst_fade: Tween

func _ready() -> void:
	interaction_text = "Sintonizar la radio"
	static_player.stream = _build_static()
	indicator_material = power_indicator.get_surface_override_material(0).duplicate() as StandardMaterial3D
	display_material = tuning_window.get_surface_override_material(0).duplicate() as StandardMaterial3D
	power_indicator.set_surface_override_material(0, indicator_material)
	tuning_window.set_surface_override_material(0, display_material)
	_position_dial(0.0)

func interact(_actor: Node3D) -> void:
	activation_count += 1
	get_tree().call_group("chapter_progression", "on_hidden_radio_interacted")

func play_first_warning() -> void:
	set_powered(true)
	if _burst_fade:
		_burst_fade.kill()
	static_player.volume_db = 0.0
	static_player.play()
	voice_player.play_warning()
	get_tree().call_group("chapter_progression", "on_first_warning")

func play_transmission(station: RadioTransmission, fragment := false) -> void:
	if not display_material.emission_enabled:
		set_powered(true)
	dial_player.stop()
	voice_player.play_clip(station.clip, station.caption_cues, fragment)

func play_interference(station: RadioTransmission, strength: float) -> void:
	# Only the authored excerpt can bleed through away from the station.
	dial_player.stop()
	voice_player.play_clip(station.filtered_clip, station.caption_cues, true, .5 * strength)

func set_powered(powered: bool) -> void:
	if not powered:
		reception.fade_out()
		voice_player.fade_out()
		dial_player.stop()
		if static_player.playing:
			_burst_fade = create_tween()
			_burst_fade.tween_property(static_player, "volume_linear", 0.0, RadioReception.FADE)
			_burst_fade.tween_callback(static_player.stop)
	needle.get_surface_override_material(0).emission_enabled = powered
	indicator_material.emission_enabled = powered
	indicator_material.emission_energy_multiplier = 1.8 if powered else 0.0
	display_material.emission_enabled = powered
	display_material.emission = Color.WHITE
	display_material.emission_energy_multiplier = BACKLIGHT if powered else 0.0

## The original one-second power-on burst stays separate from the tuning loops.
func _build_static() -> AudioStreamWAV:
	if _cached_static_stream != null:
		return _cached_static_stream
	var rate := 11025
	var sample_count := rate # 1 second
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.stereo = false
	var rng := RandomNumberGenerator.new()
	rng.seed = 1977
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)
	for i in sample_count:
		var t := float(i) / float(rate)
		# Fade in/out over the first and last 50 ms to avoid clicks.
		var fade := minf(minf(float(i), float(sample_count - 1 - i)) / 55.0, 1.0)
		var hum := sin(TAU * 120.0 * t) * 900.0
		var noise := rng.randf_range(-1.0, 1.0) * 4500.0
		bytes.encode_s16(i * 2, int((hum + noise) * fade))
	stream.data = bytes
	_cached_static_stream = stream
	return _cached_static_stream

var warmup: Tween

func animate_start() -> void:
	display_material.emission_energy_multiplier = 0
	indicator_material.emission_energy_multiplier = 0
	warmup = create_tween().set_parallel()
	warmup.tween_property(indicator_material, "emission_energy_multiplier", 1.8, .25)
	warmup.tween_property(display_material, "emission_energy_multiplier", BACKLIGHT, .6)
	warmup.tween_method(_position_dial, 0.0, 1.0, .35)
	warmup.chain().tween_method(_position_dial, 1.0, 0.0, .75).set_trans(Tween.TRANS_SINE)

func finish_start() -> void:
	if warmup:
		warmup.kill()
	set_powered(true)
	set_frequency(87.5)

func set_frequency(mhz: float, strength := 0.0) -> void:
	_position_dial(inverse_lerp(87.5, 90.0, mhz))
	display_material.emission_energy_multiplier = lerpf(BACKLIGHT, 1.35, strength)

func _position_dial(ratio: float) -> void:
	needle.position.x = lerpf(SCALE_LEFT, SCALE_RIGHT, ratio)
	# Sweep the index clockwise around the shaft facing out of the cabinet.
	var angle := deg_to_rad(lerpf(135.0, -135.0, ratio))
	knob.basis = Basis(Vector3.BACK, angle) * Basis(Vector3.RIGHT, PI / 2)

## Project onto the real receiver, including during the camera approach.
func point_on_face(screen: Vector2) -> Vector3:
	var face := Plane(global_basis.z, tuning_window.global_position)
	var ray := tuning_camera.project_ray_normal(screen)
	return to_local(face.intersects_ray(tuning_camera.global_position, ray))

func play_dial_step(mhz: float, strength: float) -> void:
	if voice_player.playing:
		return
	dial_player.pitch_scale = remap(mhz, 87.5, 90.0, .96, 1.24) - .4 * strength
	dial_player.volume_db = lerpf(-2.0, -8.0, strength)
	dial_player.play()
