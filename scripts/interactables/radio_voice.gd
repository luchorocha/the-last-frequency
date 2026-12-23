extends AudioStreamPlayer3D
## One voice at a time. A replacement owns the gain, the clip and the caption.

const FADE_IN := .045
const FADE_OUT := .09

@onready var _level := volume_linear
@onready var _range := unit_size
var _fade: Tween
var _fragment := false

func play_line(voice: AudioStream, text: String, fragment: bool, gain := 1.0) -> void:
	if _fade:
		_fade.kill()
	stop()
	get_tree().call_group("player_voice", "stop_thought", true)
	_fragment = fragment
	# Match the close-up listener distance so weak fragments don't hit the
	# spatial gain ceiling. The warning and call carry across the room.
	unit_size = .55 if fragment else _range
	stream = voice
	volume_db = -80.0
	play()
	_fade = create_tween()
	_fade.tween_property(self, "volume_linear", _level * gain, FADE_IN)
	get_tree().call_group("message_ui", "show_radio_caption", text, maxf(3.0, voice.get_length() + 1.0), self)

func stop_fragment() -> void:
	if _fragment:
		fade_out()

func fade_out() -> void:
	_fragment = false
	get_tree().call_group("message_ui", "clear_caption", self)
	if _fade:
		_fade.kill()
	if playing:
		_fade = create_tween()
		_fade.tween_property(self, "volume_linear", 0.0, FADE_OUT)
		_fade.tween_callback(stop)
