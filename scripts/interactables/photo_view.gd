extends CanvasLayer
## Only the preview transforms. The caller owns the original and its collider.
signal dismissed(move_frame: bool)
signal face_read(back: bool)

var can_move_frame := false
var flipped := false
var zoom := 1.0
var angle := 0.0
var _faces: PackedStringArray
var _dragging := false
var _touch := -1
@onready var print_view: TextureRect = $Print
@onready var paper: Panel = $Paper
@onready var caption: Label = $Caption
@onready var actions: HBoxContainer = $Actions

func display(texture: Texture2D, front: String, back: String, movable: bool, delay := 0.0) -> void:
	if delay > 0.0:
		hide()
		var presentation := create_tween()
		presentation.tween_interval(delay)
		presentation.tween_callback(display.bind(texture, front, back, movable))
		return
	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	print_view.texture = texture
	_faces = PackedStringArray([front, back])
	can_move_frame = movable
	_button("−", _scale.bind(-.2))
	_button("+", _scale.bind(.2))
	_button("↶", _turn.bind(-.15))
	_button("↷", _turn.bind(.15))
	_button("Dar vuelta [F]", _flip)
	_button("Restablecer [R]", _reset)
	if movable:
		_button("Mover el marco [%s]" % InputLabels.for_action("inspect"), _dismiss.bind(true))
	_button("Volver", _dismiss.bind(false))
	actions.get_child(4).grab_focus()
	_refresh()
	face_read.emit(false)

func _button(title: String, callback: Callable) -> void:
	var action := Button.new()
	action.custom_minimum_size = Vector2(48,44)
	action.text = title
	action.pressed.connect(callback)
	action.add_theme_color_override("font_color", Color("f8e9c7"))
	actions.add_child(action)

func _scale(amount: float) -> void:
	zoom = clampf(zoom + amount, .7, 1.8)
	_refresh()

func _turn(amount: float) -> void:
	angle = clampf(angle + amount, -.65, .65)
	_refresh()

func _reset() -> void:
	zoom = 1
	angle = 0
	_refresh()

func _flip() -> void:
	flipped = not flipped
	_reset()
	face_read.emit(flipped)

func _refresh() -> void:
	caption.text = _faces[int(flipped)]
	print_view.visible = not flipped and print_view.texture != null
	paper.visible = not print_view.visible
	$Paper/Text.text = _faces[int(flipped)]
	for item: Control in [paper, print_view]:
		item.pivot_offset = item.size * .5
		item.scale = Vector2.ONE * zoom
		item.rotation = angle

func _dismiss(move: bool) -> void:
	if is_queued_for_deletion():
		return
	hide()
	queue_free()
	dismissed.emit(move)

func handle_input(event: InputEvent) -> bool:
	if event.is_action_pressed("cancel"):
		_dismiss(false)
	elif not visible:
		return true
	elif event.is_action_pressed("inspect"):
		_dismiss(can_move_frame)
	elif event.is_action_pressed("rotate_left"):
		_turn(-.15)
	elif event.is_action_pressed("rotate_right"):
		_turn(.15)
	elif event.is_action_pressed("zoom_in"):
		_scale(.2)
	elif event.is_action_pressed("zoom_out"):
		_scale(-.2)
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_F, KEY_R]:
		if event.keycode == KEY_F:
			_flip()
		else:
			_reset()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed and event.position.y < caption.position.y
		return _dragging
	elif event is InputEventMouseMotion and _dragging:
		_turn(event.relative.x * .004)
	elif event is InputEventScreenTouch:
		if event.pressed and event.position.y < caption.position.y:
			_touch = event.index
		elif _touch == event.index:
			_touch = -1
		else:
			return false
	elif event is InputEventScreenDrag and event.index == _touch:
		_turn(event.relative.x * .004)
	else:
		return false
	return true
