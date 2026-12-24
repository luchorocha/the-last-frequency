extends AudioStreamPlayer3D
## Only natural completion of the current attempt commits a discovery.
signal completed(identifier: StringName)
const FADE_OUT := .09
@onready var _level := volume_linear
var _fade: Tween
var current: RecordedMessage
var _next_cue := 0
var _finish: Callable
var _attempt := 0

func _ready() -> void:
	set_process(false)

func play_message(message: RecordedMessage) -> void:
	if current != null:
		return
	if _fade:
		_fade.kill()
	stop()
	get_tree().call_group("player_voice", "stop_thought", true)
	current = message
	_next_cue = 0
	stream = message.clip
	volume_db = -80.0
	_attempt += 1
	_finish = _on_finished.bind(message, _attempt)
	finished.connect(_finish, CONNECT_ONE_SHOT)
	play()
	_fade = create_tween()
	_fade.tween_property(self, "volume_linear", _level, .045)
	set_process(true)
	_advance_captions(0.0)

func _on_finished(message: RecordedMessage, attempt: int) -> void:
	if current != message or attempt != _attempt or not is_inside_tree():
		return
	current = null
	set_process(false)
	completed.emit(message.identifier)

func _process(_delta: float) -> void:
	if playing:
		_advance_captions(get_playback_position())

func _advance_captions(seconds: float) -> void:
	var previous := _next_cue
	var cues := current.caption_cues
	while _next_cue < cues.size() and cues[_next_cue].start_seconds <= seconds:
		_next_cue += 1
	if previous != _next_cue:
		get_tree().call_group("message_ui", "show_radio_caption", cues[_next_cue - 1].text,
				maxf(3.0, stream.get_length() - seconds + .8), self)
	set_process(_next_cue < cues.size())

func fade_out() -> void:
	set_process(false)
	if current != null:
		finished.disconnect(_finish)
		current = null
	get_tree().call_group("message_ui", "clear_caption", self)
	if _fade:
		_fade.kill()
	if playing:
		_fade = create_tween()
		_fade.tween_property(self, "volume_linear", 0.0, FADE_OUT)
		_fade.tween_callback(stop)
