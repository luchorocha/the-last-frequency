class_name PlayerCamera
extends Node3D
## Camera pivot: owns the pitch axis (this node) while yaw is applied to the
## player body, keeping the two look axes fully independent. Also applies the
## configured FOV to the Camera3D child.

@export var mouse_sensitivity: float = 0.002
@export var fov: float = 75.0
@export var pitch_limit_degrees: float = 82.0

@onready var camera: Camera3D = $Camera3D

var _pitch := 0.0

func _ready() -> void:
	camera.fov = fov

func _unhandled_input(event: InputEvent) -> void:
	if get_tree().has_group("modal_interaction"):
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		apply_look(event.relative)

func apply_look(relative: Vector2) -> void:
	var player := get_parent() as Node3D
	if player != null:
		player.rotate_y(-relative.x * mouse_sensitivity)
	_pitch = clampf(_pitch - relative.y * mouse_sensitivity,
			deg_to_rad(-pitch_limit_degrees), deg_to_rad(pitch_limit_degrees))
	rotation.x = _pitch
