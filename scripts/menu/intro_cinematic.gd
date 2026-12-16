extends Control
## Plays the opening movie before loading the first playable scene.

const GAME_SCENE := "res://scenes/main/arrival.tscn"
const SUBTITLE_DELAY := 3.5
const OPENING_SUBTITLE := "Brian... necesito que vuelvas a la casa de tus padres.\nAlgo pasó ahí. Hay algo que tenés que encontrar."

@onready var video_player: VideoStreamPlayer = $VideoPlayer
@onready var subtitle: Label = $Subtitle

var leaving_intro := false

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	video_player.finished.connect(_on_video_finished)
	if video_player.stream == null:
		_continue_to_game()
		return
	video_player.play()
	_show_opening_subtitle()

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

func _on_video_finished() -> void:
	_continue_to_game()

func _show_opening_subtitle() -> void:
	await get_tree().create_timer(SUBTITLE_DELAY).timeout
	if leaving_intro or not is_inside_tree() or not video_player.is_playing():
		return
	subtitle.text = OPENING_SUBTITLE
	subtitle.visible = true

func _continue_to_game() -> void:
	if leaving_intro:
		return
	leaving_intro = true
	video_player.stop()
	SceneTransition.change_scene(GAME_SCENE)
