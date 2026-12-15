class_name Radio
extends Interactable
## Hidden shortwave receiver. Its first warning plays automatically when power
## returns; player interaction is then routed to Chapter One's tuner.

@export var message: String = "No deberías haber vuelto."
@export var message_duration: float = -1.0

@onready var static_player: AudioStreamPlayer3D = $StaticPlayer

## Times interact() has run; lets tests prove a held key does not re-trigger.
var activation_count := 0

func _ready() -> void:
	interaction_text = "Sintonizar la radio"
	static_player.stream = _build_static()

func interact(_actor: Node3D) -> void:
	activation_count += 1
	get_tree().call_group("chapter_progression", "on_hidden_radio_interacted")

func play_first_warning() -> void:
	play_transmission(message, message_duration)
	get_tree().call_group("chapter_progression", "on_first_warning")

func play_transmission(subtitles: String, duration: float = -1.0) -> void:
	static_player.play()
	get_tree().call_group("message_ui", "show_message", subtitles, duration)

## One second of quiet white noise over a 120 Hz hum: placeholder audio for
## the transmission until a real asset exists.
func _build_static() -> AudioStreamWAV:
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
	return stream
