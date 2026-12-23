extends Control
## Lightweight touch controls for the Android build.

const JOYSTICK_RADIUS := 66.0
const KNOB_RADIUS := 27.0
const BUTTON_RADIUS := 34.0

var _touches: Dictionary = {}
var _move_touch := -1
var _move_vector := Vector2.ZERO
var _look_touch := -1
var _look_position := Vector2.ZERO
var _interact_touch := -1
var _flashlight_touch := -1
var _interact_center := Vector2.ZERO
var _flashlight_center := Vector2.ZERO
var _joystick_center := Vector2.ZERO

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = OS.has_feature("android")

func _process(_delta: float) -> void:
	if visible:
		_update_layout()
		queue_redraw()

func _update_layout() -> void:
	var s := get_viewport_rect().size
	_joystick_center = Vector2(112.0, s.y - 122.0)
	_interact_center = Vector2(s.x - 88.0, s.y - 112.0)
	_flashlight_center = Vector2(s.x - 170.0, s.y - 190.0)

func _draw() -> void:
	# Keep receiving releases from the stick or USE while the modal owns input.
	if not visible or get_tree().has_group("modal_interaction"):
		return
	_update_layout()
	var base := Color(0.12, 0.14, 0.17, 0.42)
	var edge := Color(0.88, 0.85, 0.75, 0.68)
	draw_circle(_joystick_center, JOYSTICK_RADIUS, base)
	draw_arc(_joystick_center, JOYSTICK_RADIUS, 0.0, TAU, 48, edge, 2.0, true)
	draw_circle(_joystick_center + _move_vector * (JOYSTICK_RADIUS - KNOB_RADIUS), KNOB_RADIUS, Color(0.78, 0.75, 0.67, 0.65))
	_draw_button(_interact_center, "USE", _interact_touch >= 0)
	_draw_button(_flashlight_center, "LIGHT", _flashlight_touch >= 0)

func _draw_button(center: Vector2, label: String, pressed: bool) -> void:
	draw_circle(center, BUTTON_RADIUS, Color(0.12, 0.14, 0.17, 0.62 if pressed else 0.42))
	draw_arc(center, BUTTON_RADIUS, 0.0, TAU, 40, Color(0.9, 0.87, 0.78, 0.78), 2.0, true)
	var font := ThemeDB.fallback_font
	var size := 14
	draw_string(font, center + Vector2(-font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5, 5.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(1, 0.97, 0.88, 0.95))

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			if get_tree().has_group("modal_interaction"):
				return
			_begin_touch(event.index, event.position)
		else:
			_end_touch(event.index)
		queue_redraw()
	elif event is InputEventScreenDrag:
		if get_tree().has_group("modal_interaction"):
			return
		_update_touch(event.index, event.position, event.relative)
		queue_redraw()

func _begin_touch(id: int, pos: Vector2) -> void:
	_update_layout()
	if pos.distance_to(_interact_center) <= BUTTON_RADIUS * 1.4 and _interact_touch < 0:
		_interact_touch = id
		_send_action("interact", true)
	elif pos.distance_to(_flashlight_center) <= BUTTON_RADIUS * 1.4 and _flashlight_touch < 0:
		_flashlight_touch = id
		_send_action("flashlight", true)
	elif pos.x < get_viewport_rect().size.x * 0.46 and _move_touch < 0:
		_move_touch = id
		_touches[id] = pos
		_set_stick(pos)
	else:
		_look_touch = id
		_look_position = pos
		_touches[id] = pos

func _update_touch(id: int, pos: Vector2, relative: Vector2) -> void:
	if id == _move_touch:
		_touches[id] = pos
		_set_stick(pos)
	elif id == _look_touch:
		_look_position = pos
		var camera := get_parent().get_parent().get_node_or_null("CameraPivot")
		if camera != null and camera.has_method("apply_look"):
			camera.apply_look(relative * 1.35)

func _end_touch(id: int) -> void:
	if id == _move_touch:
		_move_touch = -1
		_touches.erase(id)
		_move_vector = Vector2.ZERO
		_apply_move_actions()
	if id == _look_touch:
		_look_touch = -1
	if id == _interact_touch:
		_interact_touch = -1
		_send_action("interact", false)
	if id == _flashlight_touch:
		_flashlight_touch = -1
		_send_action("flashlight", false)

func _set_stick(pos: Vector2) -> void:
	var delta := pos - _joystick_center
	_move_vector = delta.limit_length(JOYSTICK_RADIUS) / JOYSTICK_RADIUS
	_apply_move_actions()

func _apply_move_actions() -> void:
	_send_action("move_left", _move_vector.x < -0.18)
	_send_action("move_right", _move_vector.x > 0.18)
	_send_action("move_forward", _move_vector.y < -0.18)
	_send_action("move_backward", _move_vector.y > 0.18)

func _send_action(action: StringName, pressed: bool) -> void:
	if pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)
	var input := InputEventAction.new()
	input.action = action
	input.pressed = pressed
	input.strength = 1.0 if pressed else 0.0
	Input.parse_input_event(input)
