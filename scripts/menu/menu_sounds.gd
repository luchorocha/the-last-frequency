class_name MenuSounds
extends AudioStreamPlayer
## Bind after a menu restores its settings and places the initial focus.
const MOVE = preload("res://assets/audio/controls/menu_move.wav")
const SELECT = preload("res://assets/audio/controls/menu_select.wav")

var _hovered: Control
var _selected_frame := -1

func _ready() -> void:
	bus = &"Effects"
	volume_db = -5.0
	for button: BaseButton in get_parent().find_children("*", "BaseButton", true, false):
		_watch(button)
		button.pressed.connect(confirm)
		if button is OptionButton:
			button.item_focused.connect(_tick.unbind(1))
			button.item_selected.connect(confirm.unbind(1))
	for slider: Slider in get_parent().find_children("*", "Slider", true, false):
		_watch(slider)
		slider.value_changed.connect(_tick.unbind(1))

func _watch(control: Control) -> void:
	# Layout can place a new control under an idle cursor. Only count motion.
	control.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseMotion and not event.relative.is_zero_approx() and _hovered != control:
			_hovered = control
			_tick()
	)
	control.mouse_exited.connect(func(): _hovered = null)
	control.focus_entered.connect(func():
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			# A selection can also focus the first control in another panel.
			_tick.call_deferred()
	)

func _tick() -> void:
	if _selected_frame == Engine.get_process_frames():
		return
	if playing and get_playback_position() < .04:
		return
	stream = MOVE
	play()

func confirm() -> void:
	_selected_frame = Engine.get_process_frames()
	stream = SELECT
	play()
