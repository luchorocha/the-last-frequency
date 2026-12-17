class_name PlayerCamera
extends Node3D
## Camera pivot: owns the pitch axis (this node) while yaw is applied to the
## player body, keeping the two look axes fully independent. Also applies the
## configured FOV to the Camera3D child.

@export var mouse_sensitivity: float = 0.002
@export var fov: float = 75.0
@export var pitch_limit_degrees: float = 82.0

@onready var settings := get_node("/root/Settings")
@onready var flashlight := $Camera3D/Flashlight as PlayerFlashlight
@onready var camera: Camera3D = $Camera3D

var _pitch := 0.0
var stride := 0.0
var breath := 0.0
var lag := Vector2.ZERO
var roll := 0.0
var gait := 0.0

func _ready() -> void:
	camera.fov = fov

func _unhandled_input(event: InputEvent) -> void:
	if get_tree().has_group("modal_interaction"):
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		apply_look(event.relative)

func apply_look(relative: Vector2) -> void:
	lag += Vector2(relative.y, relative.x) * mouse_sensitivity * 0.45
	var player := get_parent() as Node3D
	if player != null:
		player.rotate_y(-relative.x * mouse_sensitivity)
	_pitch = clampf(_pitch - relative.y * mouse_sensitivity,
			deg_to_rad(-pitch_limit_degrees), deg_to_rad(pitch_limit_degrees))
	rotation.x = _pitch

func _process(delta: float) -> void:
	var player := get_parent() as PlayerController
	if not player.is_physics_processing():
		return
	var active := not get_tree().has_group("modal_interaction")
	var speed := player.get_real_velocity().slide(Vector3.UP).length() if active and player.is_on_floor() else 0.0
	var blend := 1.0 - exp(-12.0 * delta)
	gait = lerpf(gait, minf(speed / player.walk_speed, 1.6), blend)
	var sprint := smoothstep(1.0, 1.6, gait)
	stride += delta * (5.7 + 2.7 * sprint)
	breath += delta * 1.65
	lag = lag.limit_length(deg_to_rad(5.0)).lerp(Vector2.ZERO, blend)
	roll = lerpf(roll, clampf(lag.x * 0.5, -0.034, 0.034), blend)
	var sway := sin(stride) * gait
	var bounce := -cos(2.0 * stride) * gait
	var idle := sin(breath) * maxf(0, 1.0 - gait) if active else 0.0
	var enabled := bool(settings.get("camera_motion"))
	var offset := Vector3(sway * .023, bounce * .026 + idle * .005, 0)
	camera.position = camera.position.lerp(offset, blend) if enabled else Vector3.ZERO
	camera.rotation = Vector3(-sprint * .018, 0, clampf(roll + sway * .006, -.034, .034)) if enabled else Vector3.ZERO
	camera.fov = fov + sprint * 6.0 if enabled else fov
	var motion := Vector2(bounce * .016 + idle * .004, sway * .018) + lag
	flashlight.apply_motion(motion if enabled else motion * .25, delta)
