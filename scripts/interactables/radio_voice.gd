extends AudioStreamPlayer3D
## One voice at a time. A replacement owns the gain, the clip and the caption.

const FADE_IN := .045
const FADE_OUT := .09

@onready var _level := volume_linear
@onready var _range := unit_size
var _fade: Tween
var _fragment := false
var _cues: Array[RadioCaption] = []
var _next_cue := 0

func _ready() -> void:
	set_process(false)

func play_warning() -> void:
	_start(preload("res://assets/audio/radio_warning.wav"), false)
	_caption("No deberías haber vuelto.", 0.0)

func play_clip(voice: AudioStream, cues: Array[RadioCaption], fragment: bool, gain := 1.0) -> void:
	_start(voice, fragment, gain)
	_cues = cues
	_next_cue = 0
	_advance_captions(0.0)

func _start(voice: AudioStream, fragment: bool, gain := 1.0) -> void:
	set_process(false)
	if _fade:
		_fade.kill()
	stop()
	get_tree().call_group("message_ui", "clear_caption", self)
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

func _process(_delta: float) -> void:
	if not playing:
		set_process(false)
		return
	_advance_captions(get_playback_position())

func _advance_captions(seconds: float) -> void:
	# Read the WAV clock, even when muted. If a frame skips several cues,
	# only the current phrase belongs on screen.
	var previous := _next_cue
	while _next_cue < _cues.size() and _cues[_next_cue].start_seconds <= seconds:
		_next_cue += 1
	if previous != _next_cue:
		_caption(_cues[_next_cue - 1].text, seconds)
	set_process(_next_cue < _cues.size() and _cues[_next_cue].start_seconds < stream.get_length())

func _caption(text: String, seconds: float) -> void:
	var duration := maxf(3.0, stream.get_length() - seconds + 1.0)
	get_tree().call_group("message_ui", "show_radio_caption", text, duration, self)

func stop_fragment() -> void:
	if _fragment:
		fade_out()

func fade_out() -> void:
	set_process(false)
	_fragment = false
	get_tree().call_group("message_ui", "clear_caption", self)
	if _fade:
		_fade.kill()
	if playing:
		_fade = create_tween()
		_fade.tween_property(self, "volume_linear", 0.0, FADE_OUT)
		_fade.tween_callback(stop)
