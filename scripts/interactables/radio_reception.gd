extends Node3D
## Continuous receiver noise lives only while the dial is open. Reuse the PCM
## across playthroughs, but keep gains and playback local to each receiver.

const RATE := 11025
const FADE := .12
static var _hiss: AudioStreamWAV
static var _hum: AudioStreamWAV

@onready var noise: AudioStreamPlayer3D = $Noise
@onready var hum: AudioStreamPlayer3D = $Hum
var _fade: Tween

func _ready() -> void:
	if _hiss == null:
		_build_loops()
	noise.stream = _hiss
	hum.stream = _hum

func tune(strength: float) -> void:
	if not noise.playing:
		for player in [noise, hum]:
			player.volume_db = -80.0
			player.play()
	# Pull the broadband hiss down first. The mains buzz recedes near lock.
	_blend(lerpf(1.0, .045, strength), lerpf(.8, .08, strength * strength))

func fade_out() -> void:
	if not noise.playing:
		return
	_blend(0.0, 0.0)
	_fade.chain().tween_callback(noise.stop)
	_fade.tween_callback(hum.stop)

func _blend(noise_gain: float, hum_gain: float) -> void:
	if _fade:
		_fade.kill()
	_fade = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	_fade.tween_property(noise, "volume_linear", noise_gain, FADE)
	_fade.tween_property(hum, "volume_linear", hum_gain, FADE)

static func _build_loops() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 317
	var hiss := PackedByteArray()
	var hum_bytes := PackedByteArray()
	var count := RATE * 3
	hiss.resize(count * 2)
	hum_bytes.resize(RATE * 2)
	# Average neighbouring samples across the wrap too, so the filtering is
	# continuous at the seam without a periodic fade to silence.
	var last := rng.randf_range(-1.0, 1.0)
	var previous := last
	for i in count:
		var sample := last if i == count - 1 else rng.randf_range(-1.0, 1.0)
		hiss.encode_s16(i * 2, roundi((sample + .6 * previous) * 3600.0))
		previous = sample
	# Whole cycles in a second keep the phase of both harmonics continuous.
	for i in RATE:
		var phase := TAU * 120.0 * i / RATE
		hum_bytes.encode_s16(i * 2, roundi(1150 * sin(phase) + 225 * sin(2.0 * phase)))
	_hiss = _loop(hiss)
	_hum = _loop(hum_bytes)

static func _loop(samples: PackedByteArray) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = samples
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = samples.size() >> 1
	return stream
