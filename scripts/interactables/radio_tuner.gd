extends CanvasLayer
## The receiver is fixed. Its memory can only show completed recordings.
signal dismissed
signal listen
var radio: Radio
var _zoom: Tween
var _close_fov := 0.0
var _history: Array[RecordedMessage]
var _page := -1
@onready var readout: Label = $Readout
@onready var reception: Label = $Reception
@onready var meter: ProgressBar = $Meter
@onready var instructions: Label = $Controls/Instructions
@onready var close_button: Button = $Controls/Close
@onready var history_button: Button = $Controls/History
@onready var transcript: Label = $Transcript
@onready var play_button: Button = $Controls/Play

func _ready() -> void:
	close_button.pressed.connect(dismissed.emit)
	history_button.pressed.connect(_next)
	play_button.pressed.connect(listen.emit)
	readout.text = "88,7 MHz"

func open(receiver: Radio, history: Array[RecordedMessage], pending: bool) -> void:
	radio = receiver
	_history = history
	_page = -1
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var camera := radio.tuning_camera
	camera.make_current()
	_close_fov = camera.fov
	if get_node("/root/Settings").camera_motion:
		_zoom = create_tween().set_trans(Tween.TRANS_SINE)
		_zoom.tween_property(camera, "fov", _close_fov, .25).from(_close_fov + 4.0)
	close_button.text = "Cerrar  [%s]" % InputLabels.for_action("cancel")
	show()
	play_button.visible = pending
	history_button.visible = true
	instructions.text = ""
	_refresh()
	if pending:
		play_button.grab_focus()
	else:
		_next()
		history_button.grab_focus()

func playing() -> void:
	_page = -1
	play_button.hide()
	history_button.hide()
	_refresh()
	instructions.text = "Reproduciendo mensaje 02"
	close_button.grab_focus()

func finished(message: RecordedMessage) -> void:
	_history.append(message)
	instructions.text = ""
	history_button.show()
	_refresh()

func _next() -> void:
	_page = (_page + 1) % _history.size()
	_refresh()

func _refresh() -> void:
	transcript.visible = _page >= 0
	if transcript.visible:
		transcript.text = "MENSAJE  0%d    /    88,7 MHz\n\n%s" % [_page + 1, _history[_page].subtitles]
	reception.text = "MENSAJE 02" if radio.voice_player.current else "MEMORIA"
	meter.value = 95 if radio.voice_player.current else 42
	history_button.text = "Mensaje 0%d" % [(_page + 1) % _history.size() + 1]

func close() -> void:
	hide()
	if _zoom:
		_zoom.kill()
	radio.tuning_camera.fov = _close_fov
	_history.clear()
	transcript.text = ""

func handle_input(event: InputEvent) -> bool:
	if event.is_action_pressed("cancel"):
		dismissed.emit()
	elif event.is_action_pressed("confirm") or event.is_action_pressed("inspect"):
		if play_button.has_focus():
			listen.emit()
		elif history_button.has_focus():
			_next()
		else:
			dismissed.emit()
	else:
		return false
	return true
