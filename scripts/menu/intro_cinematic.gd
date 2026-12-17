extends Control
## Plays the opening movie before loading the first playable scene.

const GAME_SCENE := "res://scenes/main/arrival.tscn"
# Cue against the movie clock so decoding delays don't desynchronize the message.
const CUES := [
	[9.0, "Brian... necesito que vuelvas a la casa de tus padres."],
	[12.9, "Algo pasó ahí."],
	[14.5, "Hay algo que tenés que encontrar."],
	[17.0, "Y si escuchás mi voz ahí adentro..."],
]
var next_cue := 0

@onready var video_player: VideoStreamPlayer = $VideoPlayer
@onready var subtitle: Label = $Subtitle

static var recap_pending := false
var leaving_intro := false

func _ready() -> void:
	recap_pending = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	video_player.finished.connect(_on_video_finished)
	if video_player.stream == null:
		_continue_to_game()
		return
	video_player.play()

func _unhandled_input(event: InputEvent) -> void:
	var skip := false
	if event is InputEventKey and event.pressed and not event.echo:
		skip = event.keycode in [KEY_ESCAPE, KEY_ENTER, KEY_SPACE]
	elif event is InputEventMouseButton and event.pressed:
		skip = true
	elif event is InputEventJoypadButton and event.pressed:
		skip = true
	if skip:
		get_viewport().set_input_as_handled()
		_continue_to_game()

func _process(_delta: float) -> void:
	while next_cue < CUES.size() and video_player.stream_position >= CUES[next_cue][0]:
		subtitle.text = CUES[next_cue][1]
		subtitle.show()
		next_cue += 1

func _on_video_finished() -> void:
	recap_pending = false
	_continue_to_game()

func _continue_to_game() -> void:
	if leaving_intro:
		return
	leaving_intro = true
	video_player.stop()
	SceneTransition.change_scene(GAME_SCENE)
