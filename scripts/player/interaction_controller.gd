extends Node
## Exclusive close-ups. The player, camera, flashlight and footsteps use the
## modal_interaction group as the shared movement and interaction lock.
signal closed

var player: PlayerController
var active := false
var _handler: Callable
var _camera: Camera3D
var _focus: Control
var _cursor: Input.MouseMode
var _crosshair_visible: bool
var _prompt_visible: bool

func _init(actor: PlayerController) -> void:
	player = actor

func _ready() -> void:
	set_process_input(false)

func open(handler: Callable) -> bool:
	if active:
		return false
	active = true
	_handler = handler
	_camera = get_viewport().get_camera_3d()
	_focus = get_viewport().gui_get_focus_owner()
	_cursor = Input.mouse_mode
	_crosshair_visible = player.hud.get_node("Crosshair").visible
	_prompt_visible = player.hud.prompt_label.visible
	get_viewport().gui_release_focus()
	player.velocity = Vector3.ZERO
	player.hud.get_node("Crosshair").hide()
	player.hud.prompt_label.hide()
	add_to_group("modal_interaction")
	set_process_input(true)
	return true

func close() -> void:
	if not active:
		return
	active = false
	set_process_input(false)
	_handler = Callable()
	remove_from_group("modal_interaction")
	player.hud.get_node("Crosshair").visible = _crosshair_visible
	player.hud.prompt_label.visible = _prompt_visible
	if is_instance_valid(_camera) and _camera.is_inside_tree():
		_camera.make_current()
	Input.mouse_mode = _cursor
	if is_instance_valid(_focus) and _focus.is_visible_in_tree():
		_focus.grab_focus()
	closed.emit()

func _input(event: InputEvent) -> void:
	if _handler.call(event):
		get_viewport().set_input_as_handled()
