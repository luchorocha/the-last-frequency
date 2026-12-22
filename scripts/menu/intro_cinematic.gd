extends Control
## Plays the opening movie before loading the first playable scene.

const GAME_SCENE := "res://scenes/main/arrival.tscn"
# Cue against the movie clock so decoding delays don't desynchronize the message.
const CUES := [
	[9.0, "Brian... necesito que vuelvas a la casa de tus padres."],
	[12.5, "Algo pasó ahí."],
	[13.9, "Hay algo que tenés que encontrar."],
	[15.7, "Y si escuchás mi voz ahí adentro..."],
]
var next_cue := 0

@onready var video_player: VideoStreamPlayer = $VideoPlayer
@onready var phone_voice: AudioStreamPlayer = $PhoneVoice
@onready var subtitle: Label = $Subtitle

static var recap_pending := false
var leaving_intro := false

func _ready() -> void:
	recap_pending = true
	add_child(DialogueMixer.new([phone_voice], -8.0))
	$SkipHint.text = ("%s / %s / clic para omitir" % [
			InputLabels.for_action("cancel"), InputLabels.for_action("skip", true)]).to_upper()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	video_player.finished.connect(_on_video_finished)
	if video_player.stream == null:
		_continue_to_game()
		return
	video_player.play()

func _unhandled_input(event: InputEvent) -> void:
	var skip := event.is_action_pressed("skip") or event.is_action_pressed("cancel")
	if event is InputEventMouseButton or event is InputEventJoypadButton:
		skip = event.pressed
	if skip:
		get_viewport().set_input_as_handled()
		_continue_to_game()

func _process(_delta: float) -> void:
	while next_cue < CUES.size() and video_player.stream_position >= CUES[next_cue][0]:
		if next_cue == 0:
			var delay := video_player.stream_position - float(CUES[0][0])
			if delay < phone_voice.stream.get_length():
				phone_voice.play(delay)
		subtitle.text = CUES[next_cue][1]
		subtitle.show()
		next_cue += 1
	if subtitle.visible and video_player.stream_position >= 18.2:
		subtitle.hide()

func _on_video_finished() -> void:
	if leaving_intro:
		return
	recap_pending = false
	_continue_to_game()

func _continue_to_game() -> void:
	if leaving_intro:
		return
	leaving_intro = true
	set_process(false)
	subtitle.hide()
	phone_voice.stop()
	video_player.stop()
	# The video can receive skip input during the fade from the main menu.
	if SceneTransition.transitioning:
		await SceneTransition.transition_finished
	SceneTransition.change_scene(GAME_SCENE, "res://scenes/menu/main_menu.tscn")
